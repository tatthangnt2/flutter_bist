# File templates

*English* · [Tiếng Việt](../../vi/testcase/templates/README.md)

| Template | What it is for | Copy to |
|---|---|---|
| [testcase.md](testcase.md) | The case file of a new subgroup: cluster table, case tables with 9 columns, rules for codes | `catalog/<aspect>/<subgroup>.md` |
| [component.md](component.md) | The checklist of a component: design points to record first, linked cases, cases of its own, what does not apply, variants | `components/<name>.md` |

After copying, replace every `<…>` (together with the `\` in front of it, if any), add a row to the `README.md` of the target folder and run `check-cases.py` ([scripts](../scripts/README.md)).
