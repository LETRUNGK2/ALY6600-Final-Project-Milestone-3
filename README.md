
# MetroEats - Final Project Milestone 3

## Project Overview

This project is part of the ALY6600 Data Warehouse course
at Northeastern University.

The purpose of this project is to transform the original
MetroEats dataset into a dimensional model using dbt
and Google BigQuery.

## Project Structure

- models/staging: 5 staging views
- models/intermediate: 2 transformation views
- models/marts: 6 dimension tables and 2 fact tables
- snapshots: 1 SCD Type 2 customer snapshot
- tests: Custom SQL tests
- analyses: 3 analytical queries with window functions

## Data Quality Improvements

- Removed 2 suspected duplicate order lines.
- Identified and flagged 62 abnormal quantity records.
- Standardized categorical values.
- Preserved missing discount and tip values.
- Flagged restaurant-item relationship inconsistencies.
- Separated recorded and adjusted revenue.
- Separated order-level and item-level measures.

## Execution Results

| Component | Passed | Errors |
|---|---:|---:|
| dbt snapshot | 1 | 0 |
| dbt run | 15 | 0 |
| dbt test | 60 | 0 |

## Final Validation

| Metric | Result |
|---|---:|
| Order lines | 5,009 |
| Total orders | 2,600 |
| Delivered orders | 2,303 |
| Delivered gross revenue | $161,084.47 |
| Adjusted delivered revenue | $86,168.20 |
| Adjusted Salads revenue | $9,998.45 |

## How to Run

Requirements:
- Python 3.12.10
- dbt Core 1.12.7
- dbt BigQuery adapter 1.12.4
- Google BigQuery access
- A configured dbt profile

Run the following commands in order:

1. dbt debug
2. dbt run --select path:models/staging
3. dbt snapshot
4. dbt run
5. dbt test
6. dbt docs generate
7. dbt docs serve

## Limitations

Abnormal quantities and exact duplicates are treated
according to documented data quality assumptions.
The original source tables remain unchanged.

The customer snapshot tracks changes from the first
observation date. Earlier customer history is not verified.

The dataset covers January 1, 2024 to February 4, 2025.
February 2025 is an incomplete reporting month.
