"""Exercise author-facing features in all standalone papers, without a network."""

import argparse
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import json
import re
import unicodedata

import pymupdf

from check import BASELINES, ROOT, compile_checked, require, tex_paths
from sync_support import sync


def compact(text):
    return "".join(unicodedata.normalize("NFKC", text).replace("\xad", "").split()).lower()


def starter(project):
    return (project / "main.typ").read_text().split('#include "paper.typ"')[0]


def inspect_visibility(doc, venue, named):
    text = compact("".join(p.get_text() for p in doc))
    metadata = compact(str(doc.metadata) + doc.get_xml_metadata())
    links = [l for p in doc for l in p.get_links()]
    all_text = text + metadata + compact("".join(l.get("uri", "") for l in links))
    for word in ("silverbay", "tr804", "newbridge", "skyweb", "2025-12-20",
                 "1901.12345v2", "rivertown", "testjournal", "northshore", "volumeseven",
                 "packageid", "8.51", "otherdetails", "1905.77777", "samplesid", "2024-10-21", "ownlink"):
        require(word in text, f"{venue} missing bibliography field {word}")
    require("oldlink" not in text and "\\url{" not in text, f"{venue} raw howpublished")
    for needle in ("algorithm1", "algorithm2", "1:evaluate", "8:return", "2:return", "trainingloop"):
        require(needle in text, f"{venue} missing {needle}")
    require(text.index("trainingloop") < text.index("initialize"), f"{venue} caption below algorithm")
    for needle in ("1(a)", "1(b)", "2(a)", "table1(a)", "eqs.(1)–(3)",
                   "figures1and2", "listing1", "listing2", "listing3", "listing4", "40start", "41finish"):
        require(needle in text, f"{venue} missing cross-reference or listing {needle}")
    require(text.index("sourcecode") < text.index("deftrain"), f"{venue} listing title position")
    fields = ["abstractidentity", "mirachen", "sponsoralpha", "awardbravo", "projectecho", "identitydelta"]
    if venue in {"kdd", "www", "siggraph", "aamas", "aaai", "icaps"}:
        fields.append("privaterights")
    if venue in {"kdd", "www", "siggraph", "aamas"}:
        require("testjournal8,2(2023),1–7.doi:10.1111/testjournal" in text, f"{venue} periodical format")
        require(any(l.get("uri") == "https://doi.org/10.1111/testjournal" for l in links),
                f"{venue} DOI link")
    if venue in {"kdd", "www", "siggraph"}:
        fields.extend(("privatedoi", "2099"))
        fields.extend(("assignedissue", "edition8855") if venue == "siggraph"
                      else ("assignedisbn", "proofcity", "proofvolume"))
        require(text.count("computingmethodologies") == 1 and "robotics" in text and "speech" in text,
                f"{venue} CCS grouping")
        require("doi.org/https://" not in all_text, f"{venue} DOI prefix repeated")
    for field in fields:
        require((field in all_text) == named, f"{venue} incorrect visibility for {field}")
    for value in ("northuniversity", "sharedcenter", "equalcontribution", "deltalab",
                  "0000-0002-1825-0097", "sam@example.org"):
        require((value in all_text) == named, f"{venue} visibility for {value}")
    orcid = any("orcid.org" in l.get("uri", "") for l in links)
    require(orcid == (named and venue not in {"aaai", "icaps"}), f"{venue} ORCID link")
    if named:
        require(text.count("deltalab") == 1, f"{venue} duplicate author note")
        if venue in {"icml", "ijcai", "rlj", "eccv", "aaai", "icaps", "kr"}:
            require(text.count("sharedcenter") == 1, f"{venue} duplicated institution")
        if venue == "icml":
            require("correspondenceto:mirachen" in text and "alex@example.org" not in text,
                    "ICML corresponding authors")
    if not named:
        require(not doc.metadata.get("author"), f"{venue} review metadata")


