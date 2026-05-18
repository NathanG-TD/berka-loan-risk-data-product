-- =====================================================================
-- BerkaLoanRisk Memory Module - Table DDL
-- Database: BerkaLoanRisk_Memory
-- Standard: Memory Module Design Standard v1.7
--
-- Contents:
--   Section 1: Runtime memory tables (5)
--     agent_session, agent_interaction, learned_strategy,
--     user_preference, discovered_pattern
--   Section 2: Documentation Sub-Module tables (6)
--     Module_Registry, Design_Decision, Business_Glossary,
--     Query_Cookbook, Implementation_Note, Change_Log
-- =====================================================================

-- =====================================================================
-- SECTION 1: RUNTIME MEMORY TABLES
-- =====================================================================

-- ---------------------------------------------------------------------
-- agent_session
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Memory.agent_session (
    session_id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY,
    session_key VARCHAR(100) NOT NULL,
    agent_key VARCHAR(100) NOT NULL,
    user_key VARCHAR(100),
    session_start_dts TIMESTAMP(6) WITH TIME ZONE NOT NULL,
    session_end_dts TIMESTAMP(6) WITH TIME ZONE,
    session_status VARCHAR(20),
    session_goal VARCHAR(500),
    session_context_json JSON,
    scope_level VARCHAR(20) NOT NULL,
    scope_identifier VARCHAR(100),
    created_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6)
)
PRIMARY INDEX (session_id);

COMMENT ON TABLE BerkaLoanRisk_Memory.agent_session IS
'Agent session state - tracks active and historical agent sessions for continuity across interactions';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_session.session_id IS 'Surrogate key for session record';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_session.session_key IS 'Business session identifier - unique ID for tracking session across systems';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_session.agent_key IS 'Agent identifier - which agent instance is handling this session';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_session.user_key IS 'User identifier - which user is interacting with agent';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_session.session_start_dts IS 'Session start timestamp - when agent session began';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_session.session_end_dts IS 'Session end timestamp - NULL for active sessions';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_session.session_status IS 'Session status - ACTIVE, COMPLETED, ABANDONED';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_session.session_goal IS 'Session goal or objective - what user is trying to accomplish';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_session.session_context_json IS 'Flexible session context - JSON document with session-specific metadata';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_session.scope_level IS 'Privacy scope - USER, TEAM, ORGANIZATION, AGENT';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_session.scope_identifier IS 'Scope identifier matching scope_level';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_session.created_at IS 'Timestamp when session record was created';

-- ---------------------------------------------------------------------
-- agent_interaction
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Memory.agent_interaction (
    interaction_id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY,
    session_id INTEGER NOT NULL,
    interaction_seq INTEGER NOT NULL,
    interaction_type VARCHAR(50),
    interaction_dts TIMESTAMP(6) WITH TIME ZONE NOT NULL,
    user_input VARCHAR(4000),
    agent_response VARCHAR(4000),
    action_taken VARCHAR(500),
    referenced_tables VARCHAR(1000),
    sql_executed VARCHAR(4000),
    query_result_count INTEGER,
    execution_time_ms INTEGER,
    outcome_status VARCHAR(20),
    user_feedback VARCHAR(20),
    scope_level VARCHAR(20) NOT NULL,
    scope_identifier VARCHAR(100),
    created_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6)
)
PRIMARY INDEX (interaction_id);

COMMENT ON TABLE BerkaLoanRisk_Memory.agent_interaction IS
'Agent interaction log - records what agent did, which tables were involved, and outcomes';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_interaction.interaction_id IS 'Surrogate key for interaction record';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_interaction.session_id IS 'Foreign key to agent_session';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_interaction.interaction_seq IS 'Sequence number within session';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_interaction.interaction_type IS 'Type - QUERY, ACTION, DECISION, EXPLANATION';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_interaction.interaction_dts IS 'Timestamp of interaction';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_interaction.user_input IS 'User question or request';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_interaction.agent_response IS 'Agent response summary';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_interaction.action_taken IS 'Specific action executed by the agent';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_interaction.referenced_tables IS 'Tables involved - comma-separated database.table list, TABLE LEVEL not instance keys';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_interaction.sql_executed IS 'SQL query executed by agent if applicable';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_interaction.query_result_count IS 'Number of records returned - aggregate count, NOT individual record keys';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_interaction.execution_time_ms IS 'Query execution time in milliseconds';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_interaction.outcome_status IS 'SUCCESS, PARTIAL, FAILED';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_interaction.user_feedback IS 'POSITIVE, NEUTRAL, NEGATIVE, NULL';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_interaction.scope_level IS 'Privacy scope - USER, TEAM, ORGANIZATION, AGENT';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_interaction.scope_identifier IS 'Scope identifier matching scope_level';
COMMENT ON COLUMN BerkaLoanRisk_Memory.agent_interaction.created_at IS 'Timestamp when interaction record was created';

