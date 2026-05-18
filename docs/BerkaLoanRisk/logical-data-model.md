# BerkaLoanRisk - Logical Data Model

**Version:** 1.0
**Date:** 2026-05-08
**Module:** Domain (`BerkaLoanRisk_Domain`)

## Overview

The BerkaLoanRisk Domain module captures four temporal (Type 2 SCD) entities representing
the loan, the originating account, the party authorisations on that account, and the
underlying client identity. Together these support the canonical "loan to owning client"
discovery path that AI agents use for risk reasoning.

## Entity-Relationship Diagram

```mermaid
erDiagram
    Client_H ||--o{ Disposition_H : "holds authorisation"
    Account_H ||--|{ Disposition_H : "is authorised by"
    Account_H ||--o{ Loan_H : "originates"

    Loan_H {
        BIGINT loan_key PK "Surrogate SCD2 key"
        INTEGER loan_id "Natural key from source"
        INTEGER account_id FK "FK to Account_H"
        DATE granted_date "Date loan was granted"
        DECIMAL amount "Loan principal"
        SMALLINT duration "Term in months"
        DECIMAL payments "Monthly payment amount"
        CHAR status "Raw status code A B C D"
        DATE valid_from "SCD2 start"
        DATE valid_to "SCD2 end (9999-12-31)"
        BYTEINT is_current "1 if active version"
        TIMESTAMP load_dttm "Load timestamp"
        VARCHAR load_source "Source system identifier"
    }

    Account_H {
        BIGINT account_key PK "Surrogate SCD2 key"
        INTEGER account_id "Natural key from source"
        BYTEINT district_id "Geographic district"
        DATE create_date "Account opening date"
        CHAR frequency "Statement frequency M W T"
        DATE valid_from "SCD2 start"
        DATE valid_to "SCD2 end"
        BYTEINT is_current "1 if active version"
        TIMESTAMP load_dttm "Load timestamp"
        VARCHAR load_source "Source system identifier"
    }

    Disposition_H {
        BIGINT disposition_key PK "Surrogate SCD2 key"
        INTEGER disp_id "Natural key from source"
        INTEGER client_id FK "FK to Client_H"
        INTEGER account_id FK "FK to Account_H"
        CHAR disp_type "Role O = Owner D = Disponent"
        DATE valid_from "SCD2 start"
        DATE valid_to "SCD2 end"
        BYTEINT is_current "1 if active version"
        TIMESTAMP load_dttm "Load timestamp"
        VARCHAR load_source "Source system identifier"
    }

    Client_H {
        BIGINT client_key PK "Surrogate SCD2 key"
        INTEGER client_id "Natural key from source"
        DATE birth_date "Client date of birth"
        CHAR gender "F or M"
        BYTEINT district_id "Geographic district"
        DATE valid_from "SCD2 start"
        DATE valid_to "SCD2 end"
        BYTEINT is_current "1 if active version"
        TIMESTAMP load_dttm "Load timestamp"
        VARCHAR load_source "Source system identifier"
    }
```

## Canonical Loan-to-Client Path

Agents resolve a loan back to its owning client by following the canonical
join chain through Disposition_H, filtering on the OWNER role:

```sql
SELECT l.loan_id, c.client_id, c.gender, c.birth_date
FROM   BerkaLoanRisk_Domain.Loan_Current      l
JOIN   BerkaLoanRisk_Domain.Account_Current   a  ON a.account_id = l.account_id
JOIN   BerkaLoanRisk_Domain.Disposition_Current d ON d.account_id = a.account_id
                                                  AND d.disp_type = 'O'
JOIN   BerkaLoanRisk_Domain.Client_Current    c  ON c.client_id  = d.client_id;
```

The Domain module exposes this resolved path through the `Loan_Enriched` view
so agents do not need to reconstruct the join themselves.

## BIAN Service Domain Mapping

| Domain Entity | BIAN Service Domain | Rationale |
|---|---|---|
| `Loan_H` | Consumer Loan | Loan lifecycle and fulfilment |
| `Account_H` | Current Account | Demand / transaction account that owns the loan |
| `Disposition_H` | Party Authorisation | Who has rights to operate the account, and in what role |
| `Client_H` | Customer Reference Data Management | Customer identity master data |

## Cardinality Notes

- `Account_H` 1 -- 0..1 `Loan_H` (only 682 of 4500 accounts have a loan in v1; the model
  permits 0..n loans per account so future loans can be loaded without schema change).
- `Account_H` 1 -- 1..n `Disposition_H` (every account has exactly one OWNER and may have
  one additional DISPONENT; 869 of 4500 accounts have a joint DISPONENT).
- `Client_H` 1 -- 0..n `Disposition_H` (each client appears in exactly one disposition row
  in the source, but the schema does not enforce that uniqueness).

## Out of Scope

- District master data (`fin_district`) — referenced by `district_id` columns but no
  dimension materialised in v1.
- Card, transaction, and standing-order entities — present in `Berka_Staging` but
  excluded by the v1 scope.
