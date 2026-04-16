# Deploying this site to GitHub Pages

The `docs/` folder in this repo is a complete static site — landing
page, privacy policy, and terms. GitHub Pages serves it directly.

## One-time setup

1. Push this repo to GitHub: `https://github.com/nalhamzy/parenting-pulse`
   (suggested name; the URLs in `STORE_LISTING.md` assume it).
2. **Repo → Settings → Pages**
   - **Source**: Deploy from a branch
   - **Branch**: `main`
   - **Folder**: `/docs`
3. Save. GitHub takes ~60 seconds to publish.
4. Confirm the site is live at:
   `https://nalhamzy.github.io/parenting-pulse/`
5. Paste that URL into App Store Connect and Play Console as:
   - Support URL: `https://nalhamzy.github.io/parenting-pulse/#support`
   - Marketing URL: `https://nalhamzy.github.io/parenting-pulse/`
   - Privacy URL: `https://nalhamzy.github.io/parenting-pulse/privacy.html`

## Updates

Every push to `main` that touches `/docs` re-publishes. No build step.

## Custom domain (optional)

If you buy `parentingpulse.app`:

1. Add a `CNAME` file inside `docs/` containing only `parentingpulse.app`.
2. In Settings → Pages → Custom domain, enter the same value.
3. At your DNS provider, set an `ALIAS` / `ANAME` / `A` records per
   GitHub's Pages docs. Enforce HTTPS after DNS propagates.

## Local preview

The `.nojekyll` file disables Jekyll processing so what you see locally
is what ships. Open `docs/index.html` in any browser to preview — or
run `python -m http.server 8000` inside `docs/` and open
`http://localhost:8000/`.