-- ---------------------------------------------------------------------
-- learned_strategy
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Memory.learned_strategy (
    strategy_id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY,
    strategy_name VARCHAR(128) NOT NULL,
    strategy_description VARCHAR(1000),
    strategy_category VARCHAR(50),
    applies_to_scenario VARCHAR(500),
    strategy_pattern VARCHAR(4000),
    strategy_metadata_json JSON,
    discovered_dts TIMESTAMP(6) WITH TIME ZONE NOT NULL,
    discovered_by_agent VARCHAR(100),
    times_used INTEGER DEFAULT 0,
    success_rate DECIMAL(5,4),
    scope_level VARCHAR(20) NOT NULL,
    scope_identifier VARCHAR(100),
    is_active BYTEINT NOT NULL DEFAULT 1,
    is_validated BYTEINT NOT NULL DEFAULT 0,
    validation_dts TIMESTAMP(6) WITH TIME ZONE,
    created_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6)
)
PRIMARY INDEX (strategy_id);

COMMENT ON TABLE BerkaLoanRisk_Memory.learned_strategy IS
'Strategies learned by agents - successful patterns and approaches discovered through experience';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.strategy_id IS 'Surrogate key for learned strategy record';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.strategy_name IS 'Strategy name - descriptive identifier';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.strategy_description IS 'Strategy description - what it does and when to apply';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.strategy_category IS 'QUERY_OPTIMIZATION, FEATURE_SELECTION, ERROR_HANDLING';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.applies_to_scenario IS 'Scenario where strategy applies';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.strategy_pattern IS 'SQL pattern, logic description, or approach details';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.strategy_metadata_json IS 'Additional strategy metadata - JSON document';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.discovered_dts IS 'When strategy was discovered';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.discovered_by_agent IS 'Agent that discovered this strategy';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.times_used IS 'Usage count - how many times applied';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.success_rate IS 'Success rate 0.0 to 1.0';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.scope_level IS 'USER, TEAM, ORGANIZATION, AGENT';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.scope_identifier IS 'Scope identifier matching scope_level';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.is_active IS '1 = strategy active, 0 = deprecated';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.is_validated IS '1 = validated, 0 = unvalidated';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.validation_dts IS 'When strategy was validated';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.created_at IS 'Timestamp when record was created';
COMMENT ON COLUMN BerkaLoanRisk_Memory.learned_strategy.updated_at IS 'Timestamp when record was last updated';

-- ---------------------------------------------------------------------
-- user_preference
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Memory.user_preference (
    preference_id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY,
    user_key VARCHAR(100) NOT NULL,
    user_group VARCHAR(100),
    preference_category VARCHAR(50),
    preference_name VARCHAR(128) NOT NULL,
    preference_value VARCHAR(1000),
    preference_value_json JSON,
    applies_to_entity VARCHAR(100),
    applies_to_scenario VARCHAR(500),
    learned_from_interactions INTEGER,
    confidence DECIMAL(5,4),
    last_used_dts TIMESTAMP(6) WITH TIME ZONE,
    scope_level VARCHAR(20) DEFAULT 'USER',
    is_active BYTEINT NOT NULL DEFAULT 1,
    created_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6)
)
PRIMARY INDEX (preference_id);

