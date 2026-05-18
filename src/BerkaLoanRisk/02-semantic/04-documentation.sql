-- =====================================================================
-- BerkaLoanRisk Semantic Module - Documentation Capture
-- Database: BerkaLoanRisk_Memory
-- =====================================================================

-- Note: Module_Registry row for SEMANTIC was created in
-- 01-memory/03-documentation.sql. This file appends Design_Decision,
-- Change_Log, Business_Glossary, and Query_Cookbook entries owned by
-- the Semantic module.

-- ---------------------------------------------------------------------
-- Design_Decision - Semantic-specific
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
('DD-SEMANTIC-001', 1,
 'Register entities for ALL modules (not just Domain) in entity_metadata',
 'entity_metadata holds rows for every table in Memory, Semantic, Domain, and Observability - 22 entities in total.',
 'Agents must be able to discover any queryable object in the data product, not only Domain tables. Documentation tables, lineage tables, and metadata tables themselves are queryable and must be discoverable.',
 'Considered limiting registration to Domain entities only.',
 'Comprehensive registration enables agents to navigate the entire product without hardcoded knowledge of which modules exist.',
 'entity_metadata grows by one row per Memory/Semantic/Observability table; trivial cost. Maintenance: any new table must be registered.',
 'ACCEPTED', 'INTEGRATION',
 'SEMANTIC', '1.0.0', 'entity_metadata',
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
('DD-SEMANTIC-002', 1,
 'Use BIAN service domains as the industry_standard for Domain entities',
 'Loan_H = Consumer Loan, Account_H = Current Account, Disposition_H = Party Authorisation, Client_H = Customer Reference Data Management. Recorded in entity_metadata.industry_standard column.',
 'BIAN provides a recognised vocabulary for retail-banking entities and aligns with how downstream consumers (risk, compliance, lending) talk about the domain.',
 'Considered FIBO. FIBO is more granular but more academic; BIAN is the operational vocabulary banks actually use.',
 'Aligns the data product with industry conversations and reduces the translation cost when integrating with other BIAN-aligned products.',
 'BIAN naming is captured in entity_metadata.industry_standard and Business_Glossary - agents can query by either physical or BIAN name.',
 'ACCEPTED', 'NAMING',
 'SEMANTIC', '1.0.0', 'entity_metadata',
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
('DD-SEMANTIC-003', 1,
 'Register cross-module ASSOCIATIVE relationships in table_relationship',
 'change_event/data_lineage entries that reference Domain tables by name are registered as ASSOCIATIVE relationships, not foreign keys, but still appear in the relationship graph.',
 'Agents need to traverse from operational (Observability) and metadata (Semantic) tables to the Domain tables they describe. Without this registration, multi-hop discovery would not surface them.',
 'Considered limiting table_relationship to physical foreign keys only.',
 'ASSOCIATIVE relationships preserve the discovery story without claiming a physical FK constraint that does not exist (Observability rows reference Domain by name, not by id).',
 'v_relationship_paths returns both physical and associative paths; consumers should filter on relationship_type if they want only physical FKs.',
 'ACCEPTED', 'INTEGRATION',
 'SEMANTIC', '1.0.0', 'table_relationship',
 'BerkaLoanRisk Architect', CURRENT_DATE,
 CURRENT_DATE, DATE '9999-12-31', 1,
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- ---------------------------------------------------------------------
-- Change_Log - Semantic initial release
-- ---------------------------------------------------------------------

INSERT INTO BerkaLoanRisk_Memory.Change_Log
(change_id, version_number, change_title, change_description,
 change_type, change_category, source_module,
 affects_table, migration_steps, rollback_steps,
 related_decision_id, deployed_date, deployed_by, deployment_status,
 created_timestamp)
VALUES
('CL-SEMANTIC-001', '1.0.0',
 'Initial release of Semantic module',
 'Deploys data_product_map, entity_metadata, column_metadata, table_relationship, naming_standard, plus v_entity_catalog, v_entity_schema, and v_relationship_paths.',
 'INITIAL_RELEASE', 'ADDITIVE', 'SEMANTIC',
 'all Semantic tables and views',
 'Run 02-semantic/01-tables.sql, 02-views.sql, 03-seed-data.sql, 04-documentation.sql in order.',
 'DROP DATABASE BerkaLoanRisk_Semantic ALL.',
 'DD-SEMANTIC-001', CURRENT_DATE, 'BerkaLoanRisk Architect', 'DEPLOYED',
 CURRENT_TIMESTAMP(6));

-- ---------------------------------------------------------------------
-- Business_Glossary - Semantic-introduced terms
-- ---------------------------------------------------------------------

INSERT INTO BerkaLoanRisk_Memory.Business_Glossary
(term, term_category, definition, business_context,
 synonyms, related_terms, related_table, related_column,
 source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('Data Product Map', 'ENTITY',
 'The registry that lists every module deployed in this data product and the database where it lives.',
 'Agents use the data_product_map as their first lookup - it tells them which databases exist and what their primary tables are.',
 'module map, data product registry',
 'Entity Metadata',
 'data_product_map', 'module_name',
 'SEMANTIC', '1.0.0',
 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

INSERT INTO BerkaLoanRisk_Memory.Business_Glossary
(term, term_category, definition, business_context,
 synonyms, related_terms, related_table, related_column,
 source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('Multi-Hop Path', 'METRIC',
 'A chain of joins (1 to 5 hops) connecting two tables through intermediate tables, surfaced by v_relationship_paths.',
 'Used by agents to figure out how to join Loan_H to Client_H without hardcoding the through-Account-and-Disposition join.',
 'join path, relationship path',
 'Table Relationship',
 'table_relationship', 'relationship_id',
 'SEMANTIC', '1.0.0',
 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

INSERT INTO BerkaLoanRisk_Memory.Business_Glossary
(term, term_category, definition, business_context,
 synonyms, related_terms, related_table, related_column,
 source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('BIAN Service Domain', 'CLASSIFICATION',
 'A standard banking-industry concept (Banking Industry Architecture Network) used to label what kind of business capability a Domain entity represents.',
 'BerkaLoanRisk maps Loan, Account, Disposition, Client to BIAN Consumer Loan, Current Account, Party Authorisation, and Customer Reference Data Management respectively.',
 'BIAN domain, service domain',
 'BIAN Mapping',
 'entity_metadata', 'industry_standard',
 'SEMANTIC', '1.0.0',
 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- ---------------------------------------------------------------------
-- Query_Cookbook - Semantic-owned recipes (incl. mandatory bootstrap and ERD recipes)
-- ---------------------------------------------------------------------

INSERT INTO BerkaLoanRisk_Memory.Query_Cookbook
(recipe_id, recipe_title, recipe_description, use_case,
 target_module, sql_template, parameter_descriptions,
 performance_notes, complexity,
 source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('QC-SEMANTIC-001',
 'Agent bootstrap - discover modules then entities',
 'Two-step query: first list all deployed modules, then list entities in a module of interest.',
 'Agent initialisation',
 'SEMANTIC',
 'SELECT module_name, database_name, primary_tables, primary_views FROM BerkaLoanRisk_Semantic.data_product_map WHERE is_active = 1 ORDER BY module_name; SELECT entity_name, table_name, view_name, natural_key_column FROM BerkaLoanRisk_Semantic.entity_metadata WHERE module_name = :module_name AND is_active = 1;',
 ':module_name = Domain | Memory | Semantic | Observability',
 'Both queries hit small metadata tables - sub-second.',
 'SIMPLE',
 'SEMANTIC', '1.0.0',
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
('QC-SEMANTIC-002',
 'Generate entity-relationship diagram from table_relationship',
 'Queries table_relationship to produce a complete entity-relationship listing. Output formattable as Mermaid erDiagram.',
 'Data model documentation, onboarding, design review',
 'SEMANTIC',
 'SELECT source_database, source_table, source_column, relationship_type, cardinality, target_database, target_table, target_column, is_mandatory, relationship_description FROM BerkaLoanRisk_Semantic.table_relationship WHERE is_active = 1 ORDER BY source_table, target_table;',
 'No parameters required.',
 'Lightweight query on small metadata table.',
 'SIMPLE',
 'SEMANTIC', '1.0.0',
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
('QC-SEMANTIC-003',
 'Find shortest join path between two tables',
 'Use v_relationship_paths to discover the smallest hop_count path between any two tables.',
 'Agent SQL generation',
 'SEMANTIC',
 'SELECT hop_count, path_tables, path_joins FROM BerkaLoanRisk_Semantic.v_relationship_paths WHERE source_table = :from_table AND target_table = :to_table ORDER BY hop_count QUALIFY ROW_NUMBER() OVER (ORDER BY hop_count) = 1;',
 ':from_table and :to_table = physical table names from entity_metadata.',
 'Recursive view; bounded at 5 hops. With cycle suppression in the view, this is bounded.',
 'MODERATE',
 'SEMANTIC', '1.0.0',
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
('QC-XMODULE-001',
 'Cross-module: list Domain tables that have lineage flows registered',
 'Joins Observability data_lineage to Domain tables registered in Semantic entity_metadata to confirm every Domain entity has at least one upstream flow.',
 'Lineage completeness check',
 'CROSS',
 'SELECT ent.entity_name, ent.table_name, COUNT(dl.lineage_id) AS lineage_count FROM BerkaLoanRisk_Semantic.entity_metadata ent LEFT JOIN BerkaLoanRisk_Observability.data_lineage dl ON dl.target_database = ent.database_name AND dl.target_table = ent.table_name WHERE ent.module_name = ''Domain'' AND ent.is_active = 1 GROUP BY ent.entity_name, ent.table_name ORDER BY lineage_count, ent.entity_name;',
 'No parameters.',
 'Small joins only - sub-second.',
 'MODERATE',
 'SEMANTIC', '1.0.0',
 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));
