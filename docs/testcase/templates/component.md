# \<Name>: \<short description of the component>

Use when: \<which screens, which builds need this checklist>

Platform: \<Android, iOS, Web> · Real device needed for: \<the cases marked "Real device", or "none">

Corresponds to: \<the component in each framework, e.g. Flutter `ElevatedButton`, web `<button>`>. A project that uses this checklist also records `Class:` and `Code file:` of the component in the project.

This checklist has only the cases common to every variant of the component. Each line links to the cluster that holds the case in the library; find the case row by its code, and do not copy the case text here.

## Design points to record before testing

Record the points below before testing; a case that says "as designed" is checked against them.

- \<design point>: \<choice 1 | choice 2>

## 1. \<group of situations>

- [\<code>. \<case name>](../catalog/\<aspect>/\<subgroup>.md#\<cluster anchor>): \<how it applies to the component; leave out if nothing to say>

## 2. \<group of situations>

- [\<code>. \<case name>](../catalog/\<aspect>/\<subgroup>.md#\<cluster anchor>)

## Cases of its own

Only cases that are true for this component alone. A case that also fits another component goes into a subgroup file in `catalog/` (with a new code) and is linked above.

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| \<Name>-01 | | | | | | | | |

## Not applicable

- \<aspect, subgroup or case code>: \<why it is not run for this component>

## Notes for variants

Cases that apply to one variant only. There are no variant files yet; a variant file inherits this checklist, then adds or removes cases.

- \<variant>: \<codes of the cases to add or drop, and why>
