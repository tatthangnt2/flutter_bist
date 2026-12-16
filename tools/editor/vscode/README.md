# BIST Editor for VS Code

Edit [flutter_bist](https://github.com/tatthangnt2/flutter_bist) test scripts in VS Code: the tree of suites and tests on the
left, the code of the selected item in the middle, problems while you type (red underline, Analysis panel).

- `*.bist` files open in BIST Editor. To see the plain text: right-click the tab, **Reopen Editor With… > Text Editor**
  (it is coloured as Dart).
- A JSON script in a `bist` folder (`assets/bist/login.json`): right-click the file, **Open With… > BIST Editor (JSON script)**.
- `+` menu > **Save JSON for the app…** writes the `.json` the app reads (or run `node bin/bist.mjs <folder> assets/bist`).

The editor works offline: nothing is loaded from the internet. Build: `npm run vsix` in `tools/editor`.
