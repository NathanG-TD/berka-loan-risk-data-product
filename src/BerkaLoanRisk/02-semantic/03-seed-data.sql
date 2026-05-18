-- =====================================================================
-- BerkaLoanRisk Semantic Module - Seed Data
-- Database: BerkaLoanRisk_Semantic
--
-- Registers all entities (Memory + Semantic + Domain + Observability),
-- their columns, relationships, naming standards, and the data product
-- map. This is the agent discovery foundation.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. data_product_map - module locations
-- ---------------------------------------------------------------------
INSERT INTO BerkaLoanRisk_Semantic.data_product_map
(module_name, module_description, module_purpose, database_name,
 naming_pattern, table_prefix, primary_tables, primary_views,
 module_version, deployment_status, deployed_dts,
 is_active)
VALUES
('Domain', 'Source of truth for the four BerkaLoanRisk entities',
 'Business entity storage', 'BerkaLoanRisk_Domain',
 'SEPARATE_DB', NULL,
 'Loan_H, Account_H, Disposition_H, Client_H',
 'Loan_Current, Account_Current, Disposition_Current, Client_Current, Loan_Enriched',
 '1.0.0', 'DEPLOYED', CURRENT_TIMESTAMP(6), 1);

INSERT INTO BerkaLoanRisk_Semantic.data_product_map
(module_name, module_description, module_purpose, database_name,
 naming_pattern, table_prefix, primary_tables, primary_views,
 module_version, deployment_status, deployed_dts,
 is_active)
VALUES
('Semantic', 'Schema metadata, relationships, naming standards, and module map',
 'Schema knowledge layer', 'BerkaLoanRisk_Semantic',
 'SEPARATE_DB', NULL,
 'data_product_map, entity_metadata, column_metadata, table_relationship, naming_standard',
 'v_entity_catalog, v_entity_schema, v_relationship_paths',
 '1.0.0', 'DEPLOYED', CURRENT_TIMESTAMP(6), 1);

INSERT INTO BerkaLoanRisk_Semantic.data_product_map
(module_name, module_description, module_purpose, database_name,
 naming_pattern, table_prefix, primary_tables, primary_views,
 module_version, deployment_status, deployed_dts,
 is_active)
VALUES
('Memory', 'Agent runtime memory and design memory documentation sub-module',
 'Agent state and design history', 'BerkaLoanRisk_Memory',
 'SEPARATE_DB', NULL,
 'agent_session, agent_interaction, learned_strategy, user_preference, discovered_pattern, Module_Registry, Design_Decision, Business_Glossary, Query_Cookbook, Implementation_Note, Change_Log',
 'v_interactions_summary, v_active_sessions, v_Current_Decisions, v_Module_Registry_Current, v_Glossary_Active, v_Cookbook_Active, v_Issues_Open, v_Change_History',
 '1.0.0', 'DEPLOYED', CURRENT_TIMESTAMP(6), 1);

INSERT INTO BerkaLoanRisk_Semantic.data_product_map
(module_name, module_description, module_purpose, database_name,
 naming_pattern, table_prefix, primary_tables, primary_views,
 module_version, deployment_status, deployed_dts,
 is_active)
VALUES
('Observability', 'Event tracking, quality metrics, and lineage',
 'Operational monitoring', 'BerkaLoanRisk_Observability',
 'SEPARATE_DB', NULL,
 'change_event, data_quality_metric, data_lineage, lineage_run, agent_outcome',
 'v_quality_latest, v_lineage_run_latest',
 '1.0.0', 'DEPLOYED', CURRENT_TIMESTAMP(6), 1);

-- ---------------------------------------------------------------------
-- 2. naming_standard - conventions used in this data product
-- ---------------------------------------------------------------------
INSERT INTO BerkaLoanRisk_Semantic.naming_standard (standard_type, standard_value, meaning, usage_guidance, applies_to, examples, is_active)
VALUES ('SUFFIX', '_H', 'History table - temporal Type 2 SCD with valid_from/valid_to/is_current', 'Apply to all Domain entity tables that track history', 'TABLE', 'Loan_H, Account_H, Disposition_H, Client_H', 1);

