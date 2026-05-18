-- BerkaLoanRisk - Cross-database GRANTs for views referencing other modules
-- Run AFTER 01-create-databases.sql, BEFORE deploying any module SQL

-- Semantic views reference Domain tables
GRANT SELECT ON BerkaLoanRisk_Domain TO BerkaLoanRisk_Semantic WITH GRANT OPTION;

-- Domain Loan_Enriched joins Account/Disposition/Client (all within Domain - no cross-db grant needed)

-- Observability data_lineage references Domain (for lineage entries) and lineage_graph view reads DBC
GRANT SELECT ON BerkaLoanRisk_Domain TO BerkaLoanRisk_Observability WITH GRANT OPTION;

-- Observability semantic views (lineage_graph) live in Semantic database
GRANT SELECT ON BerkaLoanRisk_Observability TO BerkaLoanRisk_Semantic WITH GRANT OPTION;

-- Memory documentation tables are sometimes joined to from Semantic for documentation queries
GRANT SELECT ON BerkaLoanRisk_Memory TO BerkaLoanRisk_Semantic WITH GRANT OPTION;
