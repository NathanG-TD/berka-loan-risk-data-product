-- =====================================================================
-- BerkaLoanRisk Semantic Module - Views
-- Database: BerkaLoanRisk_Semantic
-- =====================================================================

-- ---------------------------------------------------------------------
-- v_entity_catalog - simple list of active entities
-- ---------------------------------------------------------------------
REPLACE VIEW BerkaLoanRisk_Semantic.v_entity_catalog AS
SELECT
    entity_name,
    module_name,
    database_name,
    table_name,
    view_name,
    natural_key_column,
    surrogate_key_column,
    temporal_pattern,
    industry_standard
FROM BerkaLoanRisk_Semantic.entity_metadata
WHERE is_active = 1;

COMMENT ON VIEW BerkaLoanRisk_Semantic.v_entity_catalog IS
'Active entity catalog across all modules - agent entry point for entity discovery';

-- ---------------------------------------------------------------------
-- v_entity_schema - entity + columns combined
-- ---------------------------------------------------------------------
REPLACE VIEW BerkaLoanRisk_Semantic.v_entity_schema AS
SELECT
    ent.entity_name,
    ent.module_name,
    ent.database_name,
    ent.table_name,
    col.column_name,
    col.business_description,
    col.data_type,
    col.is_required,
    col.is_pii,
    col.is_sensitive,
    col.data_classification
FROM BerkaLoanRisk_Semantic.entity_metadata ent
INNER JOIN BerkaLoanRisk_Semantic.column_metadata col
    ON col.database_name = ent.database_name
   AND col.table_name = ent.table_name
WHERE ent.is_active = 1
  AND col.is_active = 1;

COMMENT ON VIEW BerkaLoanRisk_Semantic.v_entity_schema IS
'Joined entity and column metadata - one row per (entity, column)';

-- ---------------------------------------------------------------------
-- v_relationship_paths - multi-hop join discovery (TESTED)
-- ---------------------------------------------------------------------
REPLACE VIEW BerkaLoanRisk_Semantic.v_relationship_paths AS
WITH RECURSIVE relationship_paths (
    source_table,
    target_table,
    path_tables,
    path_joins,
    hop_count,
    path_description
) AS (
    -- Anchor: Forward (1-hop)
    SELECT
        source_table,
        target_table,
        source_table || ' -> ' || target_table AS path_tables,
        'JOIN ' || target_table || ' ON ' ||
            target_table || '.' || target_column || ' = ' ||
            source_table || '.' || source_column AS path_joins,
        1 AS hop_count,
        relationship_description AS path_description
    FROM BerkaLoanRisk_Semantic.table_relationship
    WHERE is_active = 1

    UNION ALL

    -- Anchor: Reversed (1-hop backward)
    SELECT
        target_table AS source_table,
        source_table AS target_table,
        target_table || ' -> ' || source_table AS path_tables,
        'JOIN ' || source_table || ' ON ' ||
            source_table || '.' || source_column || ' = ' ||
            target_table || '.' || target_column AS path_joins,
        1 AS hop_count,
        'REVERSE: ' || relationship_description AS path_description
    FROM BerkaLoanRisk_Semantic.table_relationship
    WHERE is_active = 1

    UNION ALL

    -- Recursive: Forward
    SELECT
        rp.source_table,
        tr.target_table,
        rp.path_tables || ' -> ' || tr.target_table AS path_tables,
        rp.path_joins || ' | ' ||
        'JOIN ' || tr.target_table || ' ON ' ||
            tr.target_table || '.' || tr.target_column || ' = ' ||
            tr.source_table || '.' || tr.source_column AS path_joins,
        rp.hop_count + 1 AS hop_count,
        rp.path_description || ' -> ' || tr.relationship_description AS path_description
    FROM relationship_paths rp
    INNER JOIN BerkaLoanRisk_Semantic.table_relationship tr
        ON tr.source_table = rp.target_table
       AND tr.is_active = 1
    WHERE rp.hop_count < 5
      AND rp.path_tables NOT LIKE '%' || tr.target_table || '%'

    UNION ALL

    -- Recursive: Backward
    SELECT
        rp.source_table,
        tr.source_table AS target_table,
        rp.path_tables || ' -> ' || tr.source_table AS path_tables,
        rp.path_joins || ' | ' ||
        'JOIN ' || tr.source_table || ' ON ' ||
            tr.source_table || '.' || tr.source_column || ' = ' ||
            tr.target_table || '.' || tr.target_column AS path_joins,
        rp.hop_count + 1 AS hop_count,
        rp.path_description || ' -> REVERSE: ' || tr.relationship_description AS path_description
    FROM relationship_paths rp
    INNER JOIN BerkaLoanRisk_Semantic.table_relationship tr
        ON tr.target_table = rp.target_table
       AND tr.is_active = 1
    WHERE rp.hop_count < 5
      AND rp.path_tables NOT LIKE '%' || tr.source_table || '%'
)
SELECT * FROM relationship_paths;

COMMENT ON VIEW BerkaLoanRisk_Semantic.v_relationship_paths IS
'Multi-hop relationship path discovery up to 5 hops with bidirectional traversal and JOIN syntax generation';
