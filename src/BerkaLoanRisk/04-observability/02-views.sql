-- =====================================================================
-- BerkaLoanRisk Observability Module - Views
-- Database: BerkaLoanRisk_Observability
-- =====================================================================

-- ---------------------------------------------------------------------
-- v_quality_latest - latest data quality metric per (table, column, metric)
-- ---------------------------------------------------------------------
REPLACE VIEW BerkaLoanRisk_Observability.v_quality_latest AS
SELECT
    dqm.database_name,
    dqm.table_name,
    dqm.column_name,
    dqm.metric_name,
    dqm.metric_value,
    dqm.metric_category,
    dqm.measured_dts,
    dqm.quality_threshold,
    dqm.is_threshold_met,
    dqm.sample_size
FROM BerkaLoanRisk_Observability.data_quality_metric dqm
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY dqm.database_name, dqm.table_name,
                 COALESCE(dqm.column_name, ''), dqm.metric_name
    ORDER BY dqm.measured_dts DESC
) = 1;

COMMENT ON VIEW BerkaLoanRisk_Observability.v_quality_latest IS
'Latest data quality metric per database+table+column+metric';

-- ---------------------------------------------------------------------
-- v_lineage_run_latest - latest run per declared flow
-- ---------------------------------------------------------------------
REPLACE VIEW BerkaLoanRisk_Observability.v_lineage_run_latest AS
SELECT
    dlg.lineage_id,
    dlg.source_database,
    dlg.source_table,
    dlg.job_name,
    dlg.target_database,
    dlg.target_table,
    dlg.transformation_type,
    dlg.is_active,
    lrn.lineage_run_id,
    lrn.run_dts AS last_run_dts,
    lrn.run_status AS last_run_status,
    lrn.run_duration_ms AS last_run_duration_ms,
    lrn.records_read AS last_records_read,
    lrn.records_written AS last_records_written,
    lrn.records_rejected AS last_records_rejected,
    lrn.error_message AS last_error_message
FROM BerkaLoanRisk_Observability.data_lineage dlg
LEFT OUTER JOIN BerkaLoanRisk_Observability.lineage_run lrn
    ON lrn.lineage_id = dlg.lineage_id
   AND lrn.run_dts = (
       SELECT MAX(lr2.run_dts)
       FROM BerkaLoanRisk_Observability.lineage_run lr2
       WHERE lr2.lineage_id = dlg.lineage_id
   )
WHERE dlg.is_active = 1;

COMMENT ON VIEW BerkaLoanRisk_Observability.v_lineage_run_latest IS
'Latest execution per active data_lineage flow - blueprint plus most recent run';
