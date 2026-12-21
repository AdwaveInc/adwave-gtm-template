#!/usr/bin/env bash
# Local checks for the template (no CI service runs them).
set -euo pipefail
cd "$(dirname "$0")/.."
python3 - <<'PY'
import json, re, subprocess, sys

tpl = open("template.tpl", encoding="utf-8").read()
parts = re.split(r"^___([A-Z_]+)___\s*$", tpl, flags=re.M)
sections = {parts[i]: parts[i + 1] for i in range(1, len(parts), 2)}
need = ["TERMS_OF_SERVICE", "INFO", "TEMPLATE_PARAMETERS",
        "SANDBOXED_JS_FOR_WEB_TEMPLATE", "WEB_PERMISSIONS", "TESTS"]
missing = [s for s in need if s not in sections]
if missing:
    sys.exit(f"template.tpl is missing sections: {missing}")
info = json.loads(sections["INFO"])
json.loads(sections["TEMPLATE_PARAMETERS"])
perms = json.loads(sections["WEB_PERMISSIONS"])
if sorted(info["categories"]) != ["ADVERTISING", "CONVERSIONS"]:
    sys.exit(f"categories: {info['categories']}")
urls = [
    item["string"]
    for p in perms if p["instance"]["key"]["publicId"] == "inject_script"
    for param in p["instance"]["param"] if param["key"] == "urls"
    for item in param["value"]["listItem"]
]
if urls != ["https://waverunner.adwave.com/t/*"]:
    sys.exit(f"inject_script must allow only the Adwave tag URL, found {urls}")

meta = open("metadata.yaml", encoding="utf-8").read()
shas = re.findall(r"sha:\s*([0-9a-f]{40})", meta)
if not shas:
    sys.exit("metadata.yaml lists no version sha")
for sha in shas:
    ok = subprocess.run(["git", "cat-file", "-e", f"{sha}^{{commit}}"],
                        capture_output=True).returncode == 0
    if not ok:
        sys.exit(f"metadata.yaml sha {sha} is not a commit here")
print(f"ok: sections parse, one inject URL, {len(shas)} version(s) found")
PY