COMMENT ON TABLE BerkaLoanRisk_Memory.user_preference IS
'User and stakeholder preferences learned from interactions - enables personalized agent behavior';
COMMENT ON COLUMN BerkaLoanRisk_Memory.user_preference.preference_id IS 'Surrogate key for preference record';
COMMENT ON COLUMN BerkaLoanRisk_Memory.user_preference.user_key IS 'User identifier - which user this preference belongs to';
COMMENT ON COLUMN BerkaLoanRisk_Memory.user_preference.user_group IS 'User group or team - for group-level preferences';
COMMENT ON COLUMN BerkaLoanRisk_Memory.user_preference.preference_category IS 'REPORT_FORMAT, DATA_FILTER, AGGREGATION_LEVEL, etc.';
COMMENT ON COLUMN BerkaLoanRisk_Memory.user_preference.preference_name IS 'Preference name within category';
COMMENT ON COLUMN BerkaLoanRisk_Memory.user_preference.preference_value IS 'Simple text value for basic preferences';
COMMENT ON COLUMN BerkaLoanRisk_Memory.user_preference.preference_value_json IS 'Complex preference value as JSON';
COMMENT ON COLUMN BerkaLoanRisk_Memory.user_preference.applies_to_entity IS 'Entity this preference applies to - table or entity type';
COMMENT ON COLUMN BerkaLoanRisk_Memory.user_preference.applies_to_scenario IS 'Scenario where preference applies';
COMMENT ON COLUMN BerkaLoanRisk_Memory.user_preference.learned_from_interactions IS 'Interactions that contributed to learning this';
COMMENT ON COLUMN BerkaLoanRisk_Memory.user_preference.confidence IS 'Confidence 0.0 to 1.0';
COMMENT ON COLUMN BerkaLoanRisk_Memory.user_preference.last_used_dts IS 'Last time preference was applied';
COMMENT ON COLUMN BerkaLoanRisk_Memory.user_preference.scope_level IS 'USER (default), TEAM, ORGANIZATION';
COMMENT ON COLUMN BerkaLoanRisk_Memory.user_preference.is_active IS '1 = active, 0 = deprecated';
COMMENT ON COLUMN BerkaLoanRisk_Memory.user_preference.created_at IS 'Timestamp when preference was first learned';
COMMENT ON COLUMN BerkaLoanRisk_Memory.user_preference.updated_at IS 'Timestamp when preference was last updated';

-- ---------------------------------------------------------------------
-- discovered_pattern
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Memory.discovered_pattern (
    pattern_id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY,
    pattern_name VARCHAR(128) NOT NULL,
    pattern_description VARCHAR(1000),
    pattern_type VARCHAR(50),
    pattern_definition_json JSON,
    sample_size INTEGER,
    occurrences INTEGER,
    confidence_score DECIMAL(5,4),
    statistical_significance DECIMAL(5,4),
    discovered_dts TIMESTAMP(6) WITH TIME ZONE NOT NULL,
    discovered_by_agent VARCHAR(100),
    is_validated BYTEINT NOT NULL DEFAULT 0,
    involved_tables VARCHAR(1000),
    scope_level VARCHAR(20) NOT NULL,
    scope_identifier VARCHAR(100),
    is_active BYTEINT NOT NULL DEFAULT 1,
    created_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6)
)
PRIMARY INDEX (pattern_id);

