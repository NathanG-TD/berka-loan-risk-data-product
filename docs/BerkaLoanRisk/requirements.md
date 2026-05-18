# BerkaLoanRisk — Data Product Requirements

## Data Product Definition

**Product name:** BerkaLoanRisk

**Business purpose:**
Provide an AI-native, agent-discoverable view of consumer loan performance and credit risk for the 1993–1998 Czech bank dataset (PKDD'99 / Berka). Enables analysis of loan outcomes, owner-borrower demographics, and account behaviour to support risk modelling, segmentation, and learning experiments.

**Primary consumers:**
- AI agents performing autonomous discovery, SQL generation, and risk reasoning
- Data scientists exploring loan-level credit risk drivers
- Developers using the product as a reference AI-Native data product on Teradata

**Top use cases:**
1. Identify loans by repayment status (current OK, current at risk, finished OK, finished defaulted) and produce summary risk metrics
2. Profile the demographic and geographic mix of loan owners (gender, birth cohort, district)
3. Trace a loan back to its owning client through the canonical join path
4. Provide a multi-hop semantic map agents can use to discover the loan-to-client path autonomously
5. Demonstrate Memory + Semantic + Domain + Observability module integration as a teaching example

## Modules in Scope

- [x] Memory (always required) — design memory + agent state
- [x] Semantic (always required) — entity, column, relationship metadata; data product map
- [x] Domain — Loan, Account, Disposition, Client temporal entities (Type 2 SCD)
- [x] Observability — load events, data quality metrics, lineage records
- [ ] Search — out of scope for v1
- [ ] Prediction — out of scope for v1

## Reference Architecture

- **Logical model alignment:** BIAN (Banking Industry Architecture Network) service domains
- **Physical layout:** Separate database per module (`BerkaLoanRisk_{Module}`)
- **Temporal pattern:** Type 2 SCD (`valid_from`, `valid_to`, `is_current`) on all Domain entities
- **Boolean convention:** `BYTEINT NOT NULL DEFAULT 0/1` with `is_` prefix

## BIAN Service Domain Mapping (proposed)

| Domain Entity | BIAN Service Domain | Rationale |
|---|---|---|
| `Loan_H` | **Consumer Loan** | Loan lifecycle and fulfilment |
| `Account_H` | **Current Account** | Demand/transaction account that owns the loan |
| `Disposition_H` | **Party Authorisation** (a.k.a. Customer Authorisation/Mandate) | Who has rights to operate the account, and in what role |
| `Client_H` | **Customer Reference Data Management / Party Reference Data Directory** | Customer identity master data |

(Reviewer should confirm BIAN naming during Semantic registration; mapping is captured in `Business_Glossary` and `Design_Decision`.)

## Source Tables (Berka_Staging)

| Table | Rows | Description |
|---|---|---|
| `Berka_Staging.fin_loan` | 682 | Loans with repayment status |
| `Berka_Staging.fin_account` | 4,500 | Accounts |
| `Berka_Staging.fin_disp` | 5,369 | Client-account dispositions (role: OWNER vs DISPONENT) |
| `Berka_Staging.fin_client` | 5,369 | Client identity master |

### Source schema (verified against DBC.ColumnsV)

**fin_loan** — `loan_id INT NOT NULL`, `account_id INT NOT NULL`, `granted_date DATE NOT NULL`, `amount DECIMAL NOT NULL`, `duration SMALLINT NOT NULL`, `payments DECIMAL NOT NULL`, `status CHAR(1) NOT NULL`

**fin_account** — `account_id INT NOT NULL`, `district_id BYTEINT NOT NULL`, `create_date DATE NOT NULL`, `frequency CHAR NOT NULL`

**fin_disp** — `disp_id INT NOT NULL`, `client_id INT NOT NULL`, `account_id INT NOT NULL`, `disp_type CHAR NOT NULL` (note: column is `disp_type`, not `type`)

**fin_client** — `client_id INT NOT NULL`, `birth_date DATE NOT NULL`, `gender CHAR NOT NULL`, `district_id BYTEINT NULL`

### Canonical join path (loan to owning client)

```
fin_loan l
  INNER JOIN fin_account  a  ON a.account_id = l.account_id
  INNER JOIN fin_disp     d  ON d.account_id = a.account_id AND d.disp_type = 'OWNER'
  INNER JOIN fin_client   c  ON c.client_id  = d.client_id
```

The Domain module materialises this path via `Loan_Enriched` (current view joining all four entities).

## Technical Context

**Latency requirements:** Batch — historical data product, no streaming
**Data volumes:** Small (~16k total rows across 4 tables) — fits comfortably in Teradata default PI distribution
**Database layout preference:** Separate database per module (Approach 1 — RECOMMENDED)
**Environment:** ClearScape dev (`agentic-wcasfeuewbcbhrxi.env.clearscape.teradata.com`)

## Out of Scope (Known Gaps)

- Search module (no embeddings in v1)
- Prediction module (no feature store / scoring in v1)
- Source tables `fin_card`, `fin_district`, `fin_order`, `fin_trans`, `fin_trans_agg` — present in `Berka_Staging` but excluded from the v1 Domain schema
- DISPONENT-role dispositions are loaded but the OWNER-only enrichment view remains the canonical "loan owner" lookup

## Tooling

- **Query execution:** `python3 scripts/td-query.py` (teradatasql Python driver) — used as a fallback because the `tq` Rust binary requires GLIBC 2.39 but the host (WSL Ubuntu 22.04) provides GLIBC 2.35. Behaviour is functionally equivalent for query execution; deployment script `scripts/deploy.sh` may need a small update if the user wants to use it (see Build Log).
- **SQL sanitization:** `scripts/sanitize-sql.sh` (unchanged)
- **Connection helper:** `scripts/tq-connect.sh` (unchanged — exports `TQ_LOGON` from `config/environments.yaml`)
