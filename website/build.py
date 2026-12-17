#!/usr/bin/env python3
"""Builds the static website into website/_site (or the folder given as argument).

Every page in website/pages is an HTML fragment that starts with a JSON header
inside an HTML comment, for example:

    <!--{"title": "...", "description": "...", "lang": "en", "alt": "pl/"}-->

The app name and links come from site.json, so a rename is one edit there.
Standard library only, so it runs the same on a Mac and on GitHub Actions.
"""
import datetime
import os
import html
import json
import pathlib
import re
import shutil
import sys

ROOT = pathlib.Path(__file__).resolve().parent
REPO_ROOT = ROOT.parent
OUT = pathlib.Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else ROOT / "_site"

cfg = json.loads((ROOT / "site.json").read_text(encoding="utf-8"))
cfg["repo_url"] = f"https://github.com/{cfg['repo']}"
cfg["download_url"] = f"{cfg['repo_url']}/releases/latest"
# SITE_BASE_URL=http://localhost:8000 python3 build.py  -> local preview
cfg["base"] = os.environ.get("SITE_BASE_URL", cfg["base_url"]).rstrip("/")

TOKEN = re.compile(r"\{\{(\w+)\}\}")


def fill(text: str) -> str:
    def sub(m):
        key = m.group(1)
        if key not in cfg:
            raise KeyError(f"unknown placeholder {{{{{key}}}}}")
        return str(cfg[key])
    return TOKEN.sub(sub, text)


def read_page(path: pathlib.Path):
    raw = path.read_text(encoding="utf-8")
    m = re.match(r"\s*<!--(\{.*?\})-->\s*", raw, re.S)
    if not m:
        raise ValueError(f"{path}: missing JSON header")
    meta = json.loads(fill(m.group(1)))
    return meta, fill(raw[m.end():])


def url_for(rel: pathlib.Path) -> str:
    """pages/index.html -> '', pages/fancyzones-for-mac.html -> 'fancyzones-for-mac/'."""
    parts = list(rel.with_suffix("").parts)
    if parts[-1] == "index":
        parts = parts[:-1]
    return "".join(p + "/" for p in parts)


NAV = {
    "en": [("", "Home"), ("fancyzones-for-mac/", "Zones"),
           ("windows-shortcuts-on-mac/", "Keyboard"),
           ("find-my-mouse-mac/", "Mouse"),
           ("always-on-top-mac/", "Always On Top"),
           ("bulk-rename-files-mac/", "PowerRename")],
    "pl": [("pl/", "Start"), ("fancyzones-for-mac/", "Zones (EN)"),
           ("windows-shortcuts-on-mac/", "Klawiatura (EN)"),
           ("bulk-rename-files-mac/", "PowerRename (EN)")],
}
UI = {
    "en": {"download": "Download for Mac", "source": "Source code on GitHub",
           "free": "Free and open source (MIT). Native Swift. No tracking.",
           "disclaimer": "{name} is an independent open-source project. It is not affiliated with, endorsed by or sponsored by Microsoft or Apple. PowerToys, FancyZones and PowerRename are trademarks of Microsoft Corporation, used here only to describe compatibility of ideas. Mac and macOS are trademarks of Apple Inc.",
           "lang": "Polski", "skip": "Skip to content"},
    "pl": {"download": "Pobierz na Maca", "source": "Kod źródłowy na GitHubie",
           "free": "Darmowa i otwarta (MIT). Natywny Swift. Bez śledzenia.",
           "disclaimer": "{name} to niezależny projekt open source, niezwiązany z firmami Microsoft ani Apple i przez nie niewspierany. PowerToys, FancyZones i PowerRename są znakami towarowymi Microsoft Corporation, użytymi tu wyłącznie opisowo. Mac i macOS są znakami towarowymi Apple Inc.",
           "lang": "English", "skip": "Przejdź do treści"},
}