COMMENT ON TABLE BerkaLoanRisk_Memory.discovered_pattern IS
'Patterns discovered by agents through analysis - stores pattern metadata and statistical support, not record details';
COMMENT ON COLUMN BerkaLoanRisk_Memory.discovered_pattern.pattern_id IS 'Surrogate key for pattern record';
COMMENT ON COLUMN BerkaLoanRisk_Memory.discovered_pattern.pattern_name IS 'Pattern name - descriptive identifier';
COMMENT ON COLUMN BerkaLoanRisk_Memory.discovered_pattern.pattern_description IS 'Pattern description and business implications';
COMMENT ON COLUMN BerkaLoanRisk_Memory.discovered_pattern.pattern_type IS 'CORRELATION, TEMPORAL, TABLE_RELATIONSHIP, ANOMALY';
COMMENT ON COLUMN BerkaLoanRisk_Memory.discovered_pattern.pattern_definition_json IS 'JSON document with pattern details and formulas';
COMMENT ON COLUMN BerkaLoanRisk_Memory.discovered_pattern.sample_size IS 'Records analyzed to discover pattern';
COMMENT ON COLUMN BerkaLoanRisk_Memory.discovered_pattern.occurrences IS 'How many times pattern was observed';
COMMENT ON COLUMN BerkaLoanRisk_Memory.discovered_pattern.confidence_score IS 'Confidence 0.0 to 1.0';
COMMENT ON COLUMN BerkaLoanRisk_Memory.discovered_pattern.statistical_significance IS 'p-value or significance score';
COMMENT ON COLUMN BerkaLoanRisk_Memory.discovered_pattern.discovered_dts IS 'When pattern was discovered';
COMMENT ON COLUMN BerkaLoanRisk_Memory.discovered_pattern.discovered_by_agent IS 'Agent that discovered the pattern';
COMMENT ON COLUMN BerkaLoanRisk_Memory.discovered_pattern.is_validated IS '1 = validated, 0 = unvalidated';
COMMENT ON COLUMN BerkaLoanRisk_Memory.discovered_pattern.involved_tables IS 'Comma-separated database.table list, TABLE LEVEL';
COMMENT ON COLUMN BerkaLoanRisk_Memory.discovered_pattern.scope_level IS 'USER, TEAM, ORGANIZATION, AGENT';
COMMENT ON COLUMN BerkaLoanRisk_Memory.discovered_pattern.scope_identifier IS 'Scope identifier matching scope_level';
COMMENT ON COLUMN BerkaLoanRisk_Memory.discovered_pattern.is_active IS '1 = active, 0 = deprecated';
COMMENT ON COLUMN BerkaLoanRisk_Memory.discovered_pattern.created_at IS 'Timestamp when record was created';

-- =====================================================================
-- SECTION 2: DOCUMENTATION SUB-MODULE TABLES
-- =====================================================================

-- ---------------------------------------------------------------------
-- Module_Registry
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Memory.Module_Registry (
    module_registry_key  BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    module_name          VARCHAR(50) NOT NULL,
    database_name        VARCHAR(128) NOT NULL,
    deployment_status    VARCHAR(20) NOT NULL DEFAULT 'DEPLOYED',
    module_version       VARCHAR(20) NOT NULL,
    module_purpose       CLOB NOT NULL,
    module_scope         CLOB,
    key_entities         VARCHAR(500),
    dependencies         VARCHAR(500),
    dependents           VARCHAR(500),
    data_owner           VARCHAR(100),
    technical_owner      VARCHAR(100),
    refresh_frequency    VARCHAR(50),
    version_date         DATE NOT NULL,
    is_current           BYTEINT NOT NULL DEFAULT 1,
    valid_from           DATE NOT NULL,
    valid_to             DATE DEFAULT DATE '9999-12-31',
    created_timestamp    TIMESTAMP(6) WITH TIME ZONE,
    updated_timestamp    TIMESTAMP(6) WITH TIME ZONE
)
PRIMARY INDEX (module_registry_key);

COMMENT ON TABLE BerkaLoanRisk_Memory.Module_Registry IS
'Version registry for all modules considered during data product design - DEPLOYED, PLANNED, or DEPRECATED';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Module_Registry.module_name IS 'Module name - DOMAIN, SEMANTIC, MEMORY, OBSERVABILITY, SEARCH, PREDICTION';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Module_Registry.deployment_status IS 'DEPLOYED, PLANNED, DEPRECATED';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Module_Registry.module_version IS 'Semantic version string e.g. 1.0.0';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Module_Registry.module_purpose IS 'Module purpose statement';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Module_Registry.module_scope IS 'In-scope items, exclusions, deferral notes';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Module_Registry.key_entities IS 'Comma-separated list of key entity tables';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Module_Registry.dependencies IS 'Upstream modules required';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Module_Registry.dependents IS 'Downstream modules that depend on this';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Module_Registry.data_owner IS 'Business data owner';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Module_Registry.technical_owner IS 'Technical contact';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Module_Registry.refresh_frequency IS 'Refresh frequency e.g. DAILY, BATCH';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Module_Registry.version_date IS 'Date this version became active';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Module_Registry.is_current IS '1 = current version, 0 = historical';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Module_Registry.valid_from IS 'Temporal validity start';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Module_Registry.valid_to IS 'Temporal validity end - 9999-12-31 for current';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Module_Registry.created_timestamp IS 'Record creation timestamp';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Module_Registry.updated_timestamp IS 'Record last update timestamp';

