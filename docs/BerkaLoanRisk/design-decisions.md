# BerkaLoanRisk - Design Decisions

**Version:** 1.0
**Date:** 2026-05-08

This document is the human-readable cousin of `BerkaLoanRisk_Memory.Design_Decision`.
The authoritative source is the table - this file is rendered for design review.

## Scope

| Decision | Status | Rationale |
|---|---|---|
| `DD-SCOPE-001` Separate databases per module | ACCEPTED | Aligns with master design standard; module-level access control |
| `DD-SCOPE-002` In-scope: Memory, Semantic, Domain, Observability. Deferred: Search, Prediction | ACCEPTED | v1 focuses on the foundation; deferred modules registered in Module_Registry as PLANNED |

## Memory

| Decision | Status | Rationale |
|---|---|---|
| `DD-MEMORY-001` Surrogate-key NUPI on all Memory tables | ACCEPTED | Predictable distribution; small data |
| `DD-MEMORY-002` Four-level privacy scoping (USER/TEAM/ORG/AGENT) | ACCEPTED | Per design standard; mandatory for runtime memory |
| `DD-MEMORY-003` VARCHAR comma-separated for referenced_tables | ACCEPTED | Simple LIKE filtering, no JSON parsing overhead |

## Semantic

| Decision | Status | Rationale |
|---|---|---|
| `DD-SEMANTIC-001` Register entities for ALL modules | ACCEPTED | Agents must be able to discover any queryable object |
| `DD-SEMANTIC-002` BIAN as industry_standard | ACCEPTED | Operational vocabulary for retail banking |
| `DD-SEMANTIC-003` Register cross-module ASSOCIATIVE relationships | ACCEPTED | Enables multi-hop discovery between metadata and Domain |

## Domain

| Decision | Status | Rationale |
|---|---|---|
| `DD-DOMAIN-001` Type 2 SCD on all four entities | ACCEPTED | Standard pattern; simple to demonstrate |
| `DD-DOMAIN-002` PI on natural key for all four tables | ACCEPTED | Co-locates Disposition with Account on account_id; consistent pattern |
| `DD-DOMAIN-003` Disposition_H loads ALL roles; OWNER filter in Loan_Enriched | ACCEPTED | Preserves DISPONENT for future analysis without re-loading |
| `DD-DOMAIN-004` Loan status enrichment via derived columns in Loan_Enriched | ACCEPTED | View-derived; no extra reference table needed at this scale |

## Observability

| Decision | Status | Rationale |
|---|---|---|
| `DD-OBSERVABILITY-001` Separate definitional and operational lineage | ACCEPTED | OpenLineage-aligned; clean blueprint vs telemetry split |
| `DD-OBSERVABILITY-002` Table-level (aggregate) change_event tracking | ACCEPTED | Scales by batches, not row volume |
| `DD-OBSERVABILITY-003` Omit model_performance in v1 | ACCEPTED | No Prediction module yet; will add in 1.1.0 when Prediction is built |

## Querying the authoritative source

```sql
SELECT decision_id, decision_title, rationale, consequences
FROM BerkaLoanRisk_Memory.v_Current_Decisions
ORDER BY decision_id;
```
