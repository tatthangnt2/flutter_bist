# Import and export

*English* · [Tiếng Việt](../../../vi/testcase/catalog/data/import_export.md)

Aspect: Data (D) · Code: DIE · Related: DMD (files), DFM (formats), DUC (Vietnamese text), DBV (boundaries), ULD-03 (progress)
Checks importing data from a file (Excel, CSV) and exporting data to a file: template file, faulty files, errors reported by row, exported files that open, with all the data, in the correct format.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Importing files |
| 02 | Exporting files |

## 01. Importing files

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DIE-0101 | Downloading the template file | An import feature with a template file | 1. Download the template file 2. Open it | It opens, has the correct columns and includes instructions | P2 | All | Manual | |
| DIE-0102 | Importing a file that follows the template | A file that follows the template, with valid data | 1. Import it | All the rows are imported; a message gives the number of rows that succeeded | P1 | All | Manual, BIST | |
| DIE-0103 | Importing a file with faulty rows | A file with a few rows of wrong data | 1. Import it | Errors are reported by row, with the reason; whether the correct rows are imported is as designed (all or nothing, or row by row); if the project has not recorded its choice, the result is "not tested" | P1 | All | Manual | |
| DIE-0104 | Importing a file with a wrong template, a wrong format or no data | A file with a missing column / of the wrong type / with 0 rows | 1. Import it | A clear message; nothing is imported | P1 | All | Manual | Related: DNL-0304 |
| DIE-0105 | Importing a large file | One file at the limit and one file over the limit on the number of rows or the size | 1. Import each file | At the limit: it can be imported and progress is shown; over the limit: a message is shown | P2 | All | Manual | Related: DBV |
| DIE-0106 | Importing Vietnamese text, dates and numbers | A file with diacritics, dates in several formats, numbers with separators | 1. Import it | Text, dates and numbers are read correctly | P1 | All | Manual | Related: DUC, DTZ |
| DIE-0107 | Importing duplicates | A file with rows that duplicate each other / duplicate existing data | 1. Import it | Duplicates are handled as designed, with a clear message | P2 | All | Manual | Related: DDU |

## 02. Exporting files

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DIE-0201 | The exported file can be opened | A list with data | 1. Export it 2. Open the file with Excel / a viewer app | It opens, with the correct file name and the correct format | P1 | All | Manual | |
| DIE-0202 | The export has all the data that the filter shows | A filter is on | 1. Look at the export button 2. Export, open the file | The export button states its scope; the file has exactly the filtered rows (or all rows, as designed), with all the columns; if the project has not recorded its choice, the result is "not tested" | P1 | All | Manual | Related: FFL |
| DIE-0203 | Vietnamese text, numbers and dates in the exported file | Data with diacritics, amounts of money, dates | 1. Export 2. Open the file with Excel | No garbled characters, numbers are real numbers (they can be added up), dates are in the correct format | P1 | All | Manual | |
| DIE-0204 | Exporting an empty list | There is no data | 1. Export | The file has the column header row and no data rows | P3 | All | Manual | |
| DIE-0205 | Exporting a lot of data | Tens of thousands of rows | 1. Export | It finishes, shows progress and does not hang | P2 | All | Manual | Related: PPR |
| DIE-0206 | Saving / sharing the exported file on a phone | A phone app | 1. Export 2. Save to Files / share | It can be saved, and it can be opened from another app | P2 | Android, iOS | Real device | Related: INU-04 |