-- ---------------------------------------------------------------------
-- Design_Decision
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Memory.Design_Decision (
    decision_key              BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    decision_id               VARCHAR(50) NOT NULL,
    decision_version          INTEGER NOT NULL DEFAULT 1,
    decision_title            VARCHAR(200) NOT NULL,
    decision_description      CLOB,
    context                   CLOB,
    alternatives_considered   CLOB,
    rationale                 CLOB,
    consequences              CLOB,
    decision_status           VARCHAR(20) NOT NULL,
    decision_category         VARCHAR(50) NOT NULL,
    source_module             VARCHAR(50) NOT NULL,
    module_version            VARCHAR(20),
    affects_table             VARCHAR(200),
    decided_by                VARCHAR(100),
    decided_date              DATE,
    superseded_by             VARCHAR(50),
    valid_from                DATE NOT NULL,
    valid_to                  DATE DEFAULT DATE '9999-12-31',
    is_current                BYTEINT NOT NULL DEFAULT 1,
    created_timestamp         TIMESTAMP(6) WITH TIME ZONE,
    updated_timestamp         TIMESTAMP(6) WITH TIME ZONE
)
PRIMARY INDEX (decision_key);

COMMENT ON TABLE BerkaLoanRisk_Memory.Design_Decision IS
'Architecture Decision Records - captures why design choices were made, with version chain';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.decision_id IS 'Format DD-{MODULE}-{NNN} e.g. DD-MEMORY-001';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.decision_version IS 'Version number for this decision_id';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.decision_title IS 'Short title summarizing the decision';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.decision_description IS 'Full description of what was decided';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.context IS 'Why this decision needed to be made';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.alternatives_considered IS 'Other options considered';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.rationale IS 'Why the chosen option was selected';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.consequences IS 'Impact and trade-offs of this decision';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.decision_status IS 'PROPOSED, ACCEPTED, SUPERSEDED, DEPRECATED';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.decision_category IS 'ARCHITECTURE, SCHEMA, NAMING, PERFORMANCE, SECURITY, INTEGRATION, OPERATIONAL';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.source_module IS 'Module that owns this decision';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.module_version IS 'Module version when decision was made';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.affects_table IS 'Tables affected by this decision';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.decided_by IS 'Decision maker - team or individual';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.decided_date IS 'Date decision was made';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.superseded_by IS 'decision_id of replacement when status SUPERSEDED';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.valid_from IS 'Temporal validity start';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.valid_to IS 'Temporal validity end';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.is_current IS '1 = current version, 0 = historical';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.created_timestamp IS 'Record creation timestamp';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Design_Decision.updated_timestamp IS 'Record last update timestamp';

-- ---------------------------------------------------------------------
-- Business_Glossary
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Memory.Business_Glossary (
    glossary_key        BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    term                VARCHAR(200) NOT NULL,
    term_category       VARCHAR(50) NOT NULL,
    definition          CLOB NOT NULL,
    business_context    CLOB,
    synonyms            VARCHAR(500),
    related_terms       VARCHAR(500),
    related_table       VARCHAR(200),
    related_column      VARCHAR(200),
    source_module       VARCHAR(50) NOT NULL,
    module_version      VARCHAR(20),
    is_active           BYTEINT NOT NULL DEFAULT 1,
    valid_from          DATE NOT NULL,
    valid_to            DATE DEFAULT DATE '9999-12-31',
    created_timestamp   TIMESTAMP(6) WITH TIME ZONE,
    updated_timestamp   TIMESTAMP(6) WITH TIME ZONE
)
PRIMARY INDEX (glossary_key);

