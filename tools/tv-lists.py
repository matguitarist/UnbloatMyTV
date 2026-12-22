#!/usr/bin/env python3
"""Compare the catalog with the device lists of cleanyourtv and CleanMyTV, and write docs/SUPPORTED-TVS.md.

    git clone --depth 1 https://github.com/Gathin23/cleanyourtv /tmp/lists/cleanyourtv
    git clone --depth 1 https://github.com/wingedpanther/cleanmytv /tmp/lists/cleanmytv
    python3 -I tools/tv-lists.py /tmp/lists/cleanyourtv /tmp/lists/cleanmytv

It prints the packages those lists switch off that shared/catalog.json doesn't know, the most common
first: "package  lists-on  lists-off  comment". Write their entries by hand, in English and French,
and raise the catalog's version. Tick one only when several lists agree.
"""
import collections, glob, json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LINE = re.compile(r"^(#?)\s*([a-zA-Z]\w*(?:\.\w+)+)\s*(?:#\s*(.*))?$")

catalog = json.load(open(f"{ROOT}/shared/catalog.json", encoding="utf-8"))
entries = catalog["packages"] + catalog["keep"]
known = {e["id"] for e in entries if "id" in e}
prefixes = tuple(e["prefix"] for e in entries if "prefix" in e)

on, off, comment = collections.Counter(), collections.Counter(), {}
models = collections.defaultdict(set)
for repo in sys.argv[1:]:
    for path in glob.glob(f"{repo}/**/debloat*.txt", recursive=True):
        for line in open(path, encoding="utf-8", errors="replace"):
            if m := LINE.match(line.strip()):
                (off if m[1] else on)[m[2]] += 1
                if m[3]:
                    comment.setdefault(m[2], m[3].strip())
    for path in glob.glob(f"{repo}/**/tv.json", recursive=True):
        tv = json.load(open(path, encoding="utf-8"))
        name, brand = " ".join(str(tv.get("tv", "")).split()), str(tv.get("brand", "")).strip()
        brand = next((b for b in models if b.casefold() == brand.casefold()), brand)
        if name and brand:
            # The model, without the notes in brackets or after a comma.
            models[brand].add(re.split(r"\s*[(,;]", name)[0].replace("|", "/").replace("<", ""))

if not models:
    sys.exit(__doc__)

total = sum(len(m) for m in models.values())
with open(f"{ROOT}/docs/SUPPORTED-TVS.md", "w", encoding="utf-8") as out:
    out.write(f"""# TVs and boxes the list knows

The catalog knows many of the preinstalled apps seen on these {total} TVs, boxes and projectors from {len(models)} brands.
The models come from [cleanyourtv](https://github.com/Gathin23/cleanyourtv) and
[CleanMyTV](https://github.com/wingedpanther/cleanmytv), where their owners reported them; they were not
tested one by one with UnbloatMyTV. A model that isn't here works too: the app only shows what it
finds on your TV.

Made by `tools/tv-lists.py`.

| Brand | Models |
|---|---|
""")
    for brand in sorted(models, key=str.casefold):
        out.write(f"| **{brand}** | {', '.join(sorted(models[brand], key=str.casefold))} |\n")
print(f"docs/SUPPORTED-TVS.md: {total} models, {len(models)} brands\n")

for pkg, n in on.most_common():
    if pkg not in known and not pkg.startswith(prefixes or ("\0",)):
        print(pkg, n, off[pkg], comment.get(pkg, "")[:100], sep="\t")
