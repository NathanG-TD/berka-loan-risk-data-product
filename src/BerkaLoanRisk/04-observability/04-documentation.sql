-- =====================================================================
-- BerkaLoanRisk Observability Module - Documentation Capture
-- Database: BerkaLoanRisk_Memory
-- =====================================================================

-- ---------------------------------------------------------------------
-- Design_Decision - Observability-specific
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
('DD-OBSERVABILITY-001', 1,
 'Separate definitional lineage (data_lineage) from operational lineage (lineage_run)',
 'data_lineage holds one row per declared source-to-target flow; lineage_run holds many rows per flow over time. The pair is OpenLineage-aligned (Job vs Run).',
 'Mixing definitional and operational lineage in a single table conflates blueprint with telemetry. Per the design standard, agent visualisation needs a deduplicated edge list while monitoring needs the full event stream.',
 'Considered single lineage table with a run_dts column.',
 'Separation gives stable graph rendering, independent retention policies, and clean OpenLineage Job/Run mapping.',
 'lineage_run grows with batch frequency; data_lineage stays small. Consumers of v_lineage_run_latest get the joined view of both.',
 'ACCEPTED', 'ARCHITECTURE',
 'OBSERVABILITY', '1.0.0', 'data_lineage, lineage_run',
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
('DD-OBSERVABILITY-002', 1,
 'Table-level (not row-level) change tracking in change_event',
 'change_event records aggregate changes - one row per (table, batch, change_type) - rather than one row per modified data row.',
 'A row-level audit log on a 5369-row Disposition load would be 5369 audit rows. The Observability standard specifies aggregate metrics over scale-out logging.',
 'Considered row-level audit triggers with full image capture.',
 'Aggregate logging scales linearly with batches, not data volume. Sufficient for compliance and SLA monitoring at this product scale.',
 'change_event tells you what was changed at the table level, not which specific rows changed. Row-level history is in Loan_H, Account_H, etc. via SCD2.',
 'ACCEPTED', 'OPERATIONAL',
 'OBSERVABILITY', '1.0.0', 'change_event',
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
('DD-OBSERVABILITY-003', 1,
 'Omit model_performance table in v1 (no Prediction module)',
 'The standard Observability schema includes model_performance for ML model accuracy tracking. v1 of BerkaLoanRisk has no Prediction module, so model_performance is omitted.',
 'Per design standard scope-lock, only deploy what is in scope. Adding model_performance with no models would create empty schema.',
 'Considered including the model_performance DDL as a placeholder.',
 'Omitting it is consistent with the SCOPE-002 decision and Module_Registry record showing Prediction as PLANNED. The table will be added when Prediction is built.',
 'When Prediction is added, this Observability module will need a 1.1.0 release with model_performance and an associated Change_Log entry.',
 'ACCEPTED', 'ARCHITECTURE',
 'OBSERVABILITY', '1.0.0', 'model_performance (deferred)',
 'BerkaLoanRisk Architect', CURRENT_DATE,
 CURRENT_DATE, DATE '9999-12-31', 1,
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- ---------------------------------------------------------------------
-- Change_Log - Observability initial release
-- ---------------------------------------------------------------------

INSERT INTO BerkaLoanRisk_Memory.Change_Log
(change_id, version_number, change_title, change_description,
 change_type, change_category, source_module,
 affects_table, migration_steps, rollback_steps,
 related_decision_id, deployed_date, deployed_by, deployment_status,
 created_timestamp)
VALUES
('CL-OBSERVABILITY-001', '1.0.0',
 'Initial release of Observability module',
 'Deploys change_event, data_quality_metric, data_lineage, lineage_run, agent_outcome tables plus v_quality_latest and v_lineage_run_latest views. Seeds initial lineage flows and data quality metrics.',
 'INITIAL_RELEASE', 'ADDITIVE', 'OBSERVABILITY',
 'change_event, data_quality_metric, data_lineage, lineage_run, agent_outcome',
 'Run 04-observability/01-tables.sql, 02-views.sql, 03-seed-data.sql, 04-documentation.sql in order.',
 'DROP DATABASE BerkaLoanRisk_Observability ALL.',
 'DD-OBSERVABILITY-001', CURRENT_DATE, 'BerkaLoanRisk Architect', 'DEPLOYED',
 CURRENT_TIMESTAMP(6));

-- ---------------------------------------------------------------------
-- Business_Glossary - Observability-introduced terms
-- ---------------------------------------------------------------------

INSERT INTO BerkaLoanRisk_Memory.Business_Glossary
(term, term_category, definition, business_context,
 synonyms, related_terms, related_table, related_column,
 source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('Definitional Lineage', 'ENTITY',
 'A declared structural data flow recorded once when the pipeline is designed - one source-to-target relationship plus the transforming job.',
 'Stored in data_lineage. Read by graph rendering tools and impact analysis. Distinct from operational lineage (which run and how it went).',
 'lineage definition, flow blueprint',
 'Operational Lineage',
 'data_lineage', 'lineage_id',
 'OBSERVABILITY', '1.0.0',
 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

INSERT INTO BerkaLoanRisk_Memory.Business_Glossary
(term, term_category, definition, business_context,
 synonyms, related_terms, related_table, related_column,
 source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('Operational Lineage', 'ENTITY',
 'A single execution of a declared data flow - timing, volumes, status, errors. One row per run.',
 'Stored in lineage_run with FK to data_lineage. Drives monitoring dashboards, SLA checks, and freshness calculations.',
 'lineage execution, run record',
 'Definitional Lineage',
 'lineage_run', 'lineage_run_id',
 'OBSERVABILITY', '1.0.0',
 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

INSERT INTO BerkaLoanRisk_Memory.Business_Glossary
(term, term_category, definition, business_context,
 synonyms, related_terms, related_table, related_column,
 source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('Quality Threshold', 'METRIC',
 'The minimum acceptable value for a data quality metric. is_threshold_met = 1 when the measured value meets or exceeds this threshold.',
 'Drives alerting - any quality_metric row with is_threshold_met = 0 should trigger investigation.',
 'SLA threshold, quality target',
 'Data Quality Metric',
 'data_quality_metric', 'quality_threshold',
 'OBSERVABILITY', '1.0.0',
 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));

-- ---------------------------------------------------------------------
-- Query_Cookbook - Observability recipes
-- ---------------------------------------------------------------------

INSERT INTO BerkaLoanRisk_Memory.Query_Cookbook
(recipe_id, recipe_title, recipe_description, use_case,
 target_module, sql_template, parameter_descriptions,
 performance_notes, complexity,
 source_module, module_version,
 is_active, valid_from, valid_to,
 created_timestamp, updated_timestamp)
VALUES
('QC-OBSERVABILITY-001',
 'Latest data quality status across all tables',
 'Returns the latest measurement per (table, column, metric) with the threshold-met flag.',
 'Quality dashboard, alerting check',
 'OBSERVABILITY',
 'SELECT database_name, table_name, column_name, metric_name, metric_value, quality_threshold, is_threshold_met, measured_dts FROM BerkaLoanRisk_Observability.v_quality_latest ORDER BY is_threshold_met, table_name;',
 'No parameters.',
 'View applies a per-group ROW_NUMBER QUALIFY - acceptable for the small data_quality_metric volume.',
 'SIMPLE',
 'OBSERVABILITY', '1.0.0',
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
('QC-XMODULE-002',
 'Cross-module: Domain freshness via lineage runs',
 'For every Domain table, return the last run timestamp that loaded it.',
 'Freshness check before running risk reports',
 'CROSS',
 'SELECT lrl.target_database, lrl.target_table, lrl.last_run_dts, lrl.last_run_status, lrl.last_records_written FROM BerkaLoanRisk_Observability.v_lineage_run_latest lrl WHERE lrl.target_database = ''BerkaLoanRisk_Domain'' ORDER BY lrl.target_table;',
 'No parameters.',
 'Joins two small tables.',
 'MODERATE',
 'OBSERVABILITY', '1.0.0',
 1, CURRENT_DATE, DATE '9999-12-31',
 CURRENT_TIMESTAMP(6), CURRENT_TIMESTAMP(6));
