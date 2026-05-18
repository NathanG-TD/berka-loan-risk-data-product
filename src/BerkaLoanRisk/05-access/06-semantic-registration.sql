-- =====================================================================
-- BerkaLoanRisk Access Layer - Semantic + Memory registration
-- Module:   Access
-- Purpose:  Register the Access module so agents discover it via:
--             - BerkaLoanRisk_Semantic.data_product_map
--             - BerkaLoanRisk_Semantic.entity_metadata
--             - BerkaLoanRisk_Semantic.table_relationship
--             - BerkaLoanRisk_Memory.Module_Registry
--             - BerkaLoanRisk_Memory.Design_Decision
--             - BerkaLoanRisk_Memory.Change_Log
--             - BerkaLoanRisk_Memory.Business_Glossary
--             - BerkaLoanRisk_Memory.Query_Cookbook
-- Deploy:   Run LAST in the Access deployment sequence.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. data_product_map - one new module row
-- ---------------------------------------------------------------------
INSERT INTO BerkaLoanRisk_Semantic.data_product_map
(module_name, module_description, module_purpose, database_name,
 naming_pattern, primary_views, module_version, deployment_status,
 deployed_dts, is_active)
VALUES
('Access',
 'Consumer-facing read layer - role-shaped views over Domain entities',
 'Single governed surface for analysts, risk managers, engineers, APIs, ML pipelines',
 'BerkaLoanRisk_Access',
 'SEPARATE_DB',
 'v_loan_analyst, v_risk_manager, v_client_360, v_loan_flat',
 '1.0.0',
 'DEPLOYED',
 CURRENT_TIMESTAMP(6),
 1);

-- ---------------------------------------------------------------------
-- 2. entity_metadata - one row per Access view (4 rows)
-- ---------------------------------------------------------------------
INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name,
 table_name, view_name, surrogate_key_column, natural_key_column,
 temporal_pattern, current_flag_column, deleted_flag_column,
 industry_standard, is_active)
VALUES
('v_loan_analyst',
 'Access Layer view - loan portfolio summary for loan analysts. One row per loan, no PII, no client_id.',
 'Access',
 'BerkaLoanRisk_Access',
 'Loan_H',
 'v_loan_analyst',
 NULL,
 'loan_id',
 'NONE',
 NULL,
 NULL,
 NULL,
 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name,
 table_name, view_name, surrogate_key_column, natural_key_column,
 temporal_pattern, current_flag_column, deleted_flag_column,
 industry_standard, is_active)
VALUES
('v_risk_manager',
 'Access Layer view - per-loan default exposure with client demographics and principal at risk for risk managers.',
 'Access',
 'BerkaLoanRisk_Access',
 'Loan_H',
 'v_risk_manager',
 NULL,
 'loan_id',
 'NONE',
 NULL,
 NULL,
 NULL,
 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name,
 table_name, view_name, surrogate_key_column, natural_key_column,
 temporal_pattern, current_flag_column, deleted_flag_column,
 industry_standard, is_active)
VALUES
('v_client_360',
 'Access Layer view - client-centric aggregate with portfolio totals and a derived client_risk_score.',
 'Access',
 'BerkaLoanRisk_Access',
 'Client_H',
 'v_client_360',
 NULL,
 'client_id',
 'NONE',
 NULL,
 NULL,
 NULL,
 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name,
 table_name, view_name, surrogate_key_column, natural_key_column,
 temporal_pattern, current_flag_column, deleted_flag_column,
 industry_standard, is_active)
VALUES
('v_loan_flat',
 'Access Layer view - canonical fully denormalized loan record for REST APIs and ML feature pipelines.',
 'Access',
 'BerkaLoanRisk_Access',
 'Loan_H',
 'v_loan_flat',
 NULL,
 'loan_id',
 'NONE',
 NULL,
 NULL,
 NULL,
 1);

-- ---------------------------------------------------------------------
-- 3. table_relationship - declare each Access view derives from its
--    primary Domain anchor. Allows v_relationship_paths to discover
--    Access -> Domain links.
-- ---------------------------------------------------------------------
INSERT INTO BerkaLoanRisk_Semantic.table_relationship
(relationship_name, relationship_description,
 source_database, source_table, source_column,
 target_database, target_table, target_column,
 relationship_type, cardinality, relationship_meaning,
 is_mandatory, is_active)
