-- =====================================================================
-- BerkaLoanRisk Memory Module - Documentation Capture
-- Database: BerkaLoanRisk_Memory
--
-- Records the design memory for the Memory module itself, plus the
-- product-wide Module_Registry and SCOPE-level decisions.
--
-- Subsequent modules (Semantic, Domain, Observability) append their
-- own documentation in their own 03-documentation.sql files.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Module_Registry - one row per module considered
-- ---------------------------------------------------------------------

-- Memory (DEPLOYED)
INSERT INTO BerkaLoanRisk_Memory.Module_Registry
(module_name, database_name, deployment_status, module_version, module_purpose,
 module_scope, key_entities, dependencies, dependents,
 data_owner, technical_owner, refresh_frequency,
 version_date, is_current, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('MEMORY', 'BerkaLoanRisk_Memory', 'DEPLOYED', '1.0.0',
 'Hosts agent runtime memory tables and the design-memory documentation sub-module',
 'In scope: agent_session, agent_interaction, learned_strategy, user_preference, discovered_pattern, plus all six Documentation tables. Out of scope: cross-product shared documentation (each product is self-contained).',
 'agent_session, agent_interaction, learned_strategy, user_preference, discovered_pattern, Module_Registry, Design_Decision, Business_Glossary, Query_Cookbook, Implementation_Note, Change_Log',
 NULL,
 'SEMANTIC, DOMAIN, OBSERVABILITY',
 'Worldwide Data Architecture Team', 'BerkaLoanRisk Architect',
 'BATCH',
 CURRENT_DATE, 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- Semantic (DEPLOYED)
INSERT INTO BerkaLoanRisk_Memory.Module_Registry
(module_name, database_name, deployment_status, module_version, module_purpose,
 module_scope, key_entities, dependencies, dependents,
 data_owner, technical_owner, refresh_frequency,
 version_date, is_current, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('SEMANTIC', 'BerkaLoanRisk_Semantic', 'DEPLOYED', '1.0.0',
 'Metadata layer enabling agent discovery - the map of the data product',
 'In scope: data_product_map, entity_metadata, column_metadata, table_relationship, naming_standard, v_relationship_paths.',
 'data_product_map, entity_metadata, column_metadata, table_relationship, naming_standard',
 'MEMORY',
 'DOMAIN, OBSERVABILITY',
 'Worldwide Data Architecture Team', 'BerkaLoanRisk Architect',
 'BATCH',
 CURRENT_DATE, 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- Domain (DEPLOYED)
INSERT INTO BerkaLoanRisk_Memory.Module_Registry
(module_name, database_name, deployment_status, module_version, module_purpose,
 module_scope, key_entities, dependencies, dependents,
 data_owner, technical_owner, refresh_frequency,
 version_date, is_current, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('DOMAIN', 'BerkaLoanRisk_Domain', 'DEPLOYED', '1.0.0',
 'Source of truth for the four BerkaLoanRisk entities - Loan, Account, Disposition, Client',
 'In scope: Loan_H, Account_H, Disposition_H, Client_H plus _Current and _Enriched views. Out of scope: card, transaction, standing-order entities; district reference dimension.',
 'Loan_H, Account_H, Disposition_H, Client_H',
 'MEMORY, SEMANTIC',
 'OBSERVABILITY',
 'Worldwide Data Architecture Team', 'BerkaLoanRisk Architect',
 'BATCH',
 CURRENT_DATE, 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- Observability (DEPLOYED)
INSERT INTO BerkaLoanRisk_Memory.Module_Registry
(module_name, database_name, deployment_status, module_version, module_purpose,
 module_scope, key_entities, dependencies, dependents,
 data_owner, technical_owner, refresh_frequency,
 version_date, is_current, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('OBSERVABILITY', 'BerkaLoanRisk_Observability', 'DEPLOYED', '1.0.0',
 'Event tracking, quality monitoring, and lineage for BerkaLoanRisk',
 'In scope: change_event, data_quality_metric, data_lineage, lineage_run, agent_outcome. Out of scope: model_performance (no Prediction module in v1).',
 'change_event, data_quality_metric, data_lineage, lineage_run, agent_outcome',
 'MEMORY, SEMANTIC, DOMAIN',
 NULL,
 'Worldwide Data Architecture Team', 'BerkaLoanRisk Architect',
 'BATCH',
 CURRENT_DATE, 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- Search (PLANNED, deferred to v2)
INSERT INTO BerkaLoanRisk_Memory.Module_Registry
(module_name, database_name, deployment_status, module_version, module_purpose,
 module_scope, key_entities, dependencies, dependents,
 data_owner, technical_owner, refresh_frequency,
 version_date, is_current, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('SEARCH', 'BerkaLoanRisk_Search', 'PLANNED', '0.0.0',
 'Vector embeddings and similarity search - deferred to v2',
 'Deferred. The Berka loan dataset has no unstructured text content sufficient to justify a Search module in v1. Will be revisited if and when client commentary, document descriptions, or free-text fields are added to the source.',
 NULL,
 'DOMAIN',
 NULL,
 'Worldwide Data Architecture Team', 'BerkaLoanRisk Architect',
 NULL,
 CURRENT_DATE, 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- Prediction (PLANNED, deferred to v2)
INSERT INTO BerkaLoanRisk_Memory.Module_Registry
(module_name, database_name, deployment_status, module_version, module_purpose,
 module_scope, key_entities, dependencies, dependents,
 data_owner, technical_owner, refresh_frequency,
 version_date, is_current, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('PREDICTION', 'BerkaLoanRisk_Prediction', 'PLANNED', '0.0.0',
 'Feature store and ML predictions - deferred to v2',
 'Deferred. v1 focuses on the foundational temporal entities and metadata layer. Risk-feature engineering and model storage will be added once consumers validate the v1 schema.',
 NULL,
 'DOMAIN, OBSERVABILITY',
 NULL,
 'Worldwide Data Architecture Team', 'BerkaLoanRisk Architect',
 NULL,
 CURRENT_DATE, 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- ---------------------------------------------------------------------
-- 2. Design_Decision - SCOPE-level and MEMORY-specific
-- ---------------------------------------------------------------------

-- DD-SCOPE-001: Database layout choice
INSERT INTO BerkaLoanRisk_Memory.Design_Decision
(decision_id, decision_version, decision_title, decision_description,
 context, alternatives_considered, rationale, consequences,
 decision_status, decision_category,
 source_module, module_version, affects_table,
 decided_by, decided_date,
 valid_from, valid_to, is_current,
 created_timestamp, updated_timestamp)
VALUES
('DD-SCOPE-001', 1,
 'Use separate databases per module',
 'Each module is deployed into its own physical Teradata database named BerkaLoanRisk_{Module}.',
 'Multiple AI-Native data products may co-exist on the same Teradata environment, and module-level GRANTs are needed for cross-database views.',
 'Considered single-database with module prefixes (D_, S_, M_, O_) for simpler management.',
 'Approach 1 (separate databases) aligns with the master design standard recommendation, gives module-level access control, and supports independent module redeployment.',
 'Cross-database views require GRANT SELECT WITH GRANT OPTION which adds a small operational step; mitigated by the 00-databases/02-grants.sql deployment file.',
 'ACCEPTED', 'ARCHITECTURE',
 'MEMORY', '1.0.0', 'all',
 'BerkaLoanRisk Architect', CURRENT_DATE,
 CURRENT_DATE, DATE '9999-12-31', 1,
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- DD-SCOPE-002: Module scope - which are in vs deferred
INSERT INTO BerkaLoanRisk_Memory.Design_Decision
(decision_id, decision_version, decision_title, decision_description,
 context, alternatives_considered, rationale, consequences,
 decision_status, decision_category,
 source_module, module_version, affects_table,
 decided_by, decided_date,
 valid_from, valid_to, is_current,
 created_timestamp, updated_timestamp)
VALUES
('DD-SCOPE-002', 1,
 'In-scope modules for v1 are Memory, Semantic, Domain, Observability',
 'v1 deploys the four foundation modules. Search and Prediction are recorded in Module_Registry as PLANNED but are not built.',
 'Berka data is small (~16k rows across 4 tables), well-structured, and has no free-text fields. The teaching value of v1 is in the Memory + Semantic discovery story plus a clean temporal Domain.',
 'Considered also building Search (entity embeddings) and Prediction (loan risk features) in v1 for completeness.',
 'Deferring Search/Prediction keeps v1 reviewable and lets a future iteration add them once the foundation is validated. Module_Registry rows with deployment_status PLANNED preserve the full design intent for agents and reviewers.',
 'Agents will see all six modules in Module_Registry but only four in data_product_map (deployment_status = DEPLOYED filter). Documentation queries still surface the deferred modules with rationale.',
 'ACCEPTED', 'ARCHITECTURE',
 'MEMORY', '1.0.0', 'Module_Registry',
 'BerkaLoanRisk Architect', CURRENT_DATE,
 CURRENT_DATE, DATE '9999-12-31', 1,
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- DD-MEMORY-001: PI strategy
INSERT INTO BerkaLoanRisk_Memory.Design_Decision
(decision_id, decision_version, decision_title, decision_description,
 context, alternatives_considered, rationale, consequences,
 decision_status, decision_category,
 source_module, module_version, affects_table,
 decided_by, decided_date,
 valid_from, valid_to, is_current,
 created_timestamp, updated_timestamp)
VALUES
('DD-MEMORY-001', 1,
 'Memory tables use surrogate-key NUPI primary index',
 'All Memory runtime and documentation tables use PRIMARY INDEX on the auto-generated identity surrogate key.',
 'Memory rows are accessed primarily by surrogate key from joins (session_id from agent_session to agent_interaction) and by filtered scans (is_current = 1 on Design_Decision). No table is large enough to benefit from a custom PI.',
 'Considered (a) PRIMARY INDEX on natural keys (session_key, decision_id) to co-locate by business identifier; (b) MULTISET tables to reduce duplicate-key check overhead.',
 'IDENTITY surrogate PIs give predictable distribution for low-volume tables and avoid hot-spotting on natural keys that may be unevenly distributed.',
 'Joins between session and interaction perform a redistribution on session_id; acceptable at this scale (thousands of sessions, not millions).',
 'ACCEPTED', 'PERFORMANCE',
 'MEMORY', '1.0.0', 'all Memory tables',
 'BerkaLoanRisk Architect', CURRENT_DATE,
 CURRENT_DATE, DATE '9999-12-31', 1,
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- DD-MEMORY-002: Privacy scoping
INSERT INTO BerkaLoanRisk_Memory.Design_Decision
(decision_id, decision_version, decision_title, decision_description,
 context, alternatives_considered, rationale, consequences,
 decision_status, decision_category,
 source_module, module_version, affects_table,
 decided_by, decided_date,
 valid_from, valid_to, is_current,
 created_timestamp, updated_timestamp)
VALUES
('DD-MEMORY-002', 1,
 'Use four-level privacy scoping on all runtime memory tables',
 'agent_session, agent_interaction, learned_strategy, user_preference, discovered_pattern carry scope_level (USER, TEAM, ORGANIZATION, AGENT) and scope_identifier columns per the Memory standard.',
 'Memory will be queried by agents acting on behalf of different users and possibly different teams. Privacy boundaries must be enforced at query time.',
 'Considered a single ORGANIZATION scope to simplify queries; rejected because user-specific learnings would leak.',
 'Mandatory scope columns force every consumer to declare a privacy filter, preventing accidental cross-user leakage.',
 'Adds two columns to every runtime memory table; queries must include WHERE scope_level filter. Acceptable trade-off for compliance posture.',
 'ACCEPTED', 'SECURITY',
 'MEMORY', '1.0.0', 'agent_session, agent_interaction, learned_strategy, user_preference, discovered_pattern',
 'BerkaLoanRisk Architect', CURRENT_DATE,
 CURRENT_DATE, DATE '9999-12-31', 1,
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- DD-MEMORY-003: VARCHAR comma-separated for referenced_tables
INSERT INTO BerkaLoanRisk_Memory.Design_Decision
(decision_id, decision_version, decision_title, decision_description,
 context, alternatives_considered, rationale, consequences,
 decision_status, decision_category,
 source_module, module_version, affects_table,
 decided_by, decided_date,
 valid_from, valid_to, is_current,
 created_timestamp, updated_timestamp)
VALUES
('DD-MEMORY-003', 1,
 'Store referenced_tables and involved_tables as VARCHAR comma-separated lists',
 'agent_interaction.referenced_tables and discovered_pattern.involved_tables use VARCHAR(1000) with comma-separated database.table values rather than JSON arrays.',
 'Agents need to filter by whether a table appears in the list; SQL LIKE on VARCHAR is simpler and faster than JSON parsing in Teradata for this use case.',
 'Considered JSON arrays for stricter schema; rejected because no nested structure is needed and parsing cost is significant.',
 'LIKE %Domain.Loan_H% queries return correct results without JSON unwrapping. Compatible with Teradata 17/20 without dependency on JSON_TABLE.',
 'String matching is positional - false positives are possible if a table name is a substring of another. Mitigated by always using fully qualified names (database.table) which are sufficiently distinct.',
 'ACCEPTED', 'SCHEMA',
 'MEMORY', '1.0.0', 'agent_interaction, discovered_pattern',
 'BerkaLoanRisk Architect', CURRENT_DATE,
 CURRENT_DATE, DATE '9999-12-31', 1,
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- ---------------------------------------------------------------------
-- 3. Change_Log - initial release
-- ---------------------------------------------------------------------

INSERT INTO BerkaLoanRisk_Memory.Change_Log
(change_id, version_number, change_title, change_description,
 change_type, change_category, source_module,
 affects_table, migration_steps, rollback_steps,
 related_decision_id, deployed_date, deployed_by, deployment_status,
 created_timestamp)
VALUES
('CL-MEMORY-001', '1.0.0',
 'Initial release of Memory module',
 'Deploys runtime memory tables (agent_session, agent_interaction, learned_strategy, user_preference, discovered_pattern) and Documentation Sub-Module tables (Module_Registry, Design_Decision, Business_Glossary, Query_Cookbook, Implementation_Note, Change_Log) plus standard views.',
 'INITIAL_RELEASE', 'ADDITIVE', 'MEMORY',
 'all Memory tables and views',
 'Run 01-tables.sql then 02-views.sql then 03-documentation.sql in order.',
 'DROP DATABASE BerkaLoanRisk_Memory ALL.',
 'DD-MEMORY-001', CURRENT_DATE, 'BerkaLoanRisk Architect', 'DEPLOYED',
 CURRENT_TIMESTAMP(6));

-- ---------------------------------------------------------------------
-- 4. Business_Glossary - terms introduced by Memory module
-- ---------------------------------------------------------------------

INSERT INTO BerkaLoanRisk_Memory.Business_Glossary
(term, term_category, definition, business_context,
 synonyms, related_terms, related_table, related_column,
 source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('Agent Session', 'ENTITY',
 'A continuous interaction context between a single agent instance and a single user, bounded by start and optional end timestamps.',
 'Used to group agent_interaction records so that conversation continuity is preserved across requests.',
 'conversation, dialogue',
 'Agent Interaction',
 'agent_session', 'session_id',
 'MEMORY', '1.0.0',
 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

INSERT INTO BerkaLoanRisk_Memory.Business_Glossary
(term, term_category, definition, business_context,
 synonyms, related_terms, related_table, related_column,
 source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('Learned Strategy', 'ENTITY',
 'A query pattern, optimization, or approach an agent has discovered to be effective and reusable.',
 'Allows agents to apply previously successful approaches without re-deriving them; success_rate tracks effectiveness over time.',
 'pattern, recipe',
 'Discovered Pattern, Query Cookbook',
 'learned_strategy', 'strategy_id',
 'MEMORY', '1.0.0',
 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

INSERT INTO BerkaLoanRisk_Memory.Business_Glossary
(term, term_category, definition, business_context,
 synonyms, related_terms, related_table, related_column,
 source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('Privacy Scope', 'CLASSIFICATION',
 'Visibility boundary for a memory record - one of USER (private to the named user), TEAM (visible to a named team), ORGANIZATION (visible to everyone), or AGENT (private to the agent instance).',
 'Every Memory runtime row carries scope_level + scope_identifier so downstream queries can enforce least-privilege access.',
 'access scope, visibility level',
 'Agent Session, Learned Strategy',
 'agent_session, agent_interaction, learned_strategy, user_preference, discovered_pattern', 'scope_level',
 'MEMORY', '1.0.0',
 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- ---------------------------------------------------------------------
-- 5. Query_Cookbook - Memory module recipes
-- ---------------------------------------------------------------------

INSERT INTO BerkaLoanRisk_Memory.Query_Cookbook
(recipe_id, recipe_title, recipe_description, use_case,
 target_module, sql_template, parameter_descriptions,
 performance_notes, complexity,
 source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('QC-MEMORY-001',
 'Find current design decisions for a module',
 'Returns the latest version of every accepted Design_Decision for a named module.',
 'Documentation review, agent decision lookup',
 'MEMORY',
 'SELECT decision_id, decision_title, rationale, consequences FROM BerkaLoanRisk_Memory.v_Current_Decisions WHERE source_module = :module_name ORDER BY decision_id;',
 ':module_name = MEMORY, SEMANTIC, DOMAIN, OBSERVABILITY, SEARCH, or PREDICTION',
 'Lightweight - small metadata table.',
 'SIMPLE',
 'MEMORY', '1.0.0',
 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));
