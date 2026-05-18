# Lessons Learned (Cross-Product)

This file accumulates issues, fixes, and tips discovered during builds. Future
builds should read this before starting and apply the fixes preemptively.

## Tooling

### LL-001: td-query.py split_statements must respect string literals

**Discovered:** BerkaLoanRisk build (2026-05-08)

**Symptom:** Teradata error 3760 "String not terminated before end of text" when
running a SQL file containing INSERT statements where a string literal contains a
semicolon (e.g. `'In scope: ...; out of scope: ...'`).

**Root cause:** The original `split_statements` in `scripts/td-query.py` used
`cleaned.split(";")` which splits inside quoted literals.

**Fix codified:** `scripts/td-query.py` now tracks single-quote state when splitting
and only splits on unquoted semicolons. The fix handles `''` escaped quotes too.

**For future builds:** No action needed - the fix is in place. If the script is
re-cloned from the framework template, verify split_statements handles string
literals correctly.

## Teradata SQL Syntax

### LL-002: Use NEW JSON('...') not JSON '...' for JSON literals in Teradata 20

**Discovered:** BerkaLoanRisk build (2026-05-08)

**Symptom:** Teradata error 3707 "Syntax error, expected something like ')' or ',' between the 'JSON' keyword and the string '{...}'."

**Root cause:** SQL-standard `JSON '{"key":"value"}'` literal syntax is not supported
by Teradata 20 in INSERT statements. Teradata expects the JSON constructor function
`NEW JSON(string)`.

**Fix:** In any INSERT or expression context that needs a JSON value, use
`NEW JSON('{"key":"value"}')` instead of `JSON '{"key":"value"}'`.

**Recommendation:** Add this rule to the `teradata-sql` skill validation checklist:

> [ ] No `JSON 'literal'` syntax in INSERT statements - use `NEW JSON('literal')`

### LL-003: Avoid using SQL keywords or data type names as table aliases

**Discovered:** BerkaLoanRisk build (2026-05-08)

**Symptom:** Risk of "table does not exist" or unexpected parse errors when using
short aliases like `int`, `dec`, `var`, etc. that match Teradata data type names.

**Existing guidance:** `teradata-sql` skill already calls out reserved aliases
(`cm`, `qc`, `at`, `by`, `in`, `is`, `no`, `of`, `on`, `or`, `to`). The data-type
name overlap is a related concern.

**Recommendation:** Use 3+ character descriptive aliases (`itx` for interaction,
`stg` for staging, `lon` for loan, `acc` for account, `dsp` for disposition,
`cli` for client, `dlg` for data_lineage, `lrn` for lineage_run, `dqm` for
data_quality_metric) consistently. The alias should be a meaningful contraction of
the table name, not a generic short string.

## Process

### LL-004: Always run source profiling before generating Domain DDL

**Discovered:** BerkaLoanRisk build (2026-05-08)

**Symptom:** The requirements doc said `disp_type` values were `'OWNER'` and
`'DISPONENT'` literals. Actual data uses single-character codes `'O'` and `'D'`.
Without profiling, Loan_Enriched would have filtered on `'OWNER'` and returned zero
rows.

**Recommendation:** Source profiling (Deliverable 2.5) must be a hard gate before
the Domain brief. Verify:
- Actual column names (DBC.ColumnsV)
- Distinct values for any column referenced in a filter
- NULL rates for nullable columns
- Row counts to validate join cardinality assumptions

### LL-005: Document the "all modules considered" pattern in Module_Registry

**Discovered:** BerkaLoanRisk build (2026-05-08)

**Observation:** Recording PLANNED rows in Module_Registry for Search and Prediction
(out-of-scope for v1) made the deferral story explicit and queryable. Anyone
reading the data product can see the full design intent without needing external
documentation.

**Recommendation:** Keep the "every module considered must have a Module_Registry
row" pattern. The Memory standard already requires this; treat it as a hard rule.

### LL-006: Validate documentation completeness with a counting query before sign-off

**Discovered:** BerkaLoanRisk build (2026-05-08)

**Recommendation:** Before declaring a build complete, run:

```sql
SELECT source_module, COUNT(*) AS decision_count
FROM {Product}_Memory.v_Current_Decisions
GROUP BY 1;
```

Every deployed module must show >= 3. Add similar checks for Business_Glossary
(>= 3 per module) and Query_Cookbook (>= 1 per module + the mandatory
QC-SEMANTIC-001 bootstrap and QC-SEMANTIC-002 ERD recipes).
