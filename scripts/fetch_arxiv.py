#!/usr/bin/env python3
"""Fetch recent condensed-matter papers from arXiv and append to src/data/papers.json."""

import urllib.request
import urllib.parse
import xml.etree.ElementTree as ET
import json
import os
import sys
import time

CATEGORIES = [
    "cond-mat.str-el",     # strongly correlated electrons
    "cond-mat.mes-hall",   # mesoscale and nanoscale physics
    "cond-mat.supr-con",   # superconductivity
    "cond-mat.stat-mech",  # statistical mechanics
    "cond-mat.mtrl-sci",   # materials science
    "cond-mat.soft",       # soft condensed matter
]

DATA_FILE = "src/data/papers.json"
MAX_PAPERS = 500
MAX_PER_CATEGORY = 25

NS = {"a": "http://www.w3.org/2005/Atom"}


def strip_version(arxiv_id: str) -> str:
    """Normalise both old-style (cond-mat/0408370) and new-style (2405.12345) IDs."""
    if "/" in arxiv_id:
        base, num = arxiv_id.rsplit("/", 1)
        return f"{base}/{num.split('v')[0]}"
    return arxiv_id.split("v")[0]


def load_existing() -> list:
    if os.path.exists(DATA_FILE):
        with open(DATA_FILE) as f:
            return json.load(f)
    return []


def save(papers: list) -> None:
    os.makedirs(os.path.dirname(DATA_FILE), exist_ok=True)
    with open(DATA_FILE, "w") as f:
        json.dump(papers, f, indent=2, ensure_ascii=False)


def fetch_category(cat: str, max_results: int) -> bytes:
    params = urllib.parse.urlencode({
        "search_query": f"cat:{cat}",
        "start": 0,
        "max_results": max_results,
        "sortBy": "submittedDate",
        "sortOrder": "descending",
    })
    url = f"https://export.arxiv.org/api/query?{params}"
    req = urllib.request.Request(
        url, headers={"User-Agent": "physics-gap-explorer/1.0 (+github)"}
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        return resp.read()


def parse_feed(xml_data: bytes) -> list:
    root = ET.fromstring(xml_data)
    papers = []
    for entry in root.findall("a:entry", NS):
        raw_id = entry.find("a:id", NS).text.split("/abs/")[-1]
        base_id = strip_version(raw_id)
        papers.append({
            "arxiv_id": base_id,
            "title": " ".join(entry.find("a:title", NS).text.split()),
            "abstract": " ".join(entry.find("a:summary", NS).text.split()),
            "authors": [a.find("a:name", NS).text for a in entry.findall("a:author", NS)],
            "published": entry.find("a:published", NS).text,
            "categories": [c.attrib["term"] for c in entry.findall("a:category", NS)],
            "url": f"https://arxiv.org/abs/{base_id}",
        })
    return papers


def main() -> int:
    existing = load_existing()
    seen = {p["arxiv_id"] for p in existing}
    new_papers = []

    for cat in CATEGORIES:
        print(f"  fetching {cat} ...", flush=True)
        try:
            xml_data = fetch_category(cat, MAX_PER_CATEGORY)
        except Exception as e:
            print(f"    error: {e}", file=sys.stderr)
            continue
        time.sleep(3)  # arXiv asks for >= 3s between requests
        try:
            batch = parse_feed(xml_data)
        except ET.ParseError as e:
            print(f"    parse error: {e}", file=sys.stderr)
            continue
        for p in batch:
            if p["arxiv_id"] not in seen:
                new_papers.append(p)
                seen.add(p["arxiv_id"])
        print(f"    {len(batch)} returned, {len(new_papers)} new so far")

    merged = new_papers + existing
    merged.sort(key=lambda p: p["published"], reverse=True)
    merged = merged[:MAX_PAPERS]

    save(merged)
    print(f"total papers: {len(merged)} ({len(new_papers)} new)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
