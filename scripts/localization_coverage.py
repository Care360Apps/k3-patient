#!/usr/bin/env python3
"""Report locale asset gaps from the repository root (no Flutter required).

English-identical copy is listed separately for review because words such as
"Messages", product names and abbreviations can legitimately be identical.
The report measures asset coverage, not hardcoded UI or translation quality.
"""
from pathlib import Path
import json
import sys

def main():
    root = Path(__file__).resolve().parents[1] / "lib" / "localization"
    catalog = next(p for p in (root / "languages", root / "language") if p.is_dir())
    english = json.loads((catalog / "en.json").read_text(encoding="utf-8"))
    locales = {p.stem: p for p in catalog.glob("*.json") if p.stem != "en"}
    requested = sorted(set(sys.argv[1:] or locales))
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

if __name__ == "__main__":
    main()