VALUES
('access_view_v_loan_analyst_to_loan_h',
 'v_loan_analyst is derived from Loan_H via Loan_Enriched',
 'BerkaLoanRisk_Access', 'v_loan_analyst', 'loan_id',
 'BerkaLoanRisk_Domain', 'Loan_H', 'loan_id',
 'DERIVED_FROM', '1:M', 'Access view re-projects Domain entity',
 1, 1);

INSERT INTO BerkaLoanRisk_Semantic.table_relationship
(relationship_name, relationship_description,
 source_database, source_table, source_column,
 target_database, target_table, target_column,
 relationship_type, cardinality, relationship_meaning,
 is_mandatory, is_active)
VALUES
('access_view_v_risk_manager_to_loan_h',
 'v_risk_manager is derived from Loan_H via Loan_Enriched',
 'BerkaLoanRisk_Access', 'v_risk_manager', 'loan_id',
 'BerkaLoanRisk_Domain', 'Loan_H', 'loan_id',
 'DERIVED_FROM', '1:M', 'Access view re-projects Domain entity',
 1, 1);

INSERT INTO BerkaLoanRisk_Semantic.table_relationship
(relationship_name, relationship_description,
 source_database, source_table, source_column,
 target_database, target_table, target_column,
 relationship_type, cardinality, relationship_meaning,
 is_mandatory, is_active)
VALUES
('access_view_v_client_360_to_client_h',
 'v_client_360 aggregates Client_H with loan portfolio metrics',
 'BerkaLoanRisk_Access', 'v_client_360', 'client_id',
 'BerkaLoanRisk_Domain', 'Client_H', 'client_id',
 'DERIVED_FROM', '1:M', 'Access view aggregates Domain entity',
 1, 1);

INSERT INTO BerkaLoanRisk_Semantic.table_relationship
(relationship_name, relationship_description,
 source_database, source_table, source_column,
 target_database, target_table, target_column,
 relationship_type, cardinality, relationship_meaning,
 is_mandatory, is_active)
VALUES
('access_view_v_loan_flat_to_loan_h',
 'v_loan_flat is the canonical denormalized projection of Loan_H',
 'BerkaLoanRisk_Access', 'v_loan_flat', 'loan_id',
 'BerkaLoanRisk_Domain', 'Loan_H', 'loan_id',
 'DERIVED_FROM', '1:M', 'Access view re-projects Domain entity',
 1, 1);

