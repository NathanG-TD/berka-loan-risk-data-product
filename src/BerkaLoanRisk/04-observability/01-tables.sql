-- =====================================================================
-- BerkaLoanRisk Observability Module - Table DDL
-- Database: BerkaLoanRisk_Observability
-- Standard: Observability Module Design Standard v1.6
-- =====================================================================

-- ---------------------------------------------------------------------
-- change_event - table-level change tracking
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Observability.change_event (
    change_event_id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY,
    database_name VARCHAR(128),
    table_name VARCHAR(128) NOT NULL,
    change_type VARCHAR(20) NOT NULL,
    change_dts TIMESTAMP(6) WITH TIME ZONE NOT NULL,
    changed_by VARCHAR(100) NOT NULL,
    change_reason VARCHAR(500),
    change_source VARCHAR(50),
    records_affected INTEGER,
    columns_changed VARCHAR(1000),
    batch_key VARCHAR(100),
    job_name VARCHAR(200),
    created_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6)
)
PRIMARY INDEX (change_event_id);

COMMENT ON TABLE BerkaLoanRisk_Observability.change_event IS
'Table-level change event tracking - aggregated changes for audit trail, NOT per-record';
COMMENT ON COLUMN BerkaLoanRisk_Observability.change_event.change_event_id IS 'Surrogate key';
COMMENT ON COLUMN BerkaLoanRisk_Observability.change_event.database_name IS 'Database where change occurred';
COMMENT ON COLUMN BerkaLoanRisk_Observability.change_event.table_name IS 'Table that was changed';
COMMENT ON COLUMN BerkaLoanRisk_Observability.change_event.change_type IS 'INSERT, UPDATE, DELETE, MERGE, TRUNCATE';
COMMENT ON COLUMN BerkaLoanRisk_Observability.change_event.change_dts IS 'Timestamp when change occurred';
COMMENT ON COLUMN BerkaLoanRisk_Observability.change_event.changed_by IS 'User or process that made the change';
COMMENT ON COLUMN BerkaLoanRisk_Observability.change_event.change_reason IS 'Reason for change';
COMMENT ON COLUMN BerkaLoanRisk_Observability.change_event.change_source IS 'ETL, API, MANUAL, AGENT';
COMMENT ON COLUMN BerkaLoanRisk_Observability.change_event.records_affected IS 'Aggregate count of records affected';
COMMENT ON COLUMN BerkaLoanRisk_Observability.change_event.columns_changed IS 'Comma-separated list of columns modified';
COMMENT ON COLUMN BerkaLoanRisk_Observability.change_event.batch_key IS 'Batch identifier linking related changes';
COMMENT ON COLUMN BerkaLoanRisk_Observability.change_event.job_name IS 'ETL job or process name';
COMMENT ON COLUMN BerkaLoanRisk_Observability.change_event.created_at IS 'Timestamp record was created';

-- ---------------------------------------------------------------------
-- data_quality_metric
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Observability.data_quality_metric (
    quality_metric_id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY,
    database_name VARCHAR(128),
    table_name VARCHAR(128) NOT NULL,
    column_name VARCHAR(128),
    metric_name VARCHAR(128) NOT NULL,
    metric_value DECIMAL(10,4),
    metric_category VARCHAR(50),
    measured_dts TIMESTAMP(6) WITH TIME ZONE NOT NULL,
    quality_threshold DECIMAL(5,4),
    is_threshold_met BYTEINT NOT NULL DEFAULT 0,
    sample_size INTEGER,
    created_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6)
)
PRIMARY INDEX (quality_metric_id);

COMMENT ON TABLE BerkaLoanRisk_Observability.data_quality_metric IS
'Data quality metrics by table and column - tracks quality trends';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_quality_metric.quality_metric_id IS 'Surrogate key';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_quality_metric.database_name IS 'Database containing the measured table';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_quality_metric.table_name IS 'Measured table';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_quality_metric.column_name IS 'Measured column - NULL for table-level metrics';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_quality_metric.metric_name IS 'COMPLETENESS, VALIDITY, UNIQUENESS, TIMELINESS, CONSISTENCY, ACCURACY';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_quality_metric.metric_value IS 'Measured value typically 0.0 to 1.0';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_quality_metric.metric_category IS 'Metric category';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_quality_metric.measured_dts IS 'When the metric was measured';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_quality_metric.quality_threshold IS 'Minimum acceptable value';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_quality_metric.is_threshold_met IS '1 = passes, 0 = fails';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_quality_metric.sample_size IS 'Sample size for measurement';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_quality_metric.created_at IS 'Timestamp record was created';

-- ---------------------------------------------------------------------
-- data_lineage - definitional flows
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Observability.data_lineage (
    lineage_id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY,
    source_database VARCHAR(128),
    source_table VARCHAR(100),
    source_system VARCHAR(100),
    target_database VARCHAR(128),
    target_table VARCHAR(100) NOT NULL,
    job_name VARCHAR(200),
    transformation_type VARCHAR(50),
    transformation_logic VARCHAR(4000),
    openlineage_job_name VARCHAR(200),
    openlineage_namespace VARCHAR(200),
    is_active BYTEINT NOT NULL DEFAULT 1,
    registered_dts TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6),
    retired_dts TIMESTAMP(6) WITH TIME ZONE,
    created_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6)
)
PRIMARY INDEX (lineage_id);