INSERT INTO BerkaLoanRisk_Semantic.naming_standard (standard_type, standard_value, meaning, usage_guidance, applies_to, examples, is_active)
VALUES ('SUFFIX', '_R', 'Reference table - controlled vocabulary or lookup', 'Apply to reference data tables; UNIQUE PRIMARY INDEX permitted', 'TABLE', 'LoanStatus_R (future)', 1);

INSERT INTO BerkaLoanRisk_Semantic.naming_standard (standard_type, standard_value, meaning, usage_guidance, applies_to, examples, is_active)
VALUES ('SUFFIX', '_Current', 'Current-state view - filters is_current = 1 AND is_deleted = 0', 'Always create alongside the _H table', 'VIEW', 'Loan_Current, Account_Current', 1);

INSERT INTO BerkaLoanRisk_Semantic.naming_standard (standard_type, standard_value, meaning, usage_guidance, applies_to, examples, is_active)
VALUES ('SUFFIX', '_Enriched', 'Enriched view with cross-entity or cross-module joins', 'Optional; create when a common multi-table join is repeated', 'VIEW', 'Loan_Enriched', 1);

INSERT INTO BerkaLoanRisk_Semantic.naming_standard (standard_type, standard_value, meaning, usage_guidance, applies_to, examples, is_active)
VALUES ('PATTERN', '{entity}_id', 'Natural business key from source system', 'Used for joins to source data and external references', 'COLUMN', 'loan_id, client_id, account_id, disp_id', 1);

INSERT INTO BerkaLoanRisk_Semantic.naming_standard (standard_type, standard_value, meaning, usage_guidance, applies_to, examples, is_active)
VALUES ('PATTERN', '{entity}_key', 'Surrogate key stable across SCD versions', 'Allocated by IDENTITY at load time; do not exposed externally', 'COLUMN', 'loan_key, client_key, account_key, disp_key', 1);

INSERT INTO BerkaLoanRisk_Semantic.naming_standard (standard_type, standard_value, meaning, usage_guidance, applies_to, examples, is_active)
VALUES ('PREFIX', 'is_', 'Boolean flag - BYTEINT NOT NULL DEFAULT 0/1', 'Filter with = 1 or = 0; never use Y/N or TRUE/FALSE', 'COLUMN', 'is_current, is_deleted, is_active, is_in_default', 1);

INSERT INTO BerkaLoanRisk_Semantic.naming_standard (standard_type, standard_value, meaning, usage_guidance, applies_to, examples, is_active)
VALUES ('SUFFIX', '_dts', 'Datetime stamp - TIMESTAMP(6) WITH TIME ZONE', 'Always include time zone; store in UTC', 'COLUMN', 'session_start_dts, change_dts, run_dts', 1);

-- ---------------------------------------------------------------------
-- 3. entity_metadata - register every table across all four modules
-- ---------------------------------------------------------------------

-- Domain entities
INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern,
 current_flag_column, deleted_flag_column, industry_standard, is_active)
VALUES
('Loan', 'Consumer loan with repayment status, granted between 2013 and 2018',
 'Domain', 'BerkaLoanRisk_Domain', 'Loan_H', 'Loan_Current',
 'loan_key', 'loan_id', 'TYPE_2_SCD',
 'is_current', 'is_deleted', 'BIAN-Consumer-Loan', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern,
 current_flag_column, deleted_flag_column, industry_standard, is_active)
VALUES
('Account', 'Demand account that originates loans and holds dispositions',
 'Domain', 'BerkaLoanRisk_Domain', 'Account_H', 'Account_Current',
 'account_key', 'account_id', 'TYPE_2_SCD',
 'is_current', 'is_deleted', 'BIAN-Current-Account', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern,
 current_flag_column, deleted_flag_column, industry_standard, is_active)
VALUES
('Disposition', 'Authorisation linking a client to an account in OWNER or DISPONENT role',
 'Domain', 'BerkaLoanRisk_Domain', 'Disposition_H', 'Disposition_Current',
 'disp_key', 'disp_id', 'TYPE_2_SCD',
 'is_current', 'is_deleted', 'BIAN-Party-Authorisation', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern,
 current_flag_column, deleted_flag_column, industry_standard, is_active)
