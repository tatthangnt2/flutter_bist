# Test case library

*English* · [Tiếng Việt](../vi/testcase/README.md)

General situations to test on the web and in apps (iOS, Android), at three levels:

- **[Catalog](catalog/README.md)**: every case, by 8 aspects → subgroups → cases.
- **[Components](components/README.md)**: the cases to run for one UI component (15 components: button, input, list, dialog, keyboard…).
- **[Workflows](workflows/README.md)**: the cases to run for a flow across several screens, e.g. signing in.
- **Known issues**: why a recurring kind of bug happens, how to find it in the code and how to fix it, e.g. [keyboard](known-issues/keyboard.md).

The component and workflow checklists only point to case codes in the library; they do not repeat the text of the cases.

## How to use it

| You want to | Do this |
|---|---|
| Test a feature or a screen | Open the [catalog](catalog/README.md), pick the related subgroups, take the P0 and P1 cases first |
| Test a component | Open its file in [components](components/README.md), fill in "Design points to record before testing", then run the cases it links to |
| Find the cause of a recurring kind of bug and how to fix it | Open its page in `known-issues/`, e.g. [keyboard](known-issues/keyboard.md) |
| Find a case by its code, e.g. `IKB-0201` | The first 3 letters are the subgroup code: look it up in the [catalog](catalog/README.md) to get the file, then find the code in that file |
| Attach a case to a BIST script | Put the case code in the `tags` of the script, e.g. `"tags": ["IKB-0201"]` |
| See which cases already have a BIST script | Run `bist-coverage.py`, see [scripts](scripts/README.md) |
| Add a case | Add a row to the right subgroup file with the next number in its cluster, then run `update-catalog.py`, `check-cases.py` and, in the root folder, `tools/update_testcase.py` (the functions of `testcase`), then `npm run build` in `tools/editor` |
| Add a subgroup or a component | Copy a template from [templates](templates/README.md) |

You do not need to run the whole library. Each project picks the cases that fit its features and records the codes it picked.

## Structure

```text
testcase/
├── README.md        # this file
├── catalog/         # the cases, one folder per aspect; README.md is the list
├── components/      # one checklist per component
├── workflows/       # one checklist per flow
├── known-issues/    # known issues: cause, how to find it in the code, how to fix it
├── templates/       # templates for a case file and a component file
└── scripts/         # check case codes, count cases, compare with BIST scripts
```

## Conventions

- **Case codes** are given once, never changed, never reused. A cluster may have gaps in its numbers because duplicate cases were removed; do not fill them.
- **Priority:** P0 blocks the release, P1 important, P2 should have, P3 rare.
- **Method:** Manual, Real device (manual, a real device is required), Widget (widget test), BIST, Tool (needs a measuring tool), Expert (needs a specialist).
- **"As designed"** in the Expected result column means that each product chooses the behavior: compare with the design of that product. If the project has not recorded its choice, the result is "not tested", and it does not count as a pass. The common choices are listed under "Design points to record before testing" in each component file and at the end of the [components](components/README.md) page.
- **The text of a case** is general and names no screen and no project. Use test data, never the data of real users.
- **Known issues** only talk about frameworks and platforms (iOS, Swift, Android, Flutter…) and name no project; they point to cases by their code in the library.
- **Two languages:** the library exists in English (`docs/testcase/`) and Vietnamese (`docs/vi/testcase/`), with the same files and the same case codes. Change a case in both at the same time.
