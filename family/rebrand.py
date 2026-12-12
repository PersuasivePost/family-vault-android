#!/usr/bin/env python3
"""Replace the Bitwarden name in user-visible text with "Family Vault".

Run on a fresh checkout right before building (the workflow does this). Doing it here instead
of committing ~64 edited translation files keeps upstream merges free of conflicts.
Only text inside string resources changes: never code, resource names or bitwarden.com links.
"""
import re
from pathlib import Path

NAME = "Family Vault"
ROOT = Path(__file__).resolve().parent.parent
# These name Bitwarden's real products, file formats or community, so they stay truthful.
KEEP = {
    "bitwarden_authenticator",
    "import_format_label_bitwarden_json",
    "import_bitwarden_unsupported_format",
    "trusted_by_community_learn_more",
    "privileged_apps_description",
}
ELEMENT = re.compile(r'<(string|item)\b([^>]*)>(.*?)</\1>', re.S)


def rebrand(m: re.Match) -> str:
    tag, attrs, text = m.groups()
    name = re.search(r'name="([^"]+)"', attrs)
    if name and name.group(1) in KEEP:
        return m.group(0)
    text = re.sub(r"Bitwarden(?! Authenticator)", NAME, text)
    return f"<{tag}{attrs}>{text}</{tag}>"


changed = 0
for module in ("ui", "app"):
    for path in sorted((ROOT / module / "src/main/res").glob("values*/strings*.xml")):
        old = path.read_text(encoding="utf-8")
        new = ELEMENT.sub(rebrand, old)
        if new != old:
            path.write_text(new, encoding="utf-8")
            changed += 1
print(f"rebranded {changed} string files")
