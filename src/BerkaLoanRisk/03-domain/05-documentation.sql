-- =====================================================================
-- BerkaLoanRisk Domain Module - Documentation Capture
-- Database: BerkaLoanRisk_Memory
-- =====================================================================

-- ---------------------------------------------------------------------
-- Design_Decision - Domain-specific
-- ---------------------------------------------------------------------

INSERT INTO BerkaLoanRisk_Memory.Design_Decision
(decision_id, decision_version, decision_title, decision_description,
 context, alternatives_considered, rationale, consequences,
 decision_status, decision_category,
 source_module, module_version, affects_table,
 decided_by, decided_date,
 valid_from, valid_to, is_current,
 created_timestamp, updated_timestamp)
VALUES
('DD-DOMAIN-001', 1,
 'Use Type 2 SCD with valid_from/valid_to/is_current/is_deleted on all four entities',
 'All Domain history tables follow the same temporal pattern: DATE-based valid_from and valid_to with sentinel 9999-12-31 for current rows, plus is_current and is_deleted BYTEINT flags.',
 'The Berka data is small and historically static, but the data product is a teaching example for AI-Native architecture. The Type 2 SCD pattern is what AI-Native consumers expect to see and is straightforward to implement and demonstrate.',
 'Considered (a) bi-temporal (valid_from_dts + transaction_from_dts) for full audit, (b) append-only event log, (c) NONE (current state only).',
 'Type 2 SCD provides point-in-time reconstruction without the syntactic overhead of bi-temporal. is_current = 1 filtering performs predictably on small data.',
 'All four entity tables share the same column set so agents learn one pattern and apply it everywhere. Trade-off: no transaction time, so corrections to the past will overwrite history.',
 'ACCEPTED', 'ARCHITECTURE',
 'DOMAIN', '1.0.0', 'Loan_H, Account_H, Disposition_H, Client_H',
 'BerkaLoanRisk Architect', CURRENT_DATE,
 CURRENT_DATE, DATE '9999-12-31', 1,
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

INSERT INTO BerkaLoanRisk_Memory.Design_Decision
(decision_id, decision_version, decision_title, decision_description,
 context, alternatives_considered, rationale, consequences,
 decision_status, decision_category,
 source_module, module_version, affects_table,
 decided_by, decided_date,
 valid_from, valid_to, is_current,
 created_timestamp, updated_timestamp)
VALUES
('DD-DOMAIN-002', 1,
 'Primary index on natural key (NUPI) for all four Domain tables',
 'PRIMARY INDEX (loan_id) on Loan_H, PRIMARY INDEX (account_id) on Account_H, PRIMARY INDEX (account_id) on Disposition_H (co-locating with Account_H), PRIMARY INDEX (client_id) on Client_H.',
 'PI choice drives row distribution and join co-location on Teradata. Loan-Account joins happen on every Loan_Enriched query; co-locating Disposition with Account avoids redistribution.',
 'Considered: (a) UNIQUE PRIMARY INDEX on surrogate {entity}_key but rejected because temporal tables hold multiple versions per natural key; (b) PI on disp_id for Disposition_H but Disposition is always joined via account_id.',
 'Co-locating Disposition_H with Account_H on account_id is the single biggest win for Loan_Enriched performance. Loan_H NUPI on loan_id keeps lookups by natural key cheap. Volumes are tiny (max 5369 rows per table) so any reasonable PI works, but consistency matters for the teaching example.',
 'Multiple SCD versions of the same loan_id will share the same AMP - this is normal for NUPI. UPI on surrogate key is not used.',
 'ACCEPTED', 'PERFORMANCE',
 'DOMAIN', '1.0.0', 'Loan_H, Account_H, Disposition_H, Client_H',
 'BerkaLoanRisk Architect', CURRENT_DATE,
 CURRENT_DATE, DATE '9999-12-31', 1,
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

INSERT INTO BerkaLoanRisk_Memory.Design_Decision
(decision_id, decision_version, decision_title, decision_description,
 context, alternatives_considered, rationale, consequences,
 decision_status, decision_category,
 source_module, module_version, affects_table,
 decided_by, decided_date,
 valid_from, valid_to, is_current,
 created_timestamp, updated_timestamp)
VALUES
('DD-DOMAIN-003', 1,
 'Disposition_H loads ALL rows; OWNER-only filter applies in Loan_Enriched',
 'Disposition_H stores all 5369 source rows including DISPONENT joint authorisations. The Loan_Enriched view filters disp_type = ''O'' to enforce the canonical "loan owner" lookup.',
 'The source has 4500 OWNER + 869 DISPONENT rows. Loan ownership is always via the OWNER role, but DISPONENT (joint authorisation) is meaningful and should not be discarded.',
 'Considered loading only OWNER rows to simplify; rejected because DISPONENT data has analytical value (joint accounts) and re-loading later would be lossy.',
 'Storing both roles makes Loan_Enriched explicit about the OWNER filter and lets future analyses join to DISPONENT records. Source codes O and D are preserved verbatim; descriptive role labels are derived in views.',
 'Anyone querying Disposition_H directly must remember to filter disp_type if they only want OWNER rows. Loan_Enriched does this for them.',
 'ACCEPTED', 'SCHEMA',
 'DOMAIN', '1.0.0', 'Disposition_H, Loan_Enriched',
 'BerkaLoanRisk Architect', CURRENT_DATE,
 CURRENT_DATE, DATE '9999-12-31', 1,
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

INSERT INTO BerkaLoanRisk_Memory.Design_Decision
(decision_id, decision_version, decision_title, decision_description,
 context, alternatives_considered, rationale, consequences,
 decision_status, decision_category,
 source_module, module_version, affects_table,
 decided_by, decided_date,
 valid_from, valid_to, is_current,
 created_timestamp, updated_timestamp)
VALUES
('DD-DOMAIN-004', 1,
 'Loan status enrichment via derived columns in Loan_Enriched',
 'Loan_Enriched derives loan_status_desc (decoded label), is_in_default (B or D = 1), and is_finished (A or B = 1) from the raw single-character status code.',
 'Source data uses single-character status codes A, B, C, D. Consumers want both the decoded label and the boolean default flag without re-deriving them on every query.',
 'Considered (a) materialising the derivations into a status_R reference table; (b) leaving derivation to the consumer.',
 'View-derived columns keep the data product self-contained without introducing a small reference table that adds little value at this scale (4 rows).',
 'Any change to status semantics is a one-line view edit. The raw status column is preserved on Loan_H so the source remains lossless.',
 'ACCEPTED', 'SCHEMA',
 'DOMAIN', '1.0.0', 'Loan_Enriched',
 'BerkaLoanRisk Architect', CURRENT_DATE,
 CURRENT_DATE, DATE '9999-12-31', 1,
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- ---------------------------------------------------------------------
-- Change_Log - Domain initial release
-- ---------------------------------------------------------------------

INSERT INTO BerkaLoanRisk_Memory.Change_Log
(change_id, version_number, change_title, change_description,
 change_type, change_category, source_module,
 affects_table, migration_steps, rollback_steps,
 related_decision_id, deployed_date, deployed_by, deployment_status,
 created_timestamp)
VALUES
('CL-DOMAIN-001', '1.0.0',
 'Initial release of Domain module',
 'Deploys Loan_H, Account_H, Disposition_H, Client_H tables, _Current and Loan_Enriched views, secondary indexes, and initial data load from Berka_Staging.',
 'INITIAL_RELEASE', 'ADDITIVE', 'DOMAIN',
 'Loan_H, Account_H, Disposition_H, Client_H',
 'Run 03-domain/01-tables.sql, 02-views.sql, 03-indexes.sql, 04-reference-data.sql, 05-documentation.sql in order.',
 'DROP DATABASE BerkaLoanRisk_Domain ALL.',
 'DD-DOMAIN-001', CURRENT_DATE, 'BerkaLoanRisk Architect', 'DEPLOYED',
 CURRENT_TIMESTAMP(6));

-- ---------------------------------------------------------------------
-- Business_Glossary - Domain-introduced terms
-- ---------------------------------------------------------------------

INSERT INTO BerkaLoanRisk_Memory.Business_Glossary
(term, term_category, definition, business_context,
 synonyms, related_terms, related_table, related_column,
 source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('Loan Status Code', 'REFERENCE_CODE',
 'Single-character source code describing where a loan is in its lifecycle: A = finished and paid back, B = finished but defaulted, C = still running and on track, D = still running but in arrears.',
 'Used to drive risk classification - codes B and D both imply the loan was or is at risk of default.',
 'loan lifecycle status, repayment status',
 'Loan In Default',
 'Loan_H', 'status',
 'DOMAIN', '1.0.0',
 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

INSERT INTO BerkaLoanRisk_Memory.Business_Glossary
(term, term_category, definition, business_context,
 synonyms, related_terms, related_table, related_column,
 source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('Loan In Default', 'METRIC',
 'Boolean flag set to 1 when the loan status indicates default risk realised: status B (finished defaulted) or status D (current in arrears).',
 'Headline credit-risk metric for the data product. Available on Loan_Enriched as is_in_default.',
 'default flag, default indicator',
 'Loan Status Code',
 'Loan_Enriched', 'is_in_default',
 'DOMAIN', '1.0.0',
 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

INSERT INTO BerkaLoanRisk_Memory.Business_Glossary
(term, term_category, definition, business_context,
 synonyms, related_terms, related_table, related_column,
 source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('Disposition Role', 'REFERENCE_CODE',
 'The capacity in which a client is authorised on an account: O = OWNER (sole legal account holder), D = DISPONENT (joint authorisation).',
 'Loans are always tied to the OWNER. Loan_Enriched filters Disposition_H to disp_type = O for the canonical owner lookup.',
 'authorisation role, party role',
 'Loan Owner',
 'Disposition_H', 'disp_type',
 'DOMAIN', '1.0.0',
 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- ---------------------------------------------------------------------
-- Query_Cookbook - Domain recipes
-- ---------------------------------------------------------------------

INSERT INTO BerkaLoanRisk_Memory.Query_Cookbook
(recipe_id, recipe_title, recipe_description, use_case,
 target_module, sql_template, parameter_descriptions,
 performance_notes, complexity,
 source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('QC-DOMAIN-001',
 'Loan portfolio summary by status',
 'Counts and total amounts grouped by decoded loan status, with default flag.',
 'Risk dashboard headline numbers',
 'DOMAIN',
 'SELECT loan_status_desc, COUNT(*) AS loan_count, SUM(loan_amount) AS total_principal, SUM(is_in_default) AS default_count FROM BerkaLoanRisk_Domain.Loan_Enriched GROUP BY loan_status_desc ORDER BY loan_count DESC;',
 'No parameters.',
 'Small data - sub-second.',
 'SIMPLE',
 'DOMAIN', '1.0.0',
 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

INSERT INTO BerkaLoanRisk_Memory.Query_Cookbook
(recipe_id, recipe_title, recipe_description, use_case,
 target_module, sql_template, parameter_descriptions,
 performance_notes, complexity,
 source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('QC-DOMAIN-002',
 'Default rate by client gender and age band at grant',
 'Joins through Loan_Enriched to compute default rate by client demographic.',
 'Demographic risk analysis',
 'DOMAIN',
 'SELECT client_gender, CASE WHEN client_age_at_grant_yrs < 30 THEN ''<30'' WHEN client_age_at_grant_yrs < 50 THEN ''30-49'' ELSE ''50+'' END AS age_band, COUNT(*) AS loan_count, SUM(is_in_default) AS default_count, CAST(SUM(is_in_default) AS DECIMAL(10,4))/COUNT(*) AS default_rate FROM BerkaLoanRisk_Domain.Loan_Enriched GROUP BY client_gender, age_band ORDER BY client_gender, age_band;',
 'No parameters.',
 'Small data - sub-second.',
 'MODERATE',
 'DOMAIN', '1.0.0',
 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));
