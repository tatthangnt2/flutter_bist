# BIST Editor for VS Code

Edit [flutter_bist](https://github.com/tatthangnt2/flutter_bist) test scripts in VS Code: the tree of suites and tests on the
left, the code of the selected item in the middle, problems while you type (red underline, Analysis panel).

- `*.bist` files open in BIST Editor. To see the plain text: right-click the tab, **Reopen Editor With… > Text Editor**
  (it is coloured as Dart).
- A JSON script in a `bist` folder (`assets/bist/login.json`): right-click the file, **Open With… > BIST Editor (JSON script)**.
- A script can use other `.bist` files (`import 'components/common.bist';`): the tree shows all of it, a change goes into the file it is
  written in, and Cmd / Ctrl + click on a helper or an `import` opens that file.
- **Search** above the tree (Ctrl / Cmd + Shift + F inside the editor): find and replace in every `.bist` file of the folder.
- Renaming or moving a `.bist` file or its folder in the Explorer corrects the `import` lines that lead to it.
- An item's `⋯` menu > **Export to a file…** / **Import from a file…**: one suite or test as a `.bist` file of its own.
- The same menu > **Include in the app's JSON**: untick it to keep a suite or test in the `.bist` file but out of the app.
- `+` menu > **Save JSON for the app…** writes the `.json` the app reads (or run `node bin/bist.mjs <folder> assets/bist`).

The editor works offline: nothing is loaded from the internet. Build: `npm run vsix` in `tools/editor`.