COMMENT ON TABLE BerkaLoanRisk_Observability.data_lineage IS
'Definitional data lineage - declares source-to-target flows; one row per unique flow';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_lineage.lineage_id IS 'Surrogate key';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_lineage.source_database IS 'Source database name';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_lineage.source_table IS 'Source table name';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_lineage.source_system IS 'External source system - NULL if internal';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_lineage.target_database IS 'Target database name';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_lineage.target_table IS 'Target table name';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_lineage.job_name IS 'Job or process name';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_lineage.transformation_type IS 'ETL, FEATURE_ENG, AGGREGATION, JOIN, EMBEDDING_GEN';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_lineage.transformation_logic IS 'SQL or prose description';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_lineage.openlineage_job_name IS 'OpenLineage job identifier';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_lineage.openlineage_namespace IS 'OpenLineage namespace';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_lineage.is_active IS '1 = live flow, 0 = retired';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_lineage.registered_dts IS 'When flow was first registered';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_lineage.retired_dts IS 'When flow was retired - NULL while active';
COMMENT ON COLUMN BerkaLoanRisk_Observability.data_lineage.created_at IS 'Record creation timestamp';

-- ---------------------------------------------------------------------
-- lineage_run - execution log
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Observability.lineage_run (
    lineage_run_id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY,
    lineage_id INTEGER NOT NULL,
    run_dts TIMESTAMP(6) WITH TIME ZONE NOT NULL,
    run_status VARCHAR(20) NOT NULL,
    run_duration_ms INTEGER,
    records_read INTEGER,
    records_written INTEGER,
    records_rejected INTEGER,
    batch_key VARCHAR(100),
    job_name VARCHAR(200),
    openlineage_run_id VARCHAR(200),
    error_message VARCHAR(2000),
    created_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6)
)
PRIMARY INDEX (lineage_run_id);

COMMENT ON TABLE BerkaLoanRisk_Observability.lineage_run IS
'Operational lineage execution log - one row per execution of a declared flow';
COMMENT ON COLUMN BerkaLoanRisk_Observability.lineage_run.lineage_run_id IS 'Surrogate key';
COMMENT ON COLUMN BerkaLoanRisk_Observability.lineage_run.lineage_id IS 'FK to data_lineage';
COMMENT ON COLUMN BerkaLoanRisk_Observability.lineage_run.run_dts IS 'Execution timestamp';
COMMENT ON COLUMN BerkaLoanRisk_Observability.lineage_run.run_status IS 'SUCCESS, FAILED, PARTIAL, RUNNING';
COMMENT ON COLUMN BerkaLoanRisk_Observability.lineage_run.run_duration_ms IS 'Execution duration ms';
COMMENT ON COLUMN BerkaLoanRisk_Observability.lineage_run.records_read IS 'Input volume';
COMMENT ON COLUMN BerkaLoanRisk_Observability.lineage_run.records_written IS 'Output volume';
COMMENT ON COLUMN BerkaLoanRisk_Observability.lineage_run.records_rejected IS 'Rejected during transformation';
COMMENT ON COLUMN BerkaLoanRisk_Observability.lineage_run.batch_key IS 'Links to change_event.batch_key';
COMMENT ON COLUMN BerkaLoanRisk_Observability.lineage_run.job_name IS 'Job name denormalised for fast filter';
COMMENT ON COLUMN BerkaLoanRisk_Observability.lineage_run.openlineage_run_id IS 'OpenLineage run UUID';
COMMENT ON COLUMN BerkaLoanRisk_Observability.lineage_run.error_message IS 'Captured on FAILED or PARTIAL runs';
COMMENT ON COLUMN BerkaLoanRisk_Observability.lineage_run.created_at IS 'Record creation timestamp';

-- ---------------------------------------------------------------------
-- agent_outcome
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Observability.agent_outcome (
    outcome_id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY,
    agent_key VARCHAR(100) NOT NULL,
    session_key VARCHAR(100),
    action_type VARCHAR(50) NOT NULL,
    action_dts TIMESTAMP(6) WITH TIME ZONE NOT NULL,
    tables_accessed VARCHAR(1000),
    outcome_status VARCHAR(20) NOT NULL,
    user_feedback VARCHAR(20),
    execution_time_ms INTEGER,
    records_processed INTEGER,
    created_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6)
)
PRIMARY INDEX (outcome_id);

COMMENT ON TABLE BerkaLoanRisk_Observability.agent_outcome IS
'Agent action outcomes and user feedback - enables closed-loop learning';
COMMENT ON COLUMN BerkaLoanRisk_Observability.agent_outcome.outcome_id IS 'Surrogate key';
COMMENT ON COLUMN BerkaLoanRisk_Observability.agent_outcome.agent_key IS 'Agent identifier';
COMMENT ON COLUMN BerkaLoanRisk_Observability.agent_outcome.session_key IS 'Session context';
COMMENT ON COLUMN BerkaLoanRisk_Observability.agent_outcome.action_type IS 'QUERY, RECOMMENDATION, DECISION, PREDICTION';
COMMENT ON COLUMN BerkaLoanRisk_Observability.agent_outcome.action_dts IS 'Action timestamp';
COMMENT ON COLUMN BerkaLoanRisk_Observability.agent_outcome.tables_accessed IS 'Comma-separated database.table list';
COMMENT ON COLUMN BerkaLoanRisk_Observability.agent_outcome.outcome_status IS 'SUCCESS, PARTIAL, FAILED';
COMMENT ON COLUMN BerkaLoanRisk_Observability.agent_outcome.user_feedback IS 'POSITIVE, NEUTRAL, NEGATIVE, CORRECTION';
COMMENT ON COLUMN BerkaLoanRisk_Observability.agent_outcome.execution_time_ms IS 'Action execution time in ms';
COMMENT ON COLUMN BerkaLoanRisk_Observability.agent_outcome.records_processed IS 'Aggregate count, not individual keys';
COMMENT ON COLUMN BerkaLoanRisk_Observability.agent_outcome.created_at IS 'Record creation timestamp';
