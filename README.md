# PDF editor

A free PDF editor. No sign-in, and your files never leave your device.

**Use it online:** https://talhaisafk.github.io/pdf-editor/

Open a PDF, change existing words, add text, highlight, white-out, draw, add images, and rotate, reorder, delete or merge pages. Then download the edited file.

## What's in this project

| Folder | What it is |
| --- | --- |
| `docs/` | The editor itself. GitHub Pages serves this folder as the website. |
| `mac-app/` | A small Mac app that wraps the same editor so it works offline. |
| `tests/` | Automatic checks for text editing and downloading. |

There is one copy of the editor (`docs/index.html`). The website, the Mac app and the claude.ai version are all made from it.

## Build the Mac app

```bash
mac-app/build.sh
```

This makes `mac-app/PDF Editor.app`. Copy it into your Applications folder.

## Known limits

- Changing existing words puts a white box over the old words and new text on top. The old words are still inside the file, so don't use it to hide private information.
- New text uses one of three basic fonts (plain, classic, typewriter).
- Letters outside the Latin alphabet (for example Arabic or Urdu) and emoji become "?" in the saved file.
- Password-protected PDFs can't be opened.

## Credits

Built with [pdf.js](https://mozilla.github.io/pdf.js/) (Apache 2.0), [pdf-lib](https://pdf-lib.js.org/) (MIT) and the [Inter](https://rsms.me/inter/) font (SIL Open Font License).
