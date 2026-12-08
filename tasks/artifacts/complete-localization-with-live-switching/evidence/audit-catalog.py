import json
import re
import sys
from pathlib import Path

catalog_path = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[4] / "Seahorse/Localizable.xcstrings"
catalog = json.loads(catalog_path.read_text())
languages = ["en", "zh-Hans", "zh-Hant", "ja", "ko"]
pattern = re.compile(r"%(?:(\d+)\$)?[-+ 0#]*\d*(?:\.\d+)?(ll|l|h|z|t|q|L)?([@diuoxXfFeEgGcs%])")

def arguments(text):
    index = 0
    result = {}
    for match in pattern.finditer(text):
        if match[3] == "%":
            continue
        index += 1
        position = int(match[1] or index)
        kind = (match[2] or "") + match[3]
        if position in result and result[position] != kind:
            raise ValueError(text)
        result[position] = kind
    return result

errors = []
for key, entry in catalog["strings"].items():
    localized = entry.get("localizations", {})
    if set(localized) != set(languages):
        errors.append([key, "language-set"])
    for language in languages:
        value = localized.get(language, {}).get("stringUnit", {}).get("value")
        if value is None or (key.strip() and not value.strip()):
            errors.append([key, language, "missing-or-empty"])
            continue
        if arguments(key) != arguments(value):
            errors.append([key, language, "argument-position-or-type"])
        if "ZXQ" in value:
            errors.append([key, language, "translation-marker"])
compiler_file = Path(__file__).with_name("compiler-keys.json")
compiled = json.loads(compiler_file.read_text())["keys"] if compiler_file.exists() else []
missing = sorted(set(compiled) - set(catalog["strings"]))
result = {"keys": len(catalog["strings"]), "languages": languages, "compiledKeys": len(compiled), "compiledMissing": missing, "errors": errors}
print(json.dumps(result, ensure_ascii=False, indent=2))
raise SystemExit(bool(errors or missing))
