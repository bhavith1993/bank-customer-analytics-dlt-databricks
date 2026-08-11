CREATE OR REFRESH STREAMING TABLE landing_customers_incremental
COMMENT 'Incremental ingestion from volume customers'
AS
SELECT * FROM STREAM(read_files(
  '/Volumes/dlt_bank_sql_catalog/dlt_bank_sql_schema/dlt_bank_sql_volume/customers/',
  format => 'csv',
  header => true,
  inferColumnTypes => true
));

----- ST for Accounts -------------

CREATE OR REFRESH STREAMING TABLE landing_accounts_transactions_incremental
COMMENT 'Incremental ingestion from volume accounts'
AS
SELECT * FROM STREAM(read_files(
  '/Volumes/dlt_bank_sql_catalog/dlt_bank_sql_schema/dlt_bank_sql_volume/accounts/',
  format => 'csv',
  header => true,
  inferColumnTypes => true
));