-- ---------------------------------------------------------------------
-- 4. Memory.Module_Registry - one row for the Access module
-- ---------------------------------------------------------------------
INSERT INTO BerkaLoanRisk_Memory.Module_Registry
(module_name, database_name, deployment_status, module_version,
 module_purpose, module_scope, key_entities, dependencies,
 dependents, data_owner, technical_owner, refresh_frequency,
 version_date, is_current, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('ACCESS',
 'BerkaLoanRisk_Access',
 'DEPLOYED',
 '1.0.0',
 'Consumer-facing read layer with role-based view access',
 'In scope: 4 consumer views and 3 baseline roles. Out of scope for v1: row-level security, named-user provisioning, audit logging beyond Observability events.',
 'v_loan_analyst, v_risk_manager, v_client_360, v_loan_flat',
 'BerkaLoanRisk_Domain, BerkaLoanRisk_Semantic',
 '',
 'Risk and Analytics Domain',
 'Data Platform Team',
 'REAL_TIME (views over Domain - no refresh)',
 CURRENT_DATE,
 1,
 CURRENT_DATE,
 DATE '9999-12-31',
 CURRENT_TIMESTAMP(6),
 CURRENT_TIMESTAMP(6));

-- ---------------------------------------------------------------------
-- 5. Memory.Design_Decision - 3 rows
-- ---------------------------------------------------------------------
INSERT INTO BerkaLoanRisk_Memory.Design_Decision
(decision_id, decision_version, decision_title, decision_description,
 context, alternatives_considered, rationale, consequences,
 decision_status, decision_category, source_module, module_version,
 affects_table, decided_by, decided_date, valid_from, valid_to,
 is_current, created_timestamp, updated_timestamp)
VALUES
('DD-ACCESS-001', 1,
 'Access Layer is the only governed read surface',
 'No role is granted SELECT on BerkaLoanRisk_Domain. All consumer reads flow through views in BerkaLoanRisk_Access. Cross-database GRANTs WITH GRANT OPTION allow Access to re-grant SELECT on its views to roles.',
 'Direct grants on Domain would leak SCD2 surrogate keys, raw birth dates, and bypass the role model. The product needs a stable, evolvable read API.',
 'Direct GRANTs on Domain views; row-level security on Domain; database firewall rules.',
 'A dedicated Access database with view-level GRANTs is the simplest enforcement that scales to additional roles and consumers without touching Domain.',
 'Adds one database and one indirection layer. Schema changes in Domain are absorbed by Access view definitions.',
 'ACCEPTED', 'SECURITY', 'ACCESS', '1.0.0',
 'BerkaLoanRisk_Access.*',
 'Architect', CURRENT_DATE, CURRENT_DATE, DATE '9999-12-31', 1,
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

INSERT INTO BerkaLoanRisk_Memory.Design_Decision
(decision_id, decision_version, decision_title, decision_description,
 context, alternatives_considered, rationale, consequences,
 decision_status, decision_category, source_module, module_version,
 affects_table, decided_by, decided_date, valid_from, valid_to,
 is_current, created_timestamp, updated_timestamp)
VALUES
('DD-ACCESS-002', 1,
 'Three-role baseline sized to v1 audience',
 'Create three roles - loan_analyst_role, risk_manager_role, data_engineer_role - matching the three explicit consumer audiences identified in requirements. Finer-grained role splits and named-user policy are deferred.',
 'A larger role hierarchy would add deployment surface area without a clear v1 use case. The dataset is small (682 loans).',
 'Per-team roles; per-product roles; row-level security keyed on user attributes.',
 'Three roles cover the v1 audiences and map cleanly to the four published views.',
 'New consumer audiences (e.g. external partners) require a new role definition rather than reuse.',
 'ACCEPTED', 'ARCHITECTURE', 'ACCESS', '1.0.0',
 'BerkaLoanRisk_Access.*',
 'Architect', CURRENT_DATE, CURRENT_DATE, DATE '9999-12-31', 1,
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

INSERT INTO BerkaLoanRisk_Memory.Design_Decision
(decision_id, decision_version, decision_title, decision_description,
 context, alternatives_considered, rationale, consequences,
 decision_status, decision_category, source_module, module_version,
 affects_table, decided_by, decided_date, valid_from, valid_to,
 is_current, created_timestamp, updated_timestamp)
VALUES
('DD-ACCESS-003', 1,
 'Birth date never exposed - use derived age and age band',
 'No Access view exposes client_birth_date. Each view exposes client_age_at_grant_yrs and a derived client_age_band CASE expression. The CASE bands are AGE_UNDER_25, AGE_25_34, AGE_35_49, AGE_50_64, AGE_65_PLUS.',
 'Raw birth date is a re-identification vector and is unnecessary for the analytical use cases identified.',
 'Expose birth date with role-based masking; expose age but not band; expose only band.',
 'Age plus band serves both granular (risk modelling) and coarse (segmentation reporting) needs without leaking DOB.',
 'New consumers needing exact DOB must request a privileged view explicitly through governance.',
 'ACCEPTED', 'SECURITY', 'ACCESS', '1.0.0',
 'BerkaLoanRisk_Access.v_loan_analyst, .v_risk_manager, .v_client_360, .v_loan_flat',
 'Architect', CURRENT_DATE, CURRENT_DATE, DATE '9999-12-31', 1,
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- ---------------------------------------------------------------------
-- 6. Memory.Change_Log - 1 row marking initial release
-- ---------------------------------------------------------------------
INSERT INTO BerkaLoanRisk_Memory.Change_Log
(change_id, version_number, change_title, change_description,
 change_type, change_category, source_module, affects_table,
 migration_steps, rollback_steps, related_decision_id,
 deployed_date, deployed_by, deployment_status, created_timestamp)
VALUES
('CL-ACCESS-001',
 '1.0.0',
 'Initial release of Access Layer module',
 'Adds BerkaLoanRisk_Access database, three roles (loan_analyst_role, risk_manager_role, data_engineer_role), four consumer views (v_loan_analyst, v_risk_manager, v_client_360, v_loan_flat), cross-database GRANTs from Domain and Semantic, and per-role SELECT GRANTs on each view.',
 'INITIAL_RELEASE',
 'ADDITIVE',
 'ACCESS',
 'BerkaLoanRisk_Access.v_loan_analyst, .v_risk_manager, .v_client_360, .v_loan_flat',
 'Run files 01-database.sql through 06-semantic-registration.sql in order.',
 'DROP DATABASE BerkaLoanRisk_Access; DROP ROLE loan_analyst_role; DROP ROLE risk_manager_role; DROP ROLE data_engineer_role; DELETE Semantic and Memory rows where source_module=ACCESS.',
 'DD-ACCESS-001',
 CURRENT_DATE,
 'Architect',
 'DEPLOYED',
 CURRENT_TIMESTAMP(6));

-- ---------------------------------------------------------------------
-- 7. Memory.Business_Glossary - 3 rows
-- ---------------------------------------------------------------------
INSERT INTO BerkaLoanRisk_Memory.Business_Glossary
(term, term_category, definition, business_context,
 synonyms, related_terms, related_table, related_column,
 source_module, module_version, is_active,
 valid_from, valid_to, created_timestamp, updated_timestamp)
VALUES
('Access Layer',
 'CONCEPT',
 'A dedicated database whose objects are the only governed read surface for downstream consumers of the data product. All role-based GRANTs target views in this layer; no role is granted SELECT on Domain.',
 'BerkaLoanRisk_Access in this product. Hides SCD2 plumbing, surrogate keys, and raw PII from analysts, risk managers, engineers, REST APIs, and ML pipelines.',
 'Consumption layer, Read layer, Semantic API surface',
 'Loan Flat View, Client Risk Score',
 'BerkaLoanRisk_Access',
 NULL,
 'ACCESS', '1.0.0', 1,
 CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

INSERT INTO BerkaLoanRisk_Memory.Business_Glossary
(term, term_category, definition, business_context,
 synonyms, related_terms, related_table, related_column,
 source_module, module_version, is_active,
 valid_from, valid_to, created_timestamp, updated_timestamp)
VALUES
('Loan Flat View',
 'ENTITY',
 'A fully denormalized projection of a loan that combines loan, account, owning disposition, and owning client attributes into a single wide row, suitable for REST APIs and ML feature pipelines.',
 'BerkaLoanRisk_Access.v_loan_flat. One wide row per loan_id (682 in v1).',
 'Loan record, Wide loan row, Canonical loan view',
 'Access Layer',
 'BerkaLoanRisk_Access.v_loan_flat',
 NULL,
 'ACCESS', '1.0.0', 1,
 CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

INSERT INTO BerkaLoanRisk_Memory.Business_Glossary
(term, term_category, definition, business_context,
 synonyms, related_terms, related_table, related_column,
 source_module, module_version, is_active,
 valid_from, valid_to, created_timestamp, updated_timestamp)
VALUES
('Client Risk Score',
 'METRIC',
 'A client-level aggregate scalar in the range [0,1] equal to the share of the client portfolio currently in default. Computed as defaulted_loan_count divided by loan_count over BerkaLoanRisk_Domain.Loan_Enriched grouped by client_id.',
 'Surfaced in BerkaLoanRisk_Access.v_client_360.client_risk_score. In v1 the dataset has at most one loan per client so the score is binary (0 or 1); the formula is correct for future multi-loan clients.',
 'Default share, Portfolio default rate (per client)',
 'Access Layer, Loan Flat View',
 'BerkaLoanRisk_Access.v_client_360',
 'client_risk_score',
 'ACCESS', '1.0.0', 1,
 CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- ---------------------------------------------------------------------
-- 8. Memory.Query_Cookbook - 1 recipe
-- ---------------------------------------------------------------------
INSERT INTO BerkaLoanRisk_Memory.Query_Cookbook
(recipe_id, recipe_title, recipe_description, use_case,
 target_module, sql_template, parameter_descriptions,
 performance_notes, complexity, source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('QC-ACCESS-001',
 'Find current high-risk loans by age band',
 'Aggregates the per-loan risk view to surface default counts and exposure grouped by client age band.',
 'Risk segmentation by age cohort',
 'ACCESS',
 'SELECT client_age_band, COUNT(*) AS defaults, SUM(principal_at_risk) AS exposure FROM BerkaLoanRisk_Access.v_risk_manager WHERE is_in_default = 1 GROUP BY client_age_band',
 'No parameters - returns all current defaults grouped by banded age',
 'Read-through view; performance equals a single Loan_Enriched scan',
 'SIMPLE',
 'ACCESS', '1.0.0', 1,
 CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));
