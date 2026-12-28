# Typst Universe release candidates

`catalog.json` contains one record per venue. The package name uses the prefix and the lower-case venue abbreviation. The year belongs in the description, so that future editions can use the same package name. RLC and RLJ share one package.

## Rebuild and verify

Use Python 3.11 or later with PyMuPDF and Pillow, Typst 0.15.0 or later, and the [Typst package checker](https://github.com/typst/package-check) (tested with 0.8.0). From the repository root, pick a fresh output directory.

```sh
out="$PWD/build/universe-0.1.0"
python3 scripts/universe.py --out "$out"
typst-package-check check --offline --ignore-system-fonts --keep-going \
  --package-cache-path unset --package-path "$out/packages" \
  "$out"/packages/preview/*/0.1.0
```

The generator runs `typst init` for each package and compiles each README example, including a labeled theorem, a cross-reference and a proof ending in a displayed equation. It generates a thumbnail from the original starter and validates review and named proofs. The build places the registry files in `packages/preview/<name>/0.1.0/`, the PDFs in `proofs/` and the validation summary in `checks.json`. To test an individual package before publication, use the local directory for both steps.

```sh
typst init --package-path "$out/packages" @preview/noisy-neurips:0.1.0 "$out/example"
typst compile --package-path "$out/packages" "$out/example/main.typ" "$out/example.pdf"
```

The starters use the same ordered font lists as the standalone templates. Add `--tex` to the generator to expose TeX Live fonts for proofs and thumbnails. The compiler also checks automatic fallback with system fonts hidden and an explicit `fonts=builtin` build. The package READMEs list the preferred families and differences from the venue files. The NeurIPS questionnaire requires a separately obtained official `checklist.tex`.

## Theorems and proofs

Each candidate bundles its venue's `amsthmst/lib.typ`, `amsthmst/src/*.typ` and `amsthmst/LICENSE` beside `layout.typ`. The package entry point re-exports the theorem helpers from the layout. The `paper` rule applies the venue settings, so the initialized project needs no extra show rule or package download.

In the NeurIPS example above, add the following to `paper.typ` after a section heading. For another venue, use the same package name and version as in its `main.typ`.

```typst
#import "@preview/noisy-neurips:0.1.0": theorem, proof

#theorem[Parity][The sum of two even integers is even.] <thm:even>
#proof[Write the integers as $2 a$ and $2 b$. Their sum is $2 (a + b)$.]

Apply @thm:even twice to obtain the result for three even integers.
```

The COLT and KR packages also accept the earlier `#theorem(kind: "Lemma", title: [A bound])[...]` syntax.

## Publication review

- Check the names against [Typst Universe](https://typst.app/universe/) and open registry pull requests. Confirm authorship, permission to publish each file, and the proposed license split. Only the editable files inside `template/` are proposed for MIT-0. The rest of the package uses MIT.
- Use `--repository https://github.com/OWNER/REPO` only for a verified public source URL. The build does not contact GitHub.
- Review the [registry guidelines](https://github.com/typst/packages/blob/main/docs/README.md) and inspect both proof sets. Include only the individual version directory in each proposed registry change. Keep build reports, proofs, and this catalog outside the registry.
- Local generation makes no commits, uploads, or pull requests.
