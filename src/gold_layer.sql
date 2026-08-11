CREATE OR REFRESH MATERIALIZED VIEW gold_cust_acc_trans_MV
COMMENT 'Customer Account Transactions Materialized View'
AS 
SELECT
    c.customer_id, c.name, c.dob, c.gender, c.city, c.join_date, c.status,
    c.email, c.phone_number, c.preferred_channel, c.occupation,
    c.income_range, c.risk_segment,
    c.customer_age, c.tenure_days,
    c.date_out_of_range_flag, c.transformation_date,
    a.account_id, a.account_type, a.balance, a.txn_id, a.txn_date,
    a.txn_type, a.txn_amount, a.txn_channel, a.channel_type, a.txn_direction,
    a.txn_year, a.txn_month, a.txn_dayofweek, a.acc_transformation_date
FROM silver_customer_transformed c   
JOIN silver_accounts_transactions_transformed a   
    ON c.customer_id = a.customer_id;


CREATE OR REFRESH MATERIALIZED VIEW gold_cust_acc_trans_agg
COMMENT 'Gold aggregated metrics per customer'
AS 
SELECT
    customer_id, name, gender, city, status,
    income_range, risk_segment, customer_age, tenure_days,
    COUNT(DISTINCT account_id) as account_count,
    COUNT(*) as txn_count,
    SUM(CASE WHEN txn_type = 'CREDIT' THEN txn_amount ELSE 0.0 END) as total_credits,
    SUM(CASE WHEN txn_type = 'DEBIT' THEN txn_amount ELSE 0.0 END) as total_debits,
    AVG(txn_amount) as avg_txn_amount,
    MIN(txn_date) as first_txn_date,
    MAX(txn_date) as last_txn_date,
    COUNT(DISTINCT txn_channel) as channel_used
FROM gold_cust_acc_trans_MV
GROUP BY 
    customer_id, name, gender, city, status,
    income_range, risk_segment, customer_age, tenure_days;
    









