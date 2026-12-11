# Brand kit (Admin → Marketing → Brand assets)

Made 7 Dec 2026 for Pooja (marketing). `build.mjs` draws every logo, Chotu, banner and frame from code and writes them to
`server/public/brand/` (served at app.aspiran.in/brand/ and admin.aspiran.in/brand/), plus `aspiran-brand-kit.zip`.

To change a banner: edit `build.mjs`, then from the repo root:

    pip install fonttools brotli          # only if wordmark.json must be made again
    python3 artefacts/brand/kit/wordmark.py artefacts/brand/kit/fonts/martel-latin-800-normal.woff2 > artefacts/brand/kit/wordmark.json
    node artefacts/brand/kit/build.mjs    # needs Playwright and Chrome

Sizes and safe areas: YouTube 2560×1440 (words inside the middle 1546×423), Quora Space 2070×414 (about 5:1; nothing at the
bottom left, where the Space's picture sits), X 1500×500, Facebook 1640×624, LinkedIn 1128×191, posts 1080×1350, stories 1080×1920.
The Hindi banners say "Exam" in English (Pooja's ask). Fonts: Martel and Mukta (Open Font License), copied from the books.
