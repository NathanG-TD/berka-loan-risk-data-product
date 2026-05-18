# BerkaLoanRisk - Access Layer

**Module:** Access (Phase 4 - post-v1 extension)
**Database:** `BerkaLoanRisk_Access`
**Version:** 1.0.0
**Status:** DEPLOYED

## Purpose

The Access Layer is the single, governed read surface for the BerkaLoanRisk data product. Every downstream consumer - human or machine - reads through this database. No role is granted SELECT on `BerkaLoanRisk_Domain` directly.

The Access Layer:
1. Hides SCD2 plumbing (`*_key` surrogate columns, `valid_from`, `valid_to`, `is_current`, `is_deleted`).
2. Hides raw PII - `client_birth_date` is never exposed; views surface `client_age_at_grant_yrs` and a derived `client_age_band`.
3. Maps consumer audiences to Teradata roles, and roles to a tightly-scoped set of views.
4. Publishes a fully denormalized wide view (`v_loan_flat`) suitable for REST APIs and ML feature pipelines.
5. Registers itself in the Semantic and Memory modules so agents discover it.

## Audience and Roles

Three baseline roles are created in the system catalog. Users are NOT created here; assigning users to roles is an operational task (see "How to grant a user a role" below).

| Role | Audience | Granted SELECT on |
|---|---|---|
| `loan_analyst_role` | Loan analysts running portfolio queries | `v_loan_analyst` |
| `risk_manager_role` | Risk managers reviewing default exposure | `v_risk_manager`, `v_client_360` |
| `data_engineer_role` | Engineers and ML pipelines needing the wide flat view | `v_loan_analyst`, `v_risk_manager`, `v_client_360`, `v_loan_flat` |

## Views

All views live in `BerkaLoanRisk_Access`. All are defined with `REPLACE VIEW` (idempotent). All read from `BerkaLoanRisk_Domain.Loan_Enriched`.

### v_loan_analyst

- **Audience:** `loan_analyst_role`
- **Source:** `BerkaLoanRisk_Domain.Loan_Enriched`
- **Cardinality:** 1 row per loan (682)
- **Sensitivity:** INTERNAL
- **Columns exposed:** `loan_id, granted_date, loan_amount, loan_duration_months, monthly_payment, loan_status_code, loan_status_desc, is_in_default, is_finished, account_id, account_open_date, account_statement_frequency, client_age_at_grant_yrs, client_age_band`
- **Columns deliberately excluded:** `client_id`, `client_birth_date`, `client_district_id`, `account_district_id`, `client_gender`, `owner_disp_id`, `owner_role_code`, `disposition_role_desc`

### v_risk_manager

- **Audience:** `risk_manager_role`
- **Source:** `BerkaLoanRisk_Domain.Loan_Enriched`
- **Cardinality:** 1 row per loan (682)
- **Sensitivity:** CONFIDENTIAL
- **Columns exposed:** `loan_id, granted_date, loan_amount, loan_duration_months, monthly_payment, loan_status_code, loan_status_desc, is_in_default, is_finished, account_id, account_open_date, account_statement_frequency, account_district_id, client_id, client_gender, client_age_at_grant_yrs, client_age_band, client_district_id, principal_at_risk`
- **Derived columns:** `client_age_band` (CASE on `client_age_at_grant_yrs`); `principal_at_risk` (loan_amount when `is_in_default = 1`, else 0)
- **Columns deliberately excluded:** `client_birth_date`, `owner_disp_id`, `owner_role_code`, `disposition_role_desc`, all SCD2 surrogate keys

### v_client_360

- **Audience:** `risk_manager_role`, `data_engineer_role`
- **Source:** `BerkaLoanRisk_Domain.Loan_Enriched` aggregated by `client_id`
- **Cardinality:** 1 row per OWNER `client_id` (682 in v1, equal to loan count because each client has at most one loan)
- **Sensitivity:** CONFIDENTIAL
- **Columns exposed:** `client_id, client_gender, client_age_yrs, client_age_band, client_district_id, account_id, account_open_date, account_statement_frequency, account_district_id, loan_count, total_loan_amount, defaulted_loan_count, finished_loan_count, total_principal_at_risk, client_risk_score`
- **Derived columns:** `client_risk_score = defaulted_loan_count / loan_count` (DECIMAL(10,4))
- **Columns deliberately excluded:** `client_birth_date`, `loan_id`
- **Implementation note:** The view is coded as `GROUP BY client_id` so it remains correct if the dataset later contains multiple loans per client.

### v_loan_flat

- **Audience:** `data_engineer_role`
- **Source:** `BerkaLoanRisk_Domain.Loan_Enriched` (single projection, no joins added)
- **Cardinality:** 1 row per loan (682) - canonical wide loan record
- **Sensitivity:** CONFIDENTIAL
- **Columns exposed:** every column in `Loan_Enriched` except `client_birth_date`, plus derived `client_age_band` and `account_tenure_at_grant_months`
- **Use case:** REST API responses, ML feature engineering. The only view that exposes all surrogate-friendly natural ids together because consumers need joinable keys.

## How to grant a user a role

The Access Layer creates roles only. To grant a specific user access, your DBA runs:

```sql
GRANT loan_analyst_role TO username;
GRANT risk_manager_role TO username;
GRANT data_engineer_role TO username;
```

After login the user activates the role:

```sql
SET ROLE loan_analyst_role;
```

Or set as the default role at user creation/modification time:

```sql
MODIFY USER username AS DEFAULT ROLE = loan_analyst_role;
```

## Deployment Order

Files in `workspace/src/BerkaLoanRisk/05-access/` must be applied in numeric order:

| # | File | Purpose |
|---|---|---|
| 1 | `01-database.sql` | `CREATE DATABASE BerkaLoanRisk_Access` |
| 2 | `02-roles.sql` | `CREATE ROLE` x 3 |
| 3 | `03-cross-db-grants.sql` | `GRANT SELECT ON Domain/Semantic TO Access WITH GRANT OPTION` |
| 4 | `04-views.sql` | 4 `REPLACE VIEW` statements |
| 5 | `05-role-view-grants.sql` | `GRANT SELECT ON view TO role` |
| 6 | `06-semantic-registration.sql` | Append rows to `data_product_map`, `entity_metadata`, `table_relationship`, `Module_Registry`, `Design_Decision`, `Change_Log`, `Business_Glossary`, `Query_Cookbook` |

All view DDL uses `REPLACE VIEW`, so re-running the deployment is safe. The cross-database GRANT in step 3 may return a duplicate-permission error on re-run; that is benign and can be ignored. Step 6 is INSERT-only and is NOT idempotent - re-running it would duplicate rows; if a re-deploy is needed, DELETE the prior `source_module = 'ACCESS'` rows first.

## Future Work

- **Row-level security.** Out of scope for v1. Teradata supports constraint-column-based RLAM and could be added without changing view definitions; consumer queries would simply see fewer rows.
- **Named-user provisioning.** The Access Layer creates roles but not users. A future operational runbook will define user creation, role assignment, and offboarding procedures.
- **Audit logging.** The Observability module already records query lineage at the Domain level. A finer-grained audit on Access view reads (who selected what, when) could be layered in via Teradata Query Logging or via a custom logging proxy view. Out of scope for v1.
- **Per-product Access roles.** The current three roles are product-specific (`loan_analyst_role` is BerkaLoanRisk-scoped). If multiple products adopt the Access Layer pattern, an org-wide role taxonomy will need to be defined.