def check_paper(venue, mode, out, fonts, strict):
    project = ROOT / venue
    dest = out / f"{venue}-{mode}.pdf"
    cmd = ["typst", "compile", *fonts, "--input", "mode=" + mode]
    source = '#import "lib.typ": named-only\n' + starter(project)
    source = source.replace("  abstract: [", "  abstract: [#named-only[AbstractIdentity] ")
    options = ""
    if venue in {"aamas", "www", "kdd", "siggraph"}:
        options = "rights: [PrivateRights],"
        if venue != "aamas":
            options += 'doi: "https://doi.org/10.0000/PrivateDOI", publication-year: 2099,'
            if venue == "siggraph":
                options += 'article-number: [Edition8855], publication-date: [AssignedIssue],'
            else:
                options += 'isbn: "AssignedISBN", booktitle: [ProofVolume], conference-info: [ProofCity],'
            source = source.replace("weight: 500),),", """weight: 500),
             (area: [Computing methodologies], topic: [Robotics], weight: 300),
             (area: [Science], topic: [Speech], weight: 100),),""")
    if venue in {"aaai", "icaps"}:
        options = "notice: [PrivateRights],"
    if venue == "jmlr":
        source = source.replace("anonymous: false", "anonymous: review")
    authors = """  affiliations: (north: "North University", hub: (institution: "Shared Center", city: "Lima", country: "Peru")),
  authors: (
    (name: "Mira Chen", affiliations: ("north", "hub"), email: "mira@example.org",
     equal: true, corresponding: true, orcid: "0000-0002-1825-0097", note: [Work done at DeltaLab.]),
    (name: "Sam Rivera", affiliations: ("hub",), email: "sam@example.org",
     equal: true, corresponding: true, note: [Work done at DeltaLab.]),
    (name: "Alex Kim", affiliation: "Shared Center, Lima, Peru", email: "alex@example.org"),
  ),"""
    source = re.sub(r"  authors: \(.*?\n  \),", authors, source, flags=re.S)
    source = source.replace("#show: paper.with(", "#show: paper.with(" + options)
    bib = (ROOT / "scripts/features.bib").read_text()
    source += (ROOT / "scripts/authoring.typ").read_text()
    source += '''
#import "lib.typ" as tools

= Experiments
We compare @art and @conf.

#tools.named-only[IdentityDelta]
#tools.acknowledgments[SponsorAlpha]
#tools.funding[AwardBravo]
#tools.author-contributions[ProjectEcho]
#bibliography(bib-data(''' + json.dumps(bib) + '''), style: bib-style, full: true)
'''
    compile_checked([*cmd, "-", dest], project, venue, source=source, strict=strict)
    with pymupdf.open(dest) as doc:
        inspect_visibility(doc, venue, mode == "final")
    if venue == "cvpr":
        backrefs = starter(project) + '''
= Main
First @transformer. Again @transformer.
#bibliography("references.bib", style: bib-style)
#show: supplementary
= Details
See @transformer.
'''
        pdf = out / f"backrefs-{mode}.pdf"
        compile_checked([*cmd, "-", pdf], project, venue, source=backrefs, strict=strict)
        with pymupdf.open(pdf) as doc:
            require("1,s1" in compact(doc[0].get_text()), "CVPR merged page labels")
            require(any(l.get("page") == 1 for l in doc[0].get_links()), "CVPR supplement link")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT / "build/features")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--tex", action="store_true")
    group.add_argument("--builtin", action="store_true")
    parser.add_argument("venues", nargs="*")
    args = parser.parse_args()
    sync(check=True)
    venues = args.venues or sorted(BASELINES)
    require(set(venues) <= BASELINES.keys(), "Unknown venue")
    fonts = tex_paths() if args.tex else ["--ignore-system-fonts", "--input", "fonts=builtin"]
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=True)
    jobs = [(venue, mode) for venue in venues for mode in ("review", "final")]
    with ProcessPoolExecutor(max_workers=4) as pool:
        results = [pool.submit(check_paper, *job, out, fonts, not args.tex) for job in jobs]
        for (venue, mode), result in zip(jobs, results):
            try:
                result.result()
            except Exception as error:
                raise RuntimeError(f"{venue} {mode}: {error}") from error
    print(f"{len(jobs)} authoring examples passed.")


if __name__ == "__main__":
    main()
