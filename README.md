# Bank Customer Analytics Pipeline (Databricks DLT)

A declarative Lakeflow Delta Live Tables (DLT) pipeline that ingests banking
customer, account, and transaction data through a medallion architecture. The
pipeline processes only new or changed records, enforces data quality with DLT
expectations, and refreshes a BI dashboard through an orchestrated Databricks
Job.

## Overview

This project demonstrates a production-style incremental ETL pipeline on
Databricks. Rather than reloading everything on each run, it uses streaming
tables and declarative `apply_changes` logic to process only what changed,
keeping the pipeline idempotent, reliable, and scalable.

Key ideas demonstrated:

- Incremental ingestion using streaming tables (no full reloads)
- Medallion architecture (Bronze, Silver, Gold) across 12 Delta tables
- Data quality enforcement with DLT expectations and quarantine handling
- Slowly changing dimensions (SCD Type 1) for current-state customer data
- Orchestration with Databricks Workflows chaining pipeline to dashboard refresh
- Source control and CI/CD readiness via Databricks Asset Bundle (YAML)

## Architecture

```
Azure SQL
   |
   v
Landing (incremental)  -->  Bronze (cleaned)  -->  Silver (DQ + SCD)  -->  Gold (agg / MV)  -->  BI Dashboard
```

![Pipeline DAG](docs/pipeline_dag.png)

## ETL Layers

| Layer  | Purpose                                       | Key tables |
|--------|-----------------------------------------------|------------|
| Bronze | Incremental ingestion and cleaning of raw data | `bronze_customer_ingestion_cleaned`, `bronze_accounts_transaction_ingestion_cleaned` |
| Silver | Data quality expectations, quarantine, transformations, SCD | `silver_customer_transformed`, `silver_accounts_transactions_transformed`, `silver_customer_transformed_scd1` |
| Gold   | Cross-entity joins and business aggregations   | `gold_cust_acc_trans_mv`, `gold_cust_acc_trans_agg` |

The pipeline produces 12 Delta tables in total. Data quality is tracked per run
through DLT expectations, with constraints enforced at the Silver layer and
records that fail validation routed for quarantine review.

Source SQL:

- [`src/01_bronze_customer_ingestion.sql`](src/01_bronze_customer_ingestion.sql)
- [`src/02_bronze_accounts_transaction_ingestion.sql`](src/02_bronze_accounts_transaction_ingestion.sql)
- [`src/03_silver_transformations.sql`](src/03_silver_transformations.sql)
- [`src/04_gold_aggregations.sql`](src/04_gold_aggregations.sql)

## Orchestration

A Databricks Job (`dlt_bank_sql_jobs`) chains two tasks so the dashboard always
reflects the latest pipeline output:

```
dlt_bank_sql_pipeline (DLT)  -->  dlt_bank_sql_dashboard (refresh)
```

![Job workflow](docs/job_workflow.png)

Job definition: [`jobs/dlt_bank_sql_jobs.json`](jobs/dlt_bank_sql_jobs.json)

## BI Layer

The Gold tables power the Bank Customer Analytics Dashboard, surfacing total
customers, total transactions, credits and debits, transaction volume by status,
top customers by net amount, and a per-customer metrics summary.

![Dashboard](docs/dashboard.png)

Dashboard definition: [`dashboard/`](dashboard/)

## Pipeline Configuration

The pipeline is defined declaratively for source control and CI/CD using
Databricks Asset Bundle format:

[`pipeline/dlt_sql_bank_pipeline.yml`](pipeline/dlt_sql_bank_pipeline.yml)

Highlights: serverless compute, Photon enabled, triggered (non-continuous)
execution, Unity Catalog target.

## Repository Structure

```
.
├── src/                  DLT SQL source files (Bronze, Silver, Gold)
├── pipeline/             Pipeline definition (DAB YAML)
├── jobs/                 Databricks Job / Workflow definition
├── dashboard/            Dashboard definition
├── docs/                 Architecture and run screenshots
├── README.md
└── LICENSE
```

## Tech Stack

Databricks · Delta Live Tables (Lakeflow) · Unity Catalog · Spark SQL ·
Delta Lake · Databricks Workflows · Databricks Asset Bundles

## Key Concepts

- Incremental loading with streaming tables (no full reloads)
- Delta Lake `apply_changes` for upserts and SCD handling
- DLT expectations for data quality and quarantine
- Idempotent, re-runnable pipeline design
- Medallion architecture end to end
- Orchestration with automated BI refresh and monitoring

## Notes

This is a portfolio project built to demonstrate incremental ETL patterns on
Databricks. Table and column values use synthetic data.
