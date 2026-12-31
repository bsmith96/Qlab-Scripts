# QLab Advanced Scripts · GitHub Pages

Use Node 24 and pnpm 11 from the site directory.

```sh
pnpm install --frozen-lockfile
pnpm dev --host 127.0.0.1
```

Open [the local site](http://127.0.0.1:4321/Qlab-Scripts/). Run `pnpm build` to generate static HTML and check internal links, fragments and assets. Run `pnpm preview --host 127.0.0.1` to serve the build.

## Refresh the English documentation

Run `pnpm sync:wiki` with the wiki checked out next to the repository as `Qlab-Scripts.wiki`. For another location use `node tools/sync-wiki.mjs /path/to/wiki`. This reads local edits, including uncommitted files. Review the resulting changes before publishing.

The importer rebuilds `src/wiki` and `public/wiki`. Edit the original Markdown in the wiki. The importer resolves internal links, copies referenced media and converts simple Mermaid diagrams to text relationships. The old translations in `src/docs` are retained outside the build. Commit the generated snapshot with the site to allow builds without a second checkout.

## Script library

The catalog reads the V4 and V5 AppleScript files at build time. Matching paths share one card. The newest supported major supplies the summary. Each version links to its own source, dependencies, permissions and release. Use `src/scripts.json` to map filenames to categories and shared guides. Run `python3 tools/shortcuts.py` after changing the Default templates. Template bindings can differ from a rehearsal workspace.

## Publish

Select GitHub Actions as the Pages source in the repository settings. After pushing the reviewed site and workflow to the default branch, run **Publish QLab Scripts** manually from Actions. It uploads only `site/dist`. The project URL is configured for the `/Qlab-Scripts/` base path. Wiki changes require a new snapshot and deployment.
