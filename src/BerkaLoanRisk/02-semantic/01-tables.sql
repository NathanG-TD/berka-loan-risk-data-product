-- =====================================================================
-- BerkaLoanRisk Semantic Module - Table DDL
-- Database: BerkaLoanRisk_Semantic
-- Standard: Semantic Module Design Standard v2.6
-- =====================================================================

-- ---------------------------------------------------------------------
-- entity_metadata
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Semantic.entity_metadata (
    entity_metadata_id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY,
    entity_name VARCHAR(128) NOT NULL,
    entity_description VARCHAR(1000) NOT NULL,
    module_name VARCHAR(50) NOT NULL,
    database_name VARCHAR(128),
    table_name VARCHAR(128) NOT NULL,
    view_name VARCHAR(128),
    surrogate_key_column VARCHAR(128),
    natural_key_column VARCHAR(128),
    temporal_pattern VARCHAR(50),
    current_flag_column VARCHAR(128),
    deleted_flag_column VARCHAR(128),
    industry_standard VARCHAR(50),
    is_active BYTEINT NOT NULL DEFAULT 1,
    created_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6)
)
PRIMARY INDEX (entity_metadata_id);

COMMENT ON TABLE BerkaLoanRisk_Semantic.entity_metadata IS
'Entity (table) catalog - describes all tables across all modules for agent discovery';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.entity_metadata.entity_metadata_id IS 'Surrogate key for entity metadata record';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.entity_metadata.entity_name IS 'Business name of entity';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.entity_metadata.entity_description IS 'Business description of entity purpose and scope';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.entity_metadata.module_name IS 'Module where entity resides';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.entity_metadata.database_name IS 'Physical database name';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.entity_metadata.table_name IS 'Physical table name';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.entity_metadata.view_name IS 'Standard current view name';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.entity_metadata.surrogate_key_column IS 'Name of surrogate key column';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.entity_metadata.natural_key_column IS 'Name of natural business key column';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.entity_metadata.temporal_pattern IS 'BI_TEMPORAL, TYPE_2_SCD, NONE';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.entity_metadata.current_flag_column IS 'Name of current version flag column';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.entity_metadata.deleted_flag_column IS 'Name of soft delete flag column';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.entity_metadata.industry_standard IS 'Industry data model standard - FIBO, BIAN, etc.';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.entity_metadata.is_active IS '1 = entity active, 0 = deprecated';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.entity_metadata.created_at IS 'Timestamp record was created';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.entity_metadata.updated_at IS 'Timestamp record was last updated';

-- ---------------------------------------------------------------------
-- column_metadata
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Semantic.column_metadata (
    column_metadata_id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY,
    database_name VARCHAR(128) NOT NULL,
    table_name VARCHAR(128) NOT NULL,
    column_name VARCHAR(128) NOT NULL,
    business_description VARCHAR(1000),
    is_pii BYTEINT NOT NULL DEFAULT 0,
    is_sensitive BYTEINT NOT NULL DEFAULT 0,
    data_classification VARCHAR(50),
    is_required BYTEINT NOT NULL DEFAULT 1,
    data_type VARCHAR(100),
    allowed_values_json JSON,
    is_active BYTEINT NOT NULL DEFAULT 1,
    created_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6)
)
PRIMARY INDEX (column_metadata_id);

COMMENT ON TABLE BerkaLoanRisk_Semantic.column_metadata IS
'Column metadata - describes column meanings, classifications, and validation rules';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.column_metadata.column_metadata_id IS 'Surrogate key';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.column_metadata.database_name IS 'Physical database name';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.column_metadata.table_name IS 'Physical table name';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.column_metadata.column_name IS 'Physical column name';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.column_metadata.business_description IS 'Business meaning and purpose';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.column_metadata.is_pii IS '1 = contains PII, 0 = no PII';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.column_metadata.is_sensitive IS '1 = sensitive, 0 = not sensitive';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.column_metadata.data_classification IS 'PUBLIC, INTERNAL, CONFIDENTIAL, RESTRICTED';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.column_metadata.is_required IS '1 = NOT NULL, 0 = nullable';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.column_metadata.data_type IS 'Physical data type';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.column_metadata.allowed_values_json IS 'JSON array of valid values';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.column_metadata.is_active IS '1 = active, 0 = deprecated';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.column_metadata.created_at IS 'Timestamp record was created';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.column_metadata.updated_at IS 'Timestamp record was last updated';

-- ---------------------------------------------------------------------
-- naming_standard
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Semantic.naming_standard (
    naming_standard_id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY,
    standard_type VARCHAR(50) NOT NULL,
    standard_value VARCHAR(100) NOT NULL,
    meaning VARCHAR(500) NOT NULL,
    usage_guidance VARCHAR(1000),
    applies_to VARCHAR(50),
    examples VARCHAR(1000),
    is_active BYTEINT NOT NULL DEFAULT 1,
    created_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6)
)
PRIMARY INDEX (naming_standard_id);