def render(meta, body, url):
    lang = meta.get("lang", "en")
    ui = UI[lang]
    base = cfg["base"]
    canonical = f"{base}/{url}"
    alt = meta.get("alt")
    hreflang = ""
    if alt is not None:
        other = "pl" if lang == "en" else "en"
        hreflang = (f'<link rel="alternate" hreflang="{lang}" href="{canonical}">\n'
                    f'<link rel="alternate" hreflang="{other}" href="{base}/{alt}">\n')
        if lang == "en":
            hreflang += f'<link rel="alternate" hreflang="x-default" href="{canonical}">\n'
    verify = '<meta name="robots" content="noindex">\n' if meta.get("noindex") else ""
    if cfg.get("google_site_verification"):
        verify += f'<meta name="google-site-verification" content="{html.escape(cfg["google_site_verification"])}">\n'
    ld = [{
        "@context": "https://schema.org",
        "@type": "SoftwareApplication",
        "name": cfg["name"],
        "operatingSystem": f"{cfg['min_macos']} or later",
        "applicationCategory": "UtilitiesApplication",
        "softwareVersion": cfg["version"],
        "license": "https://opensource.org/licenses/MIT",
        "offers": {"@type": "Offer", "price": "0", "priceCurrency": "USD"},
        "downloadUrl": cfg["download_url"],
        "codeRepository": cfg["repo_url"],
        "url": f"{base}/",
        "description": meta["description"],
        "author": {"@type": "Person", "name": cfg["author"], "url": f"https://github.com/{cfg['author']}"},
    }]
    faq = re.findall(r'<details class="faq"><summary>(.*?)</summary>(.*?)</details>', body, re.S)
    if faq:
        ld.append({
            "@context": "https://schema.org", "@type": "FAQPage",
            "mainEntity": [{"@type": "Question", "name": re.sub("<.*?>", "", q).strip(),
                            "acceptedAnswer": {"@type": "Answer", "text": re.sub(r"\s+", " ", re.sub("<.*?>", "", a)).strip()}}
                           for q, a in faq]})
    nav = "".join(
        f'<a href="{base}/{href}"{" aria-current=\"page\"" if href == url else ""}>{label}</a>'
        for href, label in NAV[lang])
    lang_link = f'<a class="lang" href="{base}/{alt}" hreflang="{"pl" if lang == "en" else "en"}">{ui["lang"]}</a>' if alt is not None else ""
    title = html.escape(meta["title"])
    desc = html.escape(meta["description"])
    return f"""<!DOCTYPE html>
<html lang="{lang}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title>
<meta name="description" content="{desc}">
<link rel="canonical" href="{canonical}">
{hreflang}{verify}<meta property="og:type" content="website">
<meta property="og:site_name" content="{html.escape(cfg['name'])}">
<meta property="og:title" content="{title}">
<meta property="og:description" content="{desc}">
<meta property="og:url" content="{canonical}">
<meta property="og:image" content="{base}/assets/social-preview.png">
<meta name="twitter:card" content="summary_large_image">
<meta name="theme-color" content="#120c26">
<link rel="icon" type="image/png" href="{base}/assets/icon.png">
<link rel="apple-touch-icon" href="{base}/assets/icon.png">
<link rel="stylesheet" href="{base}/style.css">
<script type="application/ld+json">{json.dumps(ld if len(ld) > 1 else ld[0], ensure_ascii=False)}</script>
</head>
<body>
<a class="skip" href="#main">{ui['skip']}</a>
<header class="top"><div class="wrap">
<a class="brand" href="{base}/{'pl/' if lang == 'pl' else ''}"><img src="{base}/assets/icon.png" alt="" width="32" height="32">{html.escape(cfg['name'])}</a>
<nav>{nav}{lang_link}</nav>
</div></header>
<main id="main">
{body}
<section class="cta wrap">
<a class="btn primary" href="{cfg['download_url']}">{ui['download']}</a>
<a class="btn" href="{cfg['repo_url']}">{ui['source']}</a>
<p class="muted">{ui['free']} {cfg['min_macos']}+ · Apple silicon &amp; Intel · v{cfg['version']}</p>
</section>
</main>
<footer class="wrap"><p class="muted small">{ui['disclaimer'].format(name=html.escape(cfg['name']))}</p>
<p class="muted small">© {datetime.date.today().year} {html.escape(cfg['author'])} · <a href="{cfg['repo_url']}/blob/main/LICENSE">MIT</a> · <a href="{base}/llms.txt">llms.txt</a></p></footer>
</body>
</html>
"""


def main():
    if OUT.exists():
        shutil.rmtree(OUT)
    (OUT / "assets").mkdir(parents=True)
    for f in (REPO_ROOT / "docs" / "assets").iterdir():
        if f.suffix in {".svg", ".png"}:
            shutil.copy2(f, OUT / "assets" / f.name)
    shutil.copy2(ROOT / "static" / "style.css", OUT / "style.css")
    shutil.copy2(REPO_ROOT / "llms.txt", OUT / "llms.txt")

    urls = []
    for page in sorted((ROOT / "pages").rglob("*.html")):
        rel = page.relative_to(ROOT / "pages")
        meta, body = read_page(page)
        url = url_for(rel)
        dest = OUT / url / "index.html" if url else OUT / "index.html"
        if rel.stem == "404":
            dest, url = OUT / "404.html", None
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_text(render(meta, body, url or ""), encoding="utf-8")
        if url is not None:
            urls.append(url)

    today = datetime.date.today().isoformat()
    base = cfg["base"]
    sitemap = ['<?xml version="1.0" encoding="UTF-8"?>',
               '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">']
    sitemap += [f"  <url><loc>{base}/{u}</loc><lastmod>{today}</lastmod></url>" for u in urls]
    sitemap.append("</urlset>")
    (OUT / "sitemap.xml").write_text("\n".join(sitemap) + "\n", encoding="utf-8")
    (OUT / "robots.txt").write_text(f"User-agent: *\nAllow: /\n\nSitemap: {base}/sitemap.xml\n", encoding="utf-8")
    (OUT / ".nojekyll").write_text("")
    print(f"Built {len(urls)} pages into {OUT}")


if __name__ == "__main__":
    main()