COMMENT ON TABLE BerkaLoanRisk_Memory.Business_Glossary IS
'Domain term definitions - reduces ambiguity for agents and new team members';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Business_Glossary.term IS 'Glossary term being defined';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Business_Glossary.term_category IS 'ENTITY, ATTRIBUTE, METRIC, BUSINESS_RULE, CLASSIFICATION, REFERENCE_CODE';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Business_Glossary.definition IS 'Definition of the term';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Business_Glossary.business_context IS 'How the term is used in this data product';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Business_Glossary.synonyms IS 'Other names for this term';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Business_Glossary.related_terms IS 'Related glossary terms';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Business_Glossary.related_table IS 'Table where this term is realized';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Business_Glossary.related_column IS 'Column where this term is realized';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Business_Glossary.source_module IS 'Module that introduces this term';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Business_Glossary.module_version IS 'Module version when term added';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Business_Glossary.is_active IS '1 = active term, 0 = retired or superseded';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Business_Glossary.valid_from IS 'Temporal validity start';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Business_Glossary.valid_to IS 'Temporal validity end';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Business_Glossary.created_timestamp IS 'Record creation timestamp';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Business_Glossary.updated_timestamp IS 'Record last update timestamp';

-- ---------------------------------------------------------------------
-- Query_Cookbook
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Memory.Query_Cookbook (
    recipe_key              BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    recipe_id               VARCHAR(50) NOT NULL,
    recipe_title            VARCHAR(200) NOT NULL,
    recipe_description      CLOB NOT NULL,
    use_case                VARCHAR(200) NOT NULL,
    target_module           VARCHAR(50) NOT NULL,
    sql_template            CLOB NOT NULL,
    parameter_descriptions  CLOB,
    performance_notes       CLOB,
    complexity              VARCHAR(20) NOT NULL,
    source_module           VARCHAR(50) NOT NULL,
    module_version          VARCHAR(20),
    is_active               BYTEINT NOT NULL DEFAULT 1,
    valid_from              DATE NOT NULL,
    valid_to                DATE DEFAULT DATE '9999-12-31',
    created_timestamp       TIMESTAMP(6) WITH TIME ZONE,
    updated_timestamp       TIMESTAMP(6) WITH TIME ZONE
)
PRIMARY INDEX (recipe_key);

COMMENT ON TABLE BerkaLoanRisk_Memory.Query_Cookbook IS
'Proven query patterns - agents use these as starting points rather than generating SQL from scratch';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Query_Cookbook.recipe_id IS 'Format QC-{MODULE}-{NNN} e.g. QC-MEMORY-001';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Query_Cookbook.recipe_title IS 'Short title for the recipe';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Query_Cookbook.recipe_description IS 'Description of what the recipe does';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Query_Cookbook.use_case IS 'Use case the recipe serves';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Query_Cookbook.target_module IS 'DOMAIN, SEMANTIC, SEARCH, MEMORY, PREDICTION, OBSERVABILITY, CROSS';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Query_Cookbook.sql_template IS 'SQL with :parameter placeholders';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Query_Cookbook.parameter_descriptions IS 'Description of each parameter';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Query_Cookbook.performance_notes IS 'Performance characteristics and tips';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Query_Cookbook.complexity IS 'SIMPLE, MODERATE, COMPLEX, ADVANCED';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Query_Cookbook.source_module IS 'Module that owns this recipe';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Query_Cookbook.module_version IS 'Module version when recipe added';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Query_Cookbook.is_active IS '1 = active recipe, 0 = retired';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Query_Cookbook.valid_from IS 'Temporal validity start';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Query_Cookbook.valid_to IS 'Temporal validity end';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Query_Cookbook.created_timestamp IS 'Record creation timestamp';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Query_Cookbook.updated_timestamp IS 'Record last update timestamp';

-- ---------------------------------------------------------------------
-- Implementation_Note
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Memory.Implementation_Note (
    note_key            BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    note_id             VARCHAR(50) NOT NULL,
    note_title          VARCHAR(200) NOT NULL,
    note_content        CLOB NOT NULL,
    note_category       VARCHAR(50) NOT NULL,
    severity            VARCHAR(20),
    affects_table       VARCHAR(200),
    resolution_status   VARCHAR(20),
    resolution_notes    CLOB,
    source_module       VARCHAR(50) NOT NULL,
    module_version      VARCHAR(20),
    is_active           BYTEINT NOT NULL DEFAULT 1,
    valid_from          DATE NOT NULL,
    valid_to            DATE DEFAULT DATE '9999-12-31',
    created_timestamp   TIMESTAMP(6) WITH TIME ZONE,
    updated_timestamp   TIMESTAMP(6) WITH TIME ZONE
)
PRIMARY INDEX (note_key);

