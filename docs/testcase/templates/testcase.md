# \<Name of the subgroup>

Aspect: \<name of the aspect> (\<letter>) · Code: <3-letter code> · Related: \<codes of related subgroups, e.g. IFC (focus), RLC (app lifecycle)>
<1–2 sentences: what this subgroup checks>

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version (e.g. iOS 26+).
"Method" column: Manual (a tester on the app), Real device (manual, a real device is required), Widget (widget test), BIST, Tool (needs a measuring tool), Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | \<the situation the cluster is about> |
| 02 | <…> |

## 01. \<Situation of cluster 01>

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| \<XYY>-0101 | \<short name, one goal> | \<the state before the first step> | 1. \<step> 2. \<step> | \<a result that can be checked; when each product chooses the behavior, "As designed" with the choices and the sentence: if the project has not recorded its choice, the result is "not tested"> | P1 | All | Manual | \<related codes, the number of the criterion in a standard; leave empty if there is none> |

## 02. \<Situation of cluster 02>

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|

<!--
Rules:
- Code <aspect><subgroup, 2 letters>-<cluster, 2 digits><case, 2 digits>; given once, never changed, never reused.
- Duplicate or dropped case: delete the row and point every link to that code to the original code. A deleted code is not given again.
- A new case takes the next number in its cluster; a new cluster takes the next cluster number.
- Clusters are split by situation, not by object.
- One goal per case; write in general terms: no screen, project or framework names.
- One result per case, no "or". When designs can differ, write one case for each and put the design in Precondition; "As designed" is only for what each product really chooses.
- A case that belongs to several subgroups: put it in one main subgroup and name the others in Notes.
- The Vietnamese file gets the same row with the same code.
-->
