#!/usr/bin/env bash
# ── VSM Environmental Monitor — GitHub deploy script ──────────────
# Run once from this directory to create the repo and push all files.
# Requires: git, gh (GitHub CLI — https://cli.github.com)
#
# Usage:
#   chmod +x deploy.sh
#   ./deploy.sh
#   ./deploy.sh --private          # create as private repo
#   ./deploy.sh --repo my-repo     # custom repo name
# ──────────────────────────────────────────────────────────────────

set -euo pipefail

REPO_NAME="vsm-env-monitor"
PRIVATE_FLAG="--public"
DESCRIPTION="Real-time VSM S1–S5 environmental monitor — NOAA · Open-Meteo · Sentinel-2 · NASA POWER · Three.js"

# Parse args
while [[ $# -gt 0 ]]; do
  case $1 in
    --private)   PRIVATE_FLAG="--private"; shift ;;
    --repo)      REPO_NAME="$2"; shift 2 ;;
    *)           shift ;;
  esac
done

echo "⬡ VSM Monitor Deploy"
echo "  repo: $REPO_NAME"
echo "  visibility: ${PRIVATE_FLAG/--/}"
echo ""

# Check dependencies
for cmd in git gh; do
  if ! command -v "$cmd" &>/dev/null; then
    echo "✘ '$cmd' not found. Install: https://cli.github.com" >&2
    exit 1
  fi
done

# Authenticate check
if ! gh auth status &>/dev/null; then
  echo "→ Logging in to GitHub..."
  gh auth login
fi

GH_USER=$(gh api user -q .login)
echo "→ Authenticated as: $GH_USER"

# Create repo
echo "→ Creating repo: $GH_USER/$REPO_NAME"
gh repo create "$REPO_NAME" \
  $PRIVATE_FLAG \
  --description "$DESCRIPTION" \
  --source . \
  --remote origin \
  --push \
  2>/dev/null || true

# Init git if needed
if [ ! -d ".git" ]; then
  git init
  git add -A
  git commit -m "feat: initial VSM environmental monitor

S1–S5 live data streams: Open-Meteo soil, NOAA weather, RothC carbon
model, Copernicus Sentinel-2 STAC, NASA POWER. Three.js VSM tower
visualization with algedonic bypass channel."
fi

# Set remote and push
if ! git remote get-url origin &>/dev/null; then
  git remote add origin "https://github.com/$GH_USER/$REPO_NAME.git"
fi

git branch -M main
git push -u origin main

# Enable GitHub Pages
echo "→ Enabling GitHub Pages (Actions source)..."
gh api \
  --method PUT \
  -H "Accept: application/vnd.github+json" \
  "/repos/$GH_USER/$REPO_NAME/pages" \
  -f build_type=workflow \
  2>/dev/null || echo "  (Pages already configured or needs manual enable)"

echo ""
echo "✔ Done."
echo "  Repo:  https://github.com/$GH_USER/$REPO_NAME"
echo "  Pages: https://$GH_USER.github.io/$REPO_NAME"
echo ""
echo "  GitHub Pages deploys in ~60 seconds after the Actions workflow runs."
echo "  Check status: gh run watch"
