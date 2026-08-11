CREATE OR REFRESH STREAMING TABLE bronze_customer_ingestion_cleaned
(
    constraint valid_customer_id expect (customer_id is not null) on violation fail update,
    constraint valid_name expect (name is not null) on violation drop row,
    constraint valid_dob expect (dob is not null) on violation drop row,
    constraint valid_city expect (city is not null) on violation drop row,
    constraint valid_join_date expect (join_date is not null) on violation drop row,
    constraint valid_email expect (email is not null and email RLIKE '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$') on violation drop row,
    constraint valid_phone expect (phone_number is not null) on violation drop row,
    constraint valid_channel expect (preferred_channel is not null) on violation drop row,
    constraint valid_occupation expect (occupation is not null) on violation drop row,
    constraint valid_income_range expect (income_range is not null) on violation drop row,
    constraint valid_risk_segment expect (risk_segment is not null) on violation drop row,
    constraint valid_gender expect (gender is not null) ,
    constraint valid_status expect (status is not null)  
)
comment 'cleaned customers data'
tblproperties('quality'='bronze')
as select
 cast(customer_id as bigint) as customer_id,
 upper(name) as name,
 case when upper(gender) = 'M' then 'MALE'
      when upper(gender) = 'F' then 'FEMALE'
      else 'UNKNOWN' end as gender,
 cast(dob as date) as dob,
 cast(city as string) as city,
 cast(join_date as timestamp) as join_date,
 cast(email as string) as email,
 cast(phone_number as string) as phone_number,
 cast(preferred_channel as string) as preferred_channel,
 case when status is null or trim(status)='' then 'UNKNOWN' ELSE UPPER(status) end as status,
 cast(occupation as string) as occupation,
 cast(income_range as string) as income_range,
 cast(risk_segment as string) as risk_segment
 from stream(landing_customers_incremental) where regexp_replace(trim(phone_number), '[^0-9\\+]', '') rlike '^\\+44\\d{10}$'
;


--------------------- DATA CLEANING - ACCOUNTS - TRANSACTIONS ----------------------------

CREATE OR REFRESH STREAMING TABLE bronze_accounts_transaction_ingestion_cleaned
(
    CONSTRAINT valid_account_id EXPECT (account_id is not null) ON VIOLATION FAIL UPDATE,
    CONSTRAINT valid_customer_id EXPECT (customer_id is not null) ON VIOLATION DROP ROW,
    CONSTRAINT valid_account_type EXPECT (upper(account_type) IN ('LOAN', 'SAVING', 'CURRENT')) ON VIOLATION DROP ROW,
    CONSTRAINT valid_balance EXPECT (balance is not null) ON VIOLATION DROP ROW,
    CONSTRAINT valid_txn_id EXPECT (txn_id IS NOT NULL) ON VIOLATION DROP ROW,
    CONSTRAINT valid_txn_date EXPECT (txn_date IS NOT NULL) ON VIOLATION DROP ROW,
    CONSTRAINT valid_type EXPECT (txn_type IS NOT NULL) ON VIOLATION DROP ROW,
    CONSTRAINT valid_amount EXPECT (txn_amount IS NOT NULL) ON VIOLATION DROP ROW,
    CONSTRAINT valid_txn_channel EXPECT (txn_channel IS NOT NULL) ON VIOLATION DROP ROW
)
COMMENT 'cleaned accounts-transactions data'
TBLPROPERTIES('quality'='bronze')
AS
SELECT
    cast(account_id as bigint) as account_id,
    cast(customer_id as bigint) as customer_id,
    upper(account_type) as account_type,
    cast(balance as decimal(10,2)) as balance,
    cast(txn_id as bigint) as txn_id,
    cast(txn_date as timestamp) as txn_date,
    case when upper(txn_type) IN ('DEBITT', 'DEBIT') then 'DEBIT'
         when upper(txn_type) IN ('CREDIT', 'CREDIIT') then 'CREDIT'
         else 'UNKNOWN' end as txn_type,
    cast(txn_amount as double) as txn_amount,
    upper(txn_channel) as txn_channel 

FROM STREAM(landing_accounts_transactions_incremental);
