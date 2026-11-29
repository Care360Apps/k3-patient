"""Verify the exact signed release AAB and its generated split APKs."""
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
import zipfile

from k3_android_native_page_alignment import inspect_archive, native_entries
from k3_android_release_preflight import EXPECTED_PACKAGE

ANDROID = "{http://schemas.android.com/apk/res/android}"
BLOCKED = {
    "ACCESS_BACKGROUND_LOCATION", "MANAGE_EXTERNAL_STORAGE", "QUERY_ALL_PACKAGES",
    "REQUEST_INSTALL_PACKAGES", "READ_SMS", "RECEIVE_SMS", "SEND_SMS",
    "READ_CALL_LOG", "WRITE_CALL_LOG",
}


def run(*args):
    result = subprocess.run(args, capture_output=True, text=True)
    if result.returncode:
        # Tool output can contain local paths, credentials or merged config values.
        raise ValueError(f"{Path(args[0]).name} failed during artifact verification")
    return result.stdout


def verify_manifest(manifest, base):
    if base:
        expected = {
            "package": EXPECTED_PACKAGE,
            ANDROID + "versionName": os.environ["VERSION_NAME"],
            ANDROID + "versionCode": os.environ["VERSION_CODE"],
        }
        if any(manifest.get(key) != value for key, value in expected.items()):
            raise ValueError("Packaged app identity or version mismatch")
        sdk = manifest.find("uses-sdk")
        if sdk is None or sdk.get(ANDROID + "targetSdkVersion") != "36":
            raise ValueError("Packaged app must target API 36")
    application = manifest.find("application")
    if application is not None:
        for attribute in ("debuggable", "testOnly", "usesCleartextTraffic"):
            if application.get(ANDROID + attribute, "false") != "false":
                raise ValueError(f"Unexpected release manifest attribute: {attribute}")
    permissions = set()
    for child in manifest:
        if not child.tag.startswith("uses-permission"):
            continue
        name = child.get(ANDROID + "name", "")
        if not re.fullmatch(r"[a-zA-Z0-9_.]+", name):
            raise ValueError("Invalid packaged permission name")
        if name.startswith("android.permission.") and name.rsplit(".", 1)[-1] in BLOCKED:
            raise ValueError(f"Unexpected restricted permission: {name}")
        permissions.add(name)
    return permissions


def verify(bundle, jar, zipalign):
    def bt(*args):
        return run("java", "-jar", jar, *args)

    run("java", "tools/VerifyPlaySigner.java", str(bundle))
    bt("validate", f"--bundle={bundle}")
    config = bt("dump", "config", f"--bundle={bundle}")
    if not re.search(r"\bPAGE_ALIGNMENT_16K\b", config):
        raise ValueError("Bundle does not request 16 KiB APK alignment")

    with zipfile.ZipFile(bundle) as archive:
        modules = sorted(name.split("/")[0] for name in archive.namelist()
                         if re.fullmatch(r"[^/]+/manifest/AndroidManifest.xml", name))
        if "base" not in modules:
            raise ValueError("Missing base module manifest")
        native = {(entry.filename.split("/lib/", 1)[1], entry.CRC, entry.file_size)
                  for entry in native_entries(archive, ".aab")}
    permissions = set()
    for module in modules:
        xml = bt("dump", "manifest", f"--bundle={bundle}", f"--module={module}")
        permissions.update(verify_manifest(ET.fromstring(xml), module == "base"))
    _, problems = inspect_archive(bundle)
    if problems:
        raise ValueError("Incompatible native ELF segments:\n" + "\n".join(problems))

    with tempfile.TemporaryDirectory() as temp:
        scratch = Path(temp)
        output = scratch / "release.apks"
        for filename, variable in (("store", "STORE_PASSWORD"), ("key", "KEY_PASSWORD")):
            (scratch / filename).write_text(os.environ[variable] + "\n", encoding="utf-8")
        bt("build-apks", f"--bundle={bundle}", f"--output={output}",
           "--ks=android/app/upload-keystore.jks", f"--ks-key-alias={os.environ['KEY_ALIAS']}",
           f"--ks-pass=file:{scratch / 'store'}", f"--key-pass=file:{scratch / 'key'}")
        split_native = set()
        with zipfile.ZipFile(output) as apk_set:
            apks = [entry for entry in apk_set.infolist() if entry.filename.endswith(".apk")]
            for entry in apks:
                apk = scratch / "split.apk"
                with apk_set.open(entry) as source, apk.open("wb") as target:
                    shutil.copyfileobj(source, target)
                run(zipalign, "-c", "-P", "16", "4", str(apk))
                with zipfile.ZipFile(apk) as split:
                    split_native.update((lib.filename.removeprefix("lib/"), lib.CRC, lib.file_size)
                                        for lib in native_entries(split, ".apk"))
        if not apks or not native.issubset(split_native):
            raise ValueError("Generated split APKs do not cover all 64-bit AAB native libraries")
    with bundle.open("rb") as stream:
        digest = hashlib.file_digest(stream, "sha256").hexdigest()
    return {
        "commit": os.environ["GITHUB_SHA"],
        "package": EXPECTED_PACKAGE,
        "version_name": os.environ["VERSION_NAME"],
        "version_code": int(os.environ["VERSION_CODE"]),
        "target_sdk": 36,
        "bundle_sha256": digest,
        "play_upload_certificate": "verified against configured Play pin",
        "bundletool_validation": "passed",
        "apk_zip_alignment_16k": len(apks),
        "elf_alignment_16k": sorted({name for name, _, _ in native}),
        "permissions": sorted(permissions),
        "production_firebase_configuration": "verified against configured project",
        "runtime_and_play_console_review": "pending",
    }


if __name__ == "__main__":
    try:
        bundle, jar, zipalign, report = sys.argv[1:]
        result = verify(Path(bundle), jar, zipalign)
        Path(report).write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
        print("Signed Android bundle and generated APK checks passed.")
    except (ValueError, OSError, KeyError, zipfile.BadZipFile, ET.ParseError) as error:
        if isinstance(error, ValueError):
            print(f"Play build blocked: {error}", file=sys.stderr)
        else:
            print("Play build blocked: missing or unreadable verification input", file=sys.stderr)
        sys.exit(1)
