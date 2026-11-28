# restifycapl presentation

Slidev slide deck about restifycapl (the slides are in English). Published at <https://can-tools.github.io/restifycapl/>. Only the source is in git; the built site is not committed.

## Requirements

- Node 20.12 or newer (the `@slidev/cli` 52.18.0 requirement). CI uses Node 24.
- Dependencies are pinned exactly in `package.json`; `package-lock.json` is committed.

## Commands

Run these in `presentation/`.

```sh
npm ci
npm run dev
npm run build
```

- `npm ci`: install the pinned dependencies (once, and after `package-lock.json` changes).
- `npm run dev`: live preview with hot reload. The presenter view is at `/presenter`.
- `npm run build`: build the static site into `dist/` (see below).

## Layout

- `slides.md` is the entry point. It holds the title slide and imports each section with `src:` from `pages/NN-*.md`.
- Each file in `pages/` holds the slides of one section, separated by `---`.

## Building the static version

`npm run build` runs `slidev build --base /restifycapl/ --out dist` and writes plain HTML, JS and CSS to `presentation/dist/`. `dist/` is gitignored; never edit or commit it.

The base path is `/restifycapl/` because GitHub Pages serves the project under a sub-path. Without it, assets are requested from the site root and return 404.

Absolute asset paths written by hand in CSS or inline styles may not get the prefix. After adding such paths, check the built output.

### Previewing the static build locally

Because of the base path, the `dist/` output expects to be served under `/restifycapl/`. Serving `dist/` directly as the site root returns 404 for every asset. To preview the exact build that is published, place a copy of `dist/` in a folder named `restifycapl` and serve its parent:

```powershell
npm run build
$site = Join-Path $env:TEMP 'restifycapl-site'
Remove-Item $site -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory $site | Out-Null
Copy-Item dist (Join-Path $site 'restifycapl') -Recurse
npx --yes serve $site -l 5058
```

Open <http://localhost:5058/restifycapl/>. Stop the server with Ctrl+C. Reloading a slide URL such as `/restifycapl/2` returns 404 with plain `serve`; navigate from the first slide instead.

## Publishing

- A push to `main` that changes `presentation/**` or `.github/workflows/pages.yml` runs `.github/workflows/pages.yml`: build, then deploy.
- Pull requests with those changes only build; they never deploy.
- The workflow can also be started manually (`workflow_dispatch`).
- Pages is not a required check.

One-time repository setting: Settings > Pages > Source = GitHub Actions. The `github-pages` environment must allow deployment from `main`.

## Notes

- The status claims on the status slide (`pages/07-status.md`) must stay consistent with the project status in the root [README](../README.md).
- Code on slides is copied by hand unless it is imported with `<<<`; it does not follow changes in the repository on its own.
