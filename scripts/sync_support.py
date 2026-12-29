"""Keep copyable papers self-contained. Edit shared/*.typ, then run this script."""

import argparse
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def sync(check=False):
    sources = sorted((ROOT / "shared").glob("*.typ"))
    papers = sorted(p.parent for p in ROOT.glob("*/main.typ"))
    if not sources or len(papers) != 18:
        raise ValueError("Expected shared sources and 18 standalone templates")
    stale = []
    acm = {"kdd", "www", "siggraph"}
    # The two AAAI-format kits use the same checklist parser.
    copies = [(ROOT / "aaai/reproducibility.typ", ROOT / "icaps/reproducibility.typ")]
    for folder in papers:
        for src in sources:
            if src.name == "acm.typ" and folder.name not in acm:
                continue
            copies.append((src, folder / "support" / src.name))
    for src, dest in copies:
        if dest.is_file() and dest.read_bytes() == src.read_bytes():
            continue
        if check:
            stale.append(str(dest.relative_to(ROOT)))
        else:
            dest.parent.mkdir(exist_ok=True)
            dest.write_bytes(src.read_bytes())
    if stale:
        raise ValueError("Out of sync: " + ", ".join(stale))
    print(f"{len(copies)} support files match in {len(papers)} standalone templates.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    sync(parser.parse_args().check)
