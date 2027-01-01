"""Stamp canonical links, og:url, and homepage JSON-LD onto built pkgdown HTML."""

from __future__ import annotations

import html
import json
import shutil
import sys
from pathlib import Path

BASE_URL = "https://haozeke.github.io/bayescomp/"
HOME_DESC = (
    "Fit Bayesian hierarchical models to computational method benchmarks in R "
    "with brms, cmdstanr, LOO-CV diagnostics, and targets pipelines."
)
OG_IMAGE = BASE_URL + "og-card.png"


def _canonical_for(rel: str) -> str:
    if rel == "index.html":
        return BASE_URL
    if rel.endswith("/index.html"):
        return BASE_URL + rel[: -len("index.html")]
    return BASE_URL + rel


def stamp_site(site_dir: Path) -> int:
    count = 0
    for page in sorted(site_dir.rglob("*.html")):
        text = page.read_text(encoding="utf-8")
        if "</head>" not in text:
            continue
        rel = page.relative_to(site_dir).as_posix()
        canonical = _canonical_for(rel)
        e_url = html.escape(canonical, quote=True)
        additions: list[str] = []
        if 'rel="canonical"' not in text:
            additions.append(f'<link rel="canonical" href="{e_url}">')
        if 'property="og:url"' not in text:
            additions.append(f'<meta property="og:url" content="{e_url}">')
        if rel == "index.html" and 'application/ld+json' not in text:
            ld = {
                "@context": "https://schema.org",
                "@type": "SoftwareSourceCode",
                "name": "bayescomp",
                "description": HOME_DESC,
                "url": BASE_URL,
                "codeRepository": "https://github.com/HaoZeke/bayescomp",
                "programmingLanguage": "R",
                "image": OG_IMAGE,
            }
            additions.append(
                '<script type="application/ld+json">'
                + json.dumps(ld, ensure_ascii=True)
                + "</script>"
            )
        if additions:
            block = "\n".join(additions) + "\n"
            text = text.replace("</head>", block + "</head>", 1)
            page.write_text(text, encoding="utf-8")
            count += 1
    return count


def publish_well_known(site_dir: Path) -> None:
    src = Path(__file__).resolve().parents[1] / "pkgdown" / "well-known"
    if src.is_dir():
        shutil.copytree(src, site_dir / ".well-known", dirs_exist_ok=True)
    (site_dir / ".nojekyll").touch()


def main() -> None:
    site = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("docs")
    stamped = stamp_site(site)
    publish_well_known(site)
    print(f"Stamped SEO tags on {stamped} pkgdown HTML pages")


if __name__ == "__main__":
    main()
