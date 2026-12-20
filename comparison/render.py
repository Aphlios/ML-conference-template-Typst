"""Render Memory Limits in Delayed Prediction with each current venue layout."""
import argparse
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from check import compile_checked, tex_paths
from compare import VENUES


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT / "build" / "typst",
                        help="Directory for the 18 review PDFs")
    args = parser.parse_args()
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=True)
    cmd = ["typst", "compile", "--root", ".", "--creation-timestamp", "1797724800",
           "--input", "mode=review", *tex_paths()]
    missing = set()
    for label in VENUES:
        venue = label.lower()
        output = out / f"{venue}-review.pdf"
        options = ["--input", f"venue={venue}", "comparison/typst/main.typ", str(output)]
        missing.update(compile_checked(cmd + options, ROOT, venue))
    if missing:
        print("Unavailable optional font families:", ", ".join(sorted(missing)))
    print(f"Rendered {len(VENUES)} review PDFs in {out}")


if __name__ == "__main__":
    main()
