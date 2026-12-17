#!/bin/sh
# Publishes the website (website/) on GitHub Pages and points the repo's
# "Website" link to it. Run on the Mac from the repo folder, with gh logged in
# as the repo owner, ONLY after the website PR is merged into main.
#
#   scripts/publish-website.sh            # enable Pages, deploy, set homepage
#   scripts/publish-website.sh --dry-run  # only print what would happen
set -e
cd "$(dirname "$0")/.."
REPO=$(python3 -c 'import json;print(json.load(open("website/site.json"))["repo"])')
URL=$(python3 -c 'import json;print(json.load(open("website/site.json"))["base_url"].rstrip("/")+"/")')
run() { echo "+ $*"; [ -n "$DRY" ] || "$@"; }
[ "$1" = "--dry-run" ] && DRY=1

echo "Repo: $REPO   Site: $URL"
# 1. Enable Pages with GitHub Actions as the source (ignore "already enabled").
run gh api -X POST "repos/$REPO/pages" -f build_type=workflow || echo "(Pages already enabled, continuing)"
# 2. Build and deploy.
run gh workflow run website.yml --repo "$REPO" --ref main
# 3. Show the site as the repo's Website link (About box).
run gh repo edit "$REPO" --homepage "$URL"
echo
echo "Done. In 1-2 minutes open $URL"
echo "Then add the site in Google Search Console and submit ${URL}sitemap.xml (see website/README.md)."
