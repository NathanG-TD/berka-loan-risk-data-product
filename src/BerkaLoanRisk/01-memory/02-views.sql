-- =====================================================================
-- BerkaLoanRisk Memory Module - Views
-- Database: BerkaLoanRisk_Memory
-- =====================================================================

-- Runtime memory views ----------------------------------------------------

REPLACE VIEW BerkaLoanRisk_Memory.v_interactions_summary AS
SELECT
    ses.session_id,
    itx.interaction_seq,
    itx.interaction_type,
    itx.user_input,
    itx.action_taken,
    itx.sql_executed,
    itx.query_result_count,
    itx.execution_time_ms,
    itx.outcome_status,
    itx.user_feedback,
    itx.referenced_tables,
    itx.scope_level,
    itx.scope_identifier,
    itx.interaction_dts
FROM BerkaLoanRisk_Memory.agent_interaction itx
INNER JOIN BerkaLoanRisk_Memory.agent_session ses
    ON ses.session_id = itx.session_id;

COMMENT ON VIEW BerkaLoanRisk_Memory.v_interactions_summary IS
'Agent interaction summary - simplified view of agent interactions with table references for filtering and analysis';

REPLACE VIEW BerkaLoanRisk_Memory.v_active_sessions AS
SELECT
    session_id,
    session_key,
    agent_key,
    user_key,
    session_start_dts,
    session_status,
    session_goal,
    scope_level,
    scope_identifier
FROM BerkaLoanRisk_Memory.agent_session
WHERE session_status = 'ACTIVE';

COMMENT ON VIEW BerkaLoanRisk_Memory.v_active_sessions IS
'Currently active agent sessions - filters session_status = ACTIVE';

-- Documentation views ----------------------------------------------------

REPLACE VIEW BerkaLoanRisk_Memory.v_Current_Decisions AS
SELECT
    decision_key,
    decision_id,
    decision_version,
    decision_title,
    decision_description,
    context,
    alternatives_considered,
    rationale,
    consequences,
    decision_status,
    decision_category,
    source_module,
    module_version,
    affects_table,
    decided_by,
    decided_date,
    valid_from,
    valid_to
FROM BerkaLoanRisk_Memory.Design_Decision
WHERE is_current = 1
  AND decision_status <> 'SUPERSEDED';

COMMENT ON VIEW BerkaLoanRisk_Memory.v_Current_Decisions IS
'Current Design_Decision records - filters is_current = 1 and not SUPERSEDED';

REPLACE VIEW BerkaLoanRisk_Memory.v_Module_Registry_Current AS
SELECT
    module_registry_key,
    module_name,
    database_name,
    deployment_status,
    module_version,
    module_purpose,
    module_scope,
    key_entities,
    dependencies,
    dependents,
    data_owner,
    technical_owner,
    refresh_frequency,
    version_date,
    valid_from,
    valid_to
FROM BerkaLoanRisk_Memory.Module_Registry
WHERE is_current = 1;

COMMENT ON VIEW BerkaLoanRisk_Memory.v_Module_Registry_Current IS
'Current version of each module in the data product - is_current = 1';

REPLACE VIEW BerkaLoanRisk_Memory.v_Glossary_Active AS
SELECT
    glossary_key,
    term,
    term_category,
    definition,
    business_context,
    synonyms,
    related_terms,
    related_table,
    related_column,
    source_module,
    module_version,
    valid_from,
    valid_to
FROM BerkaLoanRisk_Memory.Business_Glossary
WHERE is_active = 1;

COMMENT ON VIEW BerkaLoanRisk_Memory.v_Glossary_Active IS
'Active glossary terms - is_active = 1';

REPLACE VIEW BerkaLoanRisk_Memory.v_Cookbook_Active AS
SELECT
    recipe_key,
    recipe_id,
    recipe_title,
    recipe_description,
    use_case,
    target_module,
    sql_template,
    parameter_descriptions,
    performance_notes,
    complexity,
    source_module,
    module_version,
    valid_from,
    valid_to
FROM BerkaLoanRisk_Memory.Query_Cookbook
WHERE is_active = 1;

COMMENT ON VIEW BerkaLoanRisk_Memory.v_Cookbook_Active IS
'Active query recipes - is_active = 1';

REPLACE VIEW BerkaLoanRisk_Memory.v_Issues_Open AS
SELECT
    note_key,
    note_id,
    note_title,
    note_content,
    note_category,
    severity,
    affects_table,
    resolution_status,
    source_module,
    module_version,
    valid_from
FROM BerkaLoanRisk_Memory.Implementation_Note
WHERE is_active = 1
  AND resolution_status IN ('OPEN', 'IN_PROGRESS');

COMMENT ON VIEW BerkaLoanRisk_Memory.v_Issues_Open IS
'Open implementation issues - resolution_status OPEN or IN_PROGRESS';

REPLACE VIEW BerkaLoanRisk_Memory.v_Change_History AS
SELECT
    change_key,
    change_id,
    version_number,
    change_title,
    change_description,
    change_type,
    change_category,
    source_module,
    affects_table,
    related_decision_id,
    deployed_date,
    deployed_by,
    deployment_status
FROM BerkaLoanRisk_Memory.Change_Log;

COMMENT ON VIEW BerkaLoanRisk_Memory.v_Change_History IS
'Full change log - consumer should ORDER BY version_number, created_timestamp DESC';
