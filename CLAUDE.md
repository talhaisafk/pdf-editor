# PDF editor — notes for working on this project

The owner is not a programmer: explain changes in plain words.

## Layout

- `docs/index.html` is the ONLY copy of the editor (HTML, CSS and JS in one file). Libraries sit next to it:
  pdf.js 3.11.174 (`pdf.min.js`, `pdf.worker.min.js`), pdf-lib 1.17.1 (`pdf-lib.min.js`), Inter 400/500 (latin woff2).
  Everything is local: no CDN, so it works offline and inside the Mac app.
- GitHub Pages serves `docs/` from the `main` branch: https://talhaisafk.github.io/pdf-editor/
  Pushing to `main` updates the site in about a minute.
- `mac-app/`: Swift app (WKWebView). `build.sh` compiles `main.swift`, copies `../docs` into the bundle
  and swaps the empty-state line to "Everything stays on this Mac." Bundle id `local.pdfeditor`, ad-hoc signed.
  Install by copying `mac-app/PDF Editor.app` to `~/Applications` (quit the running app first).
- claude.ai version: private artifact "PDF editor", slug `830e4b4a-74f2-484b-9318-7c3305e780ca`
  (https://claude.ai/artifact/HBdjYcQZQznXcGCL3Hc2xy). Republish from the `docs/` files with publish_files
  (needs the `downloads` capability; saving there goes through `claude.use('downloads')`).

## How the editor works (key points)

- pdf.js renders pages and gives text positions. Its worker runs on the main thread (worker script loaded as a
  plain script, `isEvalSupported:false`) because the claude.ai sandbox blocks workers.
- Edits are overlay items in unrotated PDF points (y down). Page rotation is a CSS transform; `toLocal` maps
  pointer positions back. pdf-lib draws everything into the exported file.
- "Edit text" = white rectangle over the original run + a new text item. The original text stays in the file.
- Text items are contenteditable and contain a `.grip` child (drag handle). Always use `caretIn` / `itemText` /
  `tnode` to place the caret or read text so the grip is skipped; otherwise WebKit types next to the grip.
- A freshly opened line (`fresh` set) is replaced by the first typed key (beforeinput); arrow/Home/End keys
  keep the text and jump to start or end.
- Save: Mac app → `webkit.messageHandlers.savePdf` (native Save window); claude.ai → downloads capability;
  website → `<a download>`.
- Code inside the main `<script>` is wrapped in a block `{ ... }`: `let` variables are not global, but
  function declarations are (handy for tests: `setTool('edit')`, `window.pdfEditorBuild`).

## Testing

- Chromium: serve docs (`python3 -m http.server 8791 --directory docs`) and run `node tests/browser-test.mjs http://localhost:8791/`.
- Safari engine: `tests/webkit-test.swift` (hidden WKWebView with occlusion detection off, real key events).
  Playwright's WebKit download gets stuck unpacking on this Mac, so use this instead.
- A background screenshot of the real Mac app shows blank pages while its window is covered: that is macOS
  pausing hidden web views, not a bug.