COMMENT ON TABLE BerkaLoanRisk_Memory.Implementation_Note IS
'Operational knowledge - workarounds, known issues, deployment tips, and gotchas';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Implementation_Note.note_id IS 'Format IN-{MODULE}-{NNN} e.g. IN-MEMORY-001';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Implementation_Note.note_title IS 'Short title for the note';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Implementation_Note.note_content IS 'Full content of the note';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Implementation_Note.note_category IS 'DEPLOYMENT, WORKAROUND, KNOWN_ISSUE, PERFORMANCE_TIP, OPERATIONAL, SECURITY';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Implementation_Note.severity IS 'LOW, MEDIUM, HIGH, CRITICAL';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Implementation_Note.affects_table IS 'Tables affected by this note';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Implementation_Note.resolution_status IS 'OPEN, IN_PROGRESS, RESOLVED, WONT_FIX';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Implementation_Note.resolution_notes IS 'Notes about resolution if applicable';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Implementation_Note.source_module IS 'Module that owns this note';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Implementation_Note.module_version IS 'Module version when note added';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Implementation_Note.is_active IS '1 = active note, 0 = archived';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Implementation_Note.valid_from IS 'Temporal validity start';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Implementation_Note.valid_to IS 'Temporal validity end';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Implementation_Note.created_timestamp IS 'Record creation timestamp';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Implementation_Note.updated_timestamp IS 'Record last update timestamp';

-- ---------------------------------------------------------------------
-- Change_Log
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Memory.Change_Log (
    change_key          BIGINT GENERATED ALWAYS AS IDENTITY NOT NULL,
    change_id           VARCHAR(50) NOT NULL,
    version_number      VARCHAR(20) NOT NULL,
    change_title        VARCHAR(200) NOT NULL,
    change_description  CLOB NOT NULL,
    change_type         VARCHAR(30) NOT NULL,
    change_category     VARCHAR(50) NOT NULL,
    source_module       VARCHAR(50) NOT NULL,
    affects_table       VARCHAR(200),
    migration_steps     CLOB,
    rollback_steps      CLOB,
    related_decision_id VARCHAR(50),
    deployed_date       DATE,
    deployed_by         VARCHAR(100),
    deployment_status   VARCHAR(20) NOT NULL,
    created_timestamp   TIMESTAMP(6) WITH TIME ZONE
)
PRIMARY INDEX (change_key);

COMMENT ON TABLE BerkaLoanRisk_Memory.Change_Log IS
'Versioned change history - one row per point-in-time event, ordered by version_number';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Change_Log.change_id IS 'Format CL-{MODULE}-{NNN} e.g. CL-MEMORY-001';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Change_Log.version_number IS 'Semantic version e.g. 1.0.0';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Change_Log.change_title IS 'Short title for the change';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Change_Log.change_description IS 'Full description of what changed';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Change_Log.change_type IS 'INITIAL_RELEASE, SCHEMA_CHANGE, FEATURE_ADDITION, BUG_FIX, PERFORMANCE, DEPRECATION';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Change_Log.change_category IS 'BREAKING, NON_BREAKING, ADDITIVE, DEPRECATION';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Change_Log.source_module IS 'Module that this change applies to';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Change_Log.affects_table IS 'Tables affected by this change';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Change_Log.migration_steps IS 'Migration SQL or steps';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Change_Log.rollback_steps IS 'Rollback SQL or steps';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Change_Log.related_decision_id IS 'Links to Design_Decision.decision_id';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Change_Log.deployed_date IS 'Date the change was deployed';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Change_Log.deployed_by IS 'Deployer name';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Change_Log.deployment_status IS 'PLANNED, DEPLOYED, ROLLED_BACK';
COMMENT ON COLUMN BerkaLoanRisk_Memory.Change_Log.created_timestamp IS 'Record creation timestamp';
