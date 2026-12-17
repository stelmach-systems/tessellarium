# Website

The project's landing pages for search engines, published on GitHub Pages at the
address in `site.json` (`base_url`). Plain HTML, built by a small Python script
with no dependencies.

| Path | What it is |
|---|---|
| `site.json` | App name, repository, site address, version. **The only place to change when the app is renamed.** |
| `pages/` | Page bodies. `{{name}}`, `{{repo_url}}`, `{{download_url}}`, `{{base}}`, `{{version}}` are filled in from `site.json`. One page per search intent (PowerToys for Mac, FancyZones for Mac, Windows shortcuts on a Mac, find my mouse, always on top, bulk rename). `pl/` is the Polish home page. |
| `static/style.css` | Styles (dark and light mode). |
| `build.py` | Builds `_site/` with every page, `sitemap.xml`, `robots.txt`, `llms.txt` and the images from `docs/assets`. |

## Preview locally

```bash
SITE_BASE_URL=http://localhost:8000 python3 website/build.py /tmp/site
python3 -m http.server 8000 -d /tmp/site    # open http://localhost:8000
```

## Publish

Nothing is published by merging. The `Website` workflow runs only when started by
hand. After the PR is merged, run `scripts/publish-website.sh` on the Mac
(`--dry-run` first to see the steps). It enables Pages, deploys and sets the
repo's Website link.

Then, once:

1. Open [Google Search Console](https://search.google.com/search-console), add a
   **URL prefix** property with the site address.
2. Choose the **HTML tag** method, copy only the `content="…"` value into
   `google_site_verification` in `site.json`, commit, run the workflow again and
   click **Verify**.
3. In *Sitemaps*, submit `sitemap.xml`. Then use *URL inspection → Request indexing*
   on the home page.
4. Optional: the same in [Bing Webmaster Tools](https://www.bing.com/webmasters)
   (it can import the property from Google), which also feeds DuckDuckGo and
   several AI assistants.

## After every release

Bump `version` in `site.json`, add or update the module's page and run the
workflow again (`gh workflow run website.yml`).

## Renaming the app

Change `name` in `site.json` (and `repo` / `base_url` if the repository is
renamed; GitHub redirects the old repository address but **not** the old Pages
address). Rebuild. Page slugs such as `fancyzones-for-mac/` don't contain the
name, so they stay the same.
