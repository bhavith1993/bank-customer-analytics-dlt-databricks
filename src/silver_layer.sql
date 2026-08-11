CREATE OR REFRESH STREAMING TABLE silver_customer_transformed
comment 'Transformed Data'
as 
select
c.*,
floor(months_between(current_date(), dob)/12) as customer_age,
datediff(current_date(), join_date) as tenure_days,
(dob < date '1900-01-01' ) OR (dob > current_date()) as date_out_of_range_flag,
current_timestamp() as transformation_date
from stream (bronze_customer_ingestion_cleaned) c;
--------scd 1

CREATE OR REFRESH STREAMING TABLE silver_customer_transformed_scd1;

CREATE FLOW silver_customer_transformed_scd1_flow AS AUTO CDC INTO silver_customer_transformed_scd1
FROM STREAM(silver_customer_transformed)
KEYS (customer_id)
SEQUENCE BY transformation_date
COLUMNS * EXCEPT (transformation_date)
STORED AS SCD TYPE 1;

--- view

create or refresh live view silver_customer_transformed_view
as
select * from live.silver_customer_transformed;

-------- ACCOUNTS & TRANSACTIONS --------------

CREATE OR REFRESH STREAMING TABLE silver_accounts_transactions_transformed
comment 'Transformed Data'
as
select
a.*,
case when upper(txn_channel) in ('ATM', 'BRANCH') then 'PHYSICAL' else 'DIGITAL' end as channel_type,
case when upper(txn_type) = 'CREDIT' then 'IN' else 'OUT' end as txn_direction,
year(txn_date) as txn_year,
month(txn_date) as txn_month,
dayofweek(txn_date) as txn_dayofweek,
current_timestamp() as acc_transformation_date
from 
stream(bronze_accounts_transaction_ingestion_cleaned) a ;

--- scd 2

CREATE OR REFRESH STREAMING TABLE silver_accounts_transactions_transformed_scd2;

CREATE FLOW silver_accounts_transactions_transformed_scd2_flow
AS AUTO CDC INTO silver_accounts_transactions_transformed_scd2
FROM STREAM(silver_accounts_transactions_transformed)
KEYS (txn_id)
SEQUENCE BY acc_transformation_date
COLUMNS * EXCEPT (acc_transformation_date)
STORED AS SCD TYPE 2;

--- view 

create or refresh live view silver_accounts_transactions_transformed_view
as 
select * from live.silver_accounts_transactions_transformed;

