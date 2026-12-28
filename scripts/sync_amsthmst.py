"""Refresh the unmodified MIT-licensed runtime in each standalone template."""

import argparse
import json
from pathlib import Path
import shutil
import tomllib


ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="path to an amsthmst checkout")
    parser.add_argument("--check", action="store_true", help="report differences without writing")
    args = parser.parse_args()
    src = args.source
    package = tomllib.loads((src / "typst.toml").read_text(encoding="utf-8"))["package"]
    if (package["name"], package["license"], package["entrypoint"]) != ("amsthmst", "MIT", "lib.typ"):
        parser.error("expected an MIT-licensed amsthmst checkout with a lib.typ entry point")
    files = [Path("lib.typ"), Path("LICENSE"), *sorted(p.relative_to(src) for p in (src / "src").rglob("*.typ"))]
    if len(files) == 2 or not all((src / f).is_file() for f in files):
        parser.error("incomplete amsthmst source")
    catalog = json.loads((ROOT / "universe/catalog.json").read_text(encoding="utf-8"))
    changed = []
    for row in catalog:
        dest = ROOT / row["venue"].lower() / "amsthmst"
        for name in files:
            target = dest / name
            if target.is_file() and target.read_bytes() == (src / name).read_bytes():
                continue
            changed.append(str(target.relative_to(ROOT)))
            if not args.check:
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(src / name, target)
    if changed and args.check:
        raise SystemExit("Out of sync:\n" + "\n".join(changed))
    print(f"amsthmst {package['version']} / {len(catalog)} standalone templates / {len(changed)} files updated")


if __name__ == "__main__":
    main()