COMMENT ON TABLE BerkaLoanRisk_Semantic.naming_standard IS
'Naming convention standards - documents naming patterns for agent interpretation';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.naming_standard.naming_standard_id IS 'Surrogate key';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.naming_standard.standard_type IS 'SUFFIX, PREFIX, PATTERN, ABBREVIATION';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.naming_standard.standard_value IS 'Naming element e.g. _H, _id, is_';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.naming_standard.meaning IS 'What this naming element means';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.naming_standard.usage_guidance IS 'How and when to apply';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.naming_standard.applies_to IS 'TABLE, COLUMN, VIEW, ALL';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.naming_standard.examples IS 'Example usage';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.naming_standard.is_active IS '1 = currently used, 0 = deprecated';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.naming_standard.created_at IS 'Timestamp record was created';

-- ---------------------------------------------------------------------
-- data_product_map (Module Discovery)
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Semantic.data_product_map (
    module_id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY,
    module_name VARCHAR(50) NOT NULL,
    module_description VARCHAR(1000),
    module_purpose VARCHAR(500),
    database_name VARCHAR(128) NOT NULL,
    naming_pattern VARCHAR(20),
    table_prefix VARCHAR(10),
    primary_tables VARCHAR(500),
    primary_views VARCHAR(500),
    module_version VARCHAR(20),
    deployment_status VARCHAR(20),
    deployed_dts TIMESTAMP(6) WITH TIME ZONE,
    is_active BYTEINT NOT NULL DEFAULT 1,
    created_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6)
)
PRIMARY INDEX (module_id);

COMMENT ON TABLE BerkaLoanRisk_Semantic.data_product_map IS
'Module registry - agents discover deployed modules and their physical locations';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.data_product_map.module_id IS 'Surrogate key';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.data_product_map.module_name IS 'Domain, Semantic, Memory, Observability, Search, Prediction';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.data_product_map.module_description IS 'Module purpose and scope';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.data_product_map.module_purpose IS 'Concise statement of module purpose';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.data_product_map.database_name IS 'Physical database name where module is deployed';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.data_product_map.naming_pattern IS 'SEPARATE_DB or SINGLE_DB_PREFIX';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.data_product_map.table_prefix IS 'Prefix when using SINGLE_DB_PREFIX';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.data_product_map.primary_tables IS 'Comma-separated key tables';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.data_product_map.primary_views IS 'Comma-separated key views';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.data_product_map.module_version IS 'Semantic module version e.g. 1.0.0';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.data_product_map.deployment_status IS 'DEPLOYED, PLANNED, DEPRECATED';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.data_product_map.deployed_dts IS 'Deployment timestamp';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.data_product_map.is_active IS '1 = active, 0 = deprecated';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.data_product_map.created_at IS 'Timestamp record was created';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.data_product_map.updated_at IS 'Timestamp record was last updated';

-- ---------------------------------------------------------------------
-- table_relationship
-- ---------------------------------------------------------------------
CREATE TABLE BerkaLoanRisk_Semantic.table_relationship (
    relationship_id INTEGER NOT NULL GENERATED ALWAYS AS IDENTITY,
    relationship_name VARCHAR(128) NOT NULL,
    relationship_description VARCHAR(1000),
    source_database VARCHAR(128),
    source_table VARCHAR(100) NOT NULL,
    source_column VARCHAR(128) NOT NULL,
    target_database VARCHAR(128),
    target_table VARCHAR(100) NOT NULL,
    target_column VARCHAR(128) NOT NULL,
    relationship_type VARCHAR(50) NOT NULL,
    cardinality VARCHAR(20),
    relationship_meaning VARCHAR(500),
    is_mandatory BYTEINT NOT NULL DEFAULT 0,
    is_active BYTEINT NOT NULL DEFAULT 1,
    created_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP(6)
)
PRIMARY INDEX (relationship_id);

COMMENT ON TABLE BerkaLoanRisk_Semantic.table_relationship IS
'Table-level relationship metadata - describes how tables join for correct SQL generation';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.table_relationship.relationship_id IS 'Surrogate key';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.table_relationship.relationship_name IS 'Descriptive relationship name';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.table_relationship.relationship_description IS 'Business description of relationship';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.table_relationship.source_database IS 'Source database';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.table_relationship.source_table IS 'Source table - holds the FK';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.table_relationship.source_column IS 'FK column name';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.table_relationship.target_database IS 'Target database';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.table_relationship.target_table IS 'Target table - referenced table';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.table_relationship.target_column IS 'PK column being referenced';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.table_relationship.relationship_type IS 'FOREIGN_KEY, HIERARCHY, ASSOCIATIVE';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.table_relationship.cardinality IS '1:1, 1:M, M:1, M:M';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.table_relationship.relationship_meaning IS 'Business meaning';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.table_relationship.is_mandatory IS '1 = FK NOT NULL, 0 = nullable';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.table_relationship.is_active IS '1 = active, 0 = deprecated';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.table_relationship.created_at IS 'Timestamp record was created';
COMMENT ON COLUMN BerkaLoanRisk_Semantic.table_relationship.updated_at IS 'Timestamp record was last updated';