VALUES
('Client', 'Customer identity master record',
 'Domain', 'BerkaLoanRisk_Domain', 'Client_H', 'Client_Current',
 'client_key', 'client_id', 'TYPE_2_SCD',
 'is_current', 'is_deleted', 'BIAN-Customer-Reference-Data-Management', 1);

-- Memory entities
INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('AgentSession', 'Agent session continuity record', 'Memory', 'BerkaLoanRisk_Memory', 'agent_session', 'v_active_sessions', 'session_id', 'session_key', 'NONE', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('AgentInteraction', 'Logged agent interaction within a session', 'Memory', 'BerkaLoanRisk_Memory', 'agent_interaction', 'v_interactions_summary', 'interaction_id', NULL, 'NONE', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('LearnedStrategy', 'Learned successful agent strategies', 'Memory', 'BerkaLoanRisk_Memory', 'learned_strategy', NULL, 'strategy_id', 'strategy_name', 'NONE', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('UserPreference', 'Learned user preferences', 'Memory', 'BerkaLoanRisk_Memory', 'user_preference', NULL, 'preference_id', 'preference_name', 'NONE', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('DiscoveredPattern', 'Statistical patterns discovered by agents', 'Memory', 'BerkaLoanRisk_Memory', 'discovered_pattern', NULL, 'pattern_id', 'pattern_name', 'NONE', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, current_flag_column, is_active)
VALUES ('ModuleRegistry', 'Registry of modules considered during design', 'Memory', 'BerkaLoanRisk_Memory', 'Module_Registry', 'v_Module_Registry_Current', 'module_registry_key', 'module_name', 'TYPE_2_SCD', 'is_current', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, current_flag_column, is_active)
VALUES ('DesignDecision', 'Architecture decision records with version chain', 'Memory', 'BerkaLoanRisk_Memory', 'Design_Decision', 'v_Current_Decisions', 'decision_key', 'decision_id', 'TYPE_2_SCD', 'is_current', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('BusinessGlossary', 'Domain glossary terms', 'Memory', 'BerkaLoanRisk_Memory', 'Business_Glossary', 'v_Glossary_Active', 'glossary_key', 'term', 'NONE', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('QueryCookbook', 'Reusable query patterns', 'Memory', 'BerkaLoanRisk_Memory', 'Query_Cookbook', 'v_Cookbook_Active', 'recipe_key', 'recipe_id', 'NONE', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('ImplementationNote', 'Operational notes and known issues', 'Memory', 'BerkaLoanRisk_Memory', 'Implementation_Note', 'v_Issues_Open', 'note_key', 'note_id', 'NONE', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('ChangeLog', 'Version history of module changes', 'Memory', 'BerkaLoanRisk_Memory', 'Change_Log', 'v_Change_History', 'change_key', 'change_id', 'NONE', 1);

-- Semantic entities
INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('EntityMetadata', 'Catalog of all entities across all modules', 'Semantic', 'BerkaLoanRisk_Semantic', 'entity_metadata', 'v_entity_catalog', 'entity_metadata_id', 'entity_name', 'NONE', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('ColumnMetadata', 'Column meanings and classifications', 'Semantic', 'BerkaLoanRisk_Semantic', 'column_metadata', 'v_entity_schema', 'column_metadata_id', NULL, 'NONE', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('TableRelationship', 'Foreign key and join metadata for the data product', 'Semantic', 'BerkaLoanRisk_Semantic', 'table_relationship', 'v_relationship_paths', 'relationship_id', 'relationship_name', 'NONE', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('NamingStandard', 'Naming conventions used in this data product', 'Semantic', 'BerkaLoanRisk_Semantic', 'naming_standard', NULL, 'naming_standard_id', NULL, 'NONE', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('DataProductMap', 'Module registry and physical locations', 'Semantic', 'BerkaLoanRisk_Semantic', 'data_product_map', NULL, 'module_id', 'module_name', 'NONE', 1);

-- Observability entities
INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('ChangeEvent', 'Aggregated table-level change events', 'Observability', 'BerkaLoanRisk_Observability', 'change_event', NULL, 'change_event_id', NULL, 'NONE', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('DataQualityMetric', 'Data quality measurements over time', 'Observability', 'BerkaLoanRisk_Observability', 'data_quality_metric', NULL, 'quality_metric_id', NULL, 'NONE', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('DataLineage', 'Definitional data flows source to target', 'Observability', 'BerkaLoanRisk_Observability', 'data_lineage', NULL, 'lineage_id', NULL, 'NONE', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('LineageRun', 'Operational execution log of lineage flows', 'Observability', 'BerkaLoanRisk_Observability', 'lineage_run', NULL, 'lineage_run_id', NULL, 'NONE', 1);

INSERT INTO BerkaLoanRisk_Semantic.entity_metadata
(entity_name, entity_description, module_name, database_name, table_name, view_name,
 surrogate_key_column, natural_key_column, temporal_pattern, is_active)
VALUES ('AgentOutcome', 'Agent action outcomes for closed-loop learning', 'Observability', 'BerkaLoanRisk_Observability', 'agent_outcome', NULL, 'outcome_id', NULL, 'NONE', 1);

-- ---------------------------------------------------------------------
-- 4. column_metadata - key columns per Domain entity (selected)
-- ---------------------------------------------------------------------

-- Loan_H key columns
INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Loan_H', 'loan_key', 'Surrogate key for SCD2 row - stable across versions', 0, 0, 'INTERNAL', 1, 'BIGINT', 1);

INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Loan_H', 'loan_id', 'Natural loan identifier from source', 0, 0, 'INTERNAL', 1, 'INTEGER', 1);

INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Loan_H', 'account_id', 'FK to Account_H natural key', 0, 0, 'INTERNAL', 1, 'INTEGER', 1);

INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Loan_H', 'amount', 'Loan principal amount in source currency', 0, 0, 'INTERNAL', 1, 'DECIMAL', 1);

INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, allowed_values_json, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Loan_H', 'status', 'Raw loan status code A B C D from source', 0, 0, 'INTERNAL', 1, 'CHAR(1)',
  NEW JSON('{"A":"finished OK","B":"finished defaulted","C":"current OK","D":"current at risk"}'), 1);

-- Account_H key columns
INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Account_H', 'account_key', 'Surrogate key for SCD2 row', 0, 0, 'INTERNAL', 1, 'BIGINT', 1);

INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Account_H', 'account_id', 'Natural account identifier from source', 0, 0, 'INTERNAL', 1, 'INTEGER', 1);

INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, allowed_values_json, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Account_H', 'frequency', 'Statement issuance frequency M=monthly W=weekly T=transaction-based', 0, 0, 'INTERNAL', 1, 'CHAR(1)',
  NEW JSON('{"M":"monthly","W":"weekly","T":"after transaction"}'), 1);

-- Disposition_H key columns
INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Disposition_H', 'disp_key', 'Surrogate key for SCD2 row', 0, 0, 'INTERNAL', 1, 'BIGINT', 1);

INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Disposition_H', 'disp_id', 'Natural disposition identifier from source', 0, 0, 'INTERNAL', 1, 'INTEGER', 1);

INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Disposition_H', 'client_id', 'FK to Client_H natural key', 0, 0, 'INTERNAL', 1, 'INTEGER', 1);

INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Disposition_H', 'account_id', 'FK to Account_H natural key', 0, 0, 'INTERNAL', 1, 'INTEGER', 1);

INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, allowed_values_json, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Disposition_H', 'disp_type', 'Authorisation role O=OWNER D=DISPONENT', 0, 0, 'INTERNAL', 1, 'CHAR(1)',
  NEW JSON('{"O":"OWNER","D":"DISPONENT"}'), 1);

-- Client_H key columns
INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Client_H', 'client_key', 'Surrogate key for SCD2 row', 0, 0, 'INTERNAL', 1, 'BIGINT', 1);

INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Client_H', 'client_id', 'Natural client identifier from source', 0, 1, 'CONFIDENTIAL', 1, 'INTEGER', 1);

INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Client_H', 'birth_date', 'Date of birth - PII', 1, 1, 'CONFIDENTIAL', 1, 'DATE', 1);

INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, allowed_values_json, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Client_H', 'gender', 'Client gender F or M', 1, 0, 'CONFIDENTIAL', 1, 'CHAR(1)',
  NEW JSON('{"F":"female","M":"male"}'), 1);

-- Loan_Enriched derived columns (reference - not in base table)
INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Loan_Enriched', 'loan_status_desc', 'Decoded loan status description', 0, 0, 'INTERNAL', 1, 'VARCHAR', 1);

INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Loan_Enriched', 'is_in_default', '1 if loan status is B or D, 0 otherwise', 0, 0, 'INTERNAL', 1, 'BYTEINT', 1);

INSERT INTO BerkaLoanRisk_Semantic.column_metadata (database_name, table_name, column_name, business_description, is_pii, is_sensitive, data_classification, is_required, data_type, is_active)
VALUES ('BerkaLoanRisk_Domain', 'Loan_Enriched', 'is_finished', '1 if loan status is A or B, 0 if C or D', 0, 0, 'INTERNAL', 1, 'BYTEINT', 1);

-- ---------------------------------------------------------------------
-- 5. table_relationship - all expected agent traversal paths
-- ---------------------------------------------------------------------

-- Domain intra-module relationships
INSERT INTO BerkaLoanRisk_Semantic.table_relationship
(relationship_name, relationship_description,
 source_database, source_table, source_column,
 target_database, target_table, target_column,
 relationship_type, cardinality, relationship_meaning, is_mandatory, is_active)
VALUES
('Loan_To_Account', 'Loan is held against an originating account',
 'BerkaLoanRisk_Domain', 'Loan_H', 'account_id',
 'BerkaLoanRisk_Domain', 'Account_H', 'account_id',
 'FOREIGN_KEY', 'M:1', 'Each loan belongs to one account; an account may have many loans (in v1, max one)', 1, 1);

INSERT INTO BerkaLoanRisk_Semantic.table_relationship
(relationship_name, relationship_description,
 source_database, source_table, source_column,
 target_database, target_table, target_column,
 relationship_type, cardinality, relationship_meaning, is_mandatory, is_active)
VALUES
('Disposition_To_Account', 'Disposition authorises a client on an account',
 'BerkaLoanRisk_Domain', 'Disposition_H', 'account_id',
 'BerkaLoanRisk_Domain', 'Account_H', 'account_id',
 'FOREIGN_KEY', 'M:1', 'Each disposition belongs to one account; account has 1 OWNER + 0..1 DISPONENT', 1, 1);

INSERT INTO BerkaLoanRisk_Semantic.table_relationship
(relationship_name, relationship_description,
 source_database, source_table, source_column,
 target_database, target_table, target_column,
 relationship_type, cardinality, relationship_meaning, is_mandatory, is_active)
VALUES
('Disposition_To_Client', 'Disposition authorises one client',
 'BerkaLoanRisk_Domain', 'Disposition_H', 'client_id',
 'BerkaLoanRisk_Domain', 'Client_H', 'client_id',
 'FOREIGN_KEY', 'M:1', 'Each disposition references one client', 1, 1);

-- Memory documentation cross-references
INSERT INTO BerkaLoanRisk_Semantic.table_relationship
(relationship_name, relationship_description,
 source_database, source_table, source_column,
 target_database, target_table, target_column,
 relationship_type, cardinality, relationship_meaning, is_mandatory, is_active)
VALUES
('AgentInteraction_To_AgentSession', 'Interaction belongs to a session',
 'BerkaLoanRisk_Memory', 'agent_interaction', 'session_id',
 'BerkaLoanRisk_Memory', 'agent_session', 'session_id',
 'FOREIGN_KEY', 'M:1', 'Each interaction is part of exactly one session', 1, 1);

INSERT INTO BerkaLoanRisk_Semantic.table_relationship
(relationship_name, relationship_description,
 source_database, source_table, source_column,
 target_database, target_table, target_column,
 relationship_type, cardinality, relationship_meaning, is_mandatory, is_active)
VALUES
('ChangeLog_To_DesignDecision', 'Change log entry references the design decision that triggered it',
 'BerkaLoanRisk_Memory', 'Change_Log', 'related_decision_id',
 'BerkaLoanRisk_Memory', 'Design_Decision', 'decision_id',
 'FOREIGN_KEY', 'M:1', 'Each change log entry may link to a Design_Decision', 0, 1);

-- Observability cross-references
INSERT INTO BerkaLoanRisk_Semantic.table_relationship
(relationship_name, relationship_description,
 source_database, source_table, source_column,
 target_database, target_table, target_column,
 relationship_type, cardinality, relationship_meaning, is_mandatory, is_active)
VALUES
('LineageRun_To_DataLineage', 'Each run executes a declared lineage flow',
 'BerkaLoanRisk_Observability', 'lineage_run', 'lineage_id',
 'BerkaLoanRisk_Observability', 'data_lineage', 'lineage_id',
 'FOREIGN_KEY', 'M:1', 'Each lineage_run references one data_lineage definition', 1, 1);

-- Cross-module: Observability -> Domain (change_event references Domain tables by name)
INSERT INTO BerkaLoanRisk_Semantic.table_relationship
(relationship_name, relationship_description,
 source_database, source_table, source_column,
 target_database, target_table, target_column,
 relationship_type, cardinality, relationship_meaning, is_mandatory, is_active)
VALUES
('ChangeEvent_Tracks_Loan', 'change_event records aggregated changes to Loan_H',
 'BerkaLoanRisk_Observability', 'change_event', 'table_name',
 'BerkaLoanRisk_Domain', 'Loan_H', 'loan_id',
 'ASSOCIATIVE', 'M:1', 'change_event.table_name=Loan_H links audit events to the Domain entity (table-level only)', 0, 1);

INSERT INTO BerkaLoanRisk_Semantic.table_relationship
(relationship_name, relationship_description,
 source_database, source_table, source_column,
 target_database, target_table, target_column,
 relationship_type, cardinality, relationship_meaning, is_mandatory, is_active)
VALUES
('DataLineage_Targets_Loan', 'data_lineage records flows that land in Loan_H',
 'BerkaLoanRisk_Observability', 'data_lineage', 'target_table',
 'BerkaLoanRisk_Domain', 'Loan_H', 'loan_id',
 'ASSOCIATIVE', 'M:1', 'data_lineage.target_table=Loan_H connects flow definitions to the Domain entity', 0, 1);

-- Cross-module: Semantic -> Domain (entity_metadata describes Domain tables)
INSERT INTO BerkaLoanRisk_Semantic.table_relationship
(relationship_name, relationship_description,
 source_database, source_table, source_column,
 target_database, target_table, target_column,
 relationship_type, cardinality, relationship_meaning, is_mandatory, is_active)
VALUES
('EntityMetadata_Describes_Loan', 'entity_metadata row describes the Loan_H table',
 'BerkaLoanRisk_Semantic', 'entity_metadata', 'table_name',
 'BerkaLoanRisk_Domain', 'Loan_H', 'loan_id',
 'ASSOCIATIVE', '1:1', 'Semantic catalog describes Domain tables; one entity_metadata row per table', 0, 1);

-- Cross-module: Semantic column_metadata -> Domain tables
INSERT INTO BerkaLoanRisk_Semantic.table_relationship
(relationship_name, relationship_description,
 source_database, source_table, source_column,
 target_database, target_table, target_column,
 relationship_type, cardinality, relationship_meaning, is_mandatory, is_active)
VALUES
('ColumnMetadata_Describes_Loan_Columns', 'column_metadata describes Loan_H columns',
 'BerkaLoanRisk_Semantic', 'column_metadata', 'table_name',
 'BerkaLoanRisk_Domain', 'Loan_H', 'loan_id',
 'ASSOCIATIVE', 'M:1', 'Multiple column_metadata rows describe one Domain table', 0, 1);
