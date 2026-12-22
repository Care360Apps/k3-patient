#!/usr/bin/env python3
"""Report locale asset gaps from the repository root (no Flutter required).

English-identical copy is listed separately for review because words such as
"Messages", product names and abbreviations can legitimately be identical.
The report measures asset coverage, not hardcoded UI or translation quality.
"""
from pathlib import Path
import json
import argparse
import re

# A conservative review queue, not a complete Dart parser or translation proof.
# Inspect suspected first-argument UI literals and named UI-label arguments.
UI_LITERAL = re.compile(
    r"""(?:\b(?:Text|SelectableText)\s*\(\s*|\b(?:semanticLabel|tooltip|hintText|labelText|helperText|errorText)\s*:\s*)(r?)(["'])([^"'\r\n]{2,120})\2"""
)

def report_ui_literals(project):
    for path in sorted((project / "lib").rglob("*.dart")):
        if path.name.endswith((".g.dart", ".freezed.dart")):
            continue
        for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            if line.lstrip().startswith("//"):
                continue
            for match in UI_LITERAL.finditer(line):
                literal = match.group(3)
                if "$" in literal or not re.search(r"[A-Za-z]{2}", literal):
                    continue
                print(f"  REVIEW_UI_LITERAL\t{path.relative_to(project)}:{number}\t{json.dumps(literal, ensure_ascii=False)}")

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("locales", nargs="*", help="Defaults to every bundled non-English locale.")
    parser.add_argument("--literals", action="store_true", help="List likely app-owned UI literals for review.")
    args = parser.parse_args()
    project = Path(__file__).resolve().parents[1]
    root = project / "lib" / "localization"
    catalog = next(p for p in (root / "languages", root / "language") if p.is_dir())
    english = json.loads((catalog / "en.json").read_text(encoding="utf-8"))
    locales = {p.stem: p for p in catalog.glob("*.json") if p.stem != "en"}
    requested = sorted(set(args.locales or locales))
    invalid = set(requested) - locales.keys()
    if invalid:
        raise SystemExit("Unknown locale(s): " + ", ".join(sorted(invalid)))
    for code in requested:
        asset = json.loads(locales[code].read_text(encoding="utf-8"))
        gaps, same, distinct = [], [], 0
        for key, source in sorted(english.items()):
            if not isinstance(source, str) or not source.strip():
                continue
            translated = asset.get(key)
            normalized = translated.strip() if isinstance(translated, str) else ""
            if not normalized:
                gaps.append(("BLANK" if key in asset else "MISSING", key, source))
            elif normalized == source.strip():
                same.append(("REVIEW_IDENTICAL", key, source))
            else:
                distinct += 1
        print(f"{code}: {distinct} distinct; {len(same)} identical; {len(gaps)} missing/blank")
        for status, key, source in (*gaps, *same):
            print(f"  {status}\t{key}\t{json.dumps(source, ensure_ascii=False)}")

    if args.literals:
        report_ui_literals(project)

if __name__ == "__main__":
    main()
