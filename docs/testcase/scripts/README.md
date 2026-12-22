# Scripts

*English* · [Tiếng Việt](../../vi/testcase/scripts/README.md)

They need Python 3.8 or later and no extra packages. Run them in the `testcase/` folder.

| Script | What it is for | How to run it |
|---|---|---|
| `check-cases.py` | Checks the library after you add or edit cases: duplicate codes, wrong cluster, missing columns, links to codes that do not exist, wrong number of cases in the catalog. Exits with code 1 when there are errors | `python3 -X utf8 scripts/check-cases.py` |
| `update-catalog.py` | Counts the cases again and writes the numbers to `catalog/README.md`; reports case files that are not in the catalog yet. Run it before `check-cases.py` when you add or delete cases | `python3 -X utf8 scripts/update-catalog.py` |
| `bist-coverage.py` | Compares BIST scripts with the library: which cases have a script, which cases marked "BIST" have none, which codes in `tags` are not in the library. Reads `.bist`, `.ts` and `.json` scripts. Add `--all` to print the whole list of cases without a script | `python3 -X utf8 scripts/bist-coverage.py . <script folder>` |
