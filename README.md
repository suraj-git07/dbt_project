# DBT Project - Retail Analytics Data Pipeline

A production-ready DBT (Data Build Tool) project implementing end-to-end data transformation pipelines using **Databricks** as the data warehouse. This project demonstrates best practices in modern data engineering with a **Medallion Architecture** (Bronze, Silver, Gold layers).

## 📋 Project Overview

This project showcases a complete retail analytics data pipeline with:
- **Bronze Layer**: Raw data ingestion from CSV sources (6 dimension/fact tables)
- **Silver Layer**: Cleaned, enriched, and business-logic-applied transformations
- **Gold Layer**: Business-ready aggregated datasets optimized for analytics
- **SCD Type 2 Snapshots**: Historical data tracking with temporal validity
- **Comprehensive Testing**: Data quality validation (generic + custom tests)
- **Reusable Macros**: Custom SQL functions and schema generation logic
- **Jinja Templating**: Advanced SQL generation and dynamic queries

### Key Technologies
- **DBT Core** v1.11.2 - Data transformation framework
- **Databricks** - Cloud data platform
- **Python** 3.13 - Orchestration and automation
- **SQL** - Data modeling and transformations

## 🏗️ Project Structure

```
DBT/
├── data/                          # Source CSV files (retail data)
│   ├── dim_customer.csv          # Customer dimension (demographics)
│   ├── dim_date.csv              # Date dimension (calendar attributes)
│   ├── dim_product.csv           # Product master data
│   ├── dim_store.csv             # Store locations
│   ├── fact_returns.csv          # Return transactions
│   └── fact_sales.csv            # Sales transactions
│
├── surajdbtlearning/             # DBT project root
│   ├── analyses/                 # Ad-hoc queries & Jinja examples
│   │   ├── jinja_1.sql
│   │   ├── jinja_2.sql
│   │   ├── jinja_3.sql
│   │   ├── query_macro.sql
│   │   └── target_variables.sql
│   │
│   ├── macros/                   # Reusable SQL macros
│   │   ├── generate_schema.sql  # Custom schema naming logic
│   │   └── multiply.sql         # Example utility macro
│   │
│   ├── models/                   # Data transformation models
│   │   ├── bronze/              # Raw data layer (6 models)
│   │   │   ├── bronze_customer.sql
│   │   │   ├── bronze_date.sql
│   │   │   ├── bronze_product.sql
│   │   │   ├── bronze_store.sql
│   │   │   ├── bronze_sales.sql
│   │   │   ├── bronze_returns.sql
│   │   │   └── properties.yml   # Tests & documentation
│   │   │
│   │   ├── silver/              # Transformed data layer
│   │   │   └── silver_salesinfo.sql  # Enriched sales data
│   │   │
│   │   ├── gold/                # Business analytics layer
│   │   │   └── source_gold_items.sql  # Aggregated metrics
│   │   │
│   │   └── source/              # Source definitions
│   │       └── sources.yml      # External source configuration
│   │
│   ├── seeds/                    # Static reference data
│   │   └── mapping.csv          # Lookup tables
│   │
│   ├── snapshots/                # SCD Type 2 implementations
│   │   └── gold_items.yml       # Historical tracking config
│   │
│   ├── tests/                    # Data quality tests
│   │   ├── non_negative_test.sql
│   │   └── generic/
│   │       └── generic_non_negative.sql
│   │
│   ├── dbt_project.yml          # DBT project configuration
│   └── profiles.example.yml     # Connection template (no secrets)
│
├── main.py                       # Python orchestration script
├── pyproject.toml               # Python dependencies
├── .gitignore                   # Git exclusions
└── README.md                    # This file
```

## 🚀 Getting Started

### Prerequisites

- **Python 3.13+** 
- **Databricks Workspace** with SQL Warehouse
- **Git** 
- **Databricks Personal Access Token**

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/YOUR_USERNAME/dbt-retail-analytics.git
   cd DBT
   ```

2. **Set up Python virtual environment**
   ```bash
   # Create virtual environment
   python -m venv .venv
   
   # Activate (Windows)
   .venv\Scripts\activate
   
   # Activate (macOS/Linux)
   source .venv/bin/activate
   ```

3. **Install dependencies**
   ```bash
   pip install -e .
   ```
   
   **Installs:**
   - `dbt-core>=1.11.2`
   - `dbt-databricks>=1.11.4`

4. **Configure DBT Profile**
   
   ```bash
   cd surajdbtlearning
   copy profiles.example.yml profiles.yml
   ```
   
   **Edit `profiles.yml`:**
   ```yaml
   surajdbtlearning:
     target: dev
     outputs:
       dev:
         type: databricks
         catalog: dbt_learn_dev
         host: dbc-xxxxx-xxxx.cloud.databricks.com
         http_path: /sql/1.0/warehouses/xxxxx
         schema: default
         threads: 1
         token: "{{ env_var('DBT_DATABRICKS_TOKEN') }}"  # Use env var
   ```

   **🔒 Set environment variable (Windows):**
   ```powershell
   $env:DBT_DATABRICKS_TOKEN="your_token_here"
   ```

5. **Install DBT packages**
   ```bash
   dbt deps
   ```

6. **Verify setup**
   ```bash
   dbt debug
   ```

## 🔄 Data Pipeline Architecture

### Medallion Architecture Implementation

```
┌─────────────┐      ┌─────────────┐      ┌─────────────┐
│   BRONZE    │ ───▶ │   SILVER    │ ───▶ │    GOLD     │
│  Raw Data   │      │ Transformed │      │  Analytics  │
└─────────────┘      └─────────────┘      └─────────────┘
      │                                            │
      │                                            ▼
      │                                    ┌─────────────┐
      └───────────────────────────────────▶│  SNAPSHOTS  │
                                           │  (SCD Type 2)│
                                           └─────────────┘
```

### 1. **Bronze Layer** (Raw Data Ingestion)
```bash
dbt run --select bronze.*
```

**Purpose:** Ingest raw data from source systems with minimal transformation

| Model | Description | Source | Records |
|-------|-------------|--------|---------|
| `bronze_customer` | Customer demographics | `dim_customer.csv` | ~10K |
| `bronze_date` | Calendar dimension | `dim_date.csv` | ~3.6K |
| `bronze_product` | Product catalog | `dim_product.csv` | ~1.5K |
| `bronze_store` | Store locations | `dim_store.csv` | ~500 |
| `bronze_sales` | Sales transactions | `fact_sales.csv` | ~100K |
| `bronze_returns` | Return transactions | `fact_returns.csv` | ~5K |

**Characteristics:**
- ✅ Materialized as **tables** in `bronze` schema
- ✅ 1:1 mapping with source data
- ✅ No business logic applied
- ✅ Timestamp columns preserved

### 2. **Silver Layer** (Data Transformation)
```bash
dbt run --select silver.*
```

**Purpose:** Apply business logic, joins, and data cleansing

**Models:**
- **`silver_salesinfo`**: Enriched sales data
  - Joins sales with customer, product, date, and store dimensions
  - Applies business rules and data quality filters
  - Denormalized for analytical queries
  - Materialized as **table** in `silver` schema

**Transformations:**
- ✅ Dimension lookups (star schema flattening)
- ✅ Data type conversions
- ✅ NULL handling
- ✅ Business logic (calculations, derivations)

### 3. **Gold Layer** (Business Analytics)
```bash
dbt run --select gold.*
```

**Purpose:** Business-ready aggregated datasets for BI tools

**Models:**
- **`source_gold_items`**: Aggregated business metrics
  - Product performance analytics
  - Sales aggregations by store/time period
  - Ready for Tableau/Power BI consumption
  - Optimized query performance
  - Materialized as **table** in `gold` schema

**Features:**
- ✅ Pre-aggregated metrics
- ✅ Business-friendly column names
- ✅ Optimized indexes
- ✅ BI tool compatible

### 4. **Snapshots** (Historical Tracking)
```bash
dbt snapshot
```

**Purpose:** Implement Slowly Changing Dimension (SCD Type 2)

- **`gold_items`**: Tracks historical changes in gold layer
  - **Strategy**: Timestamp-based
  - **Columns Added**: `dbt_valid_from`, `dbt_valid_to`, `dbt_updated_at`, `dbt_scd_id`
  - **Use Case**: Time-travel queries, trend analysis

## 🧪 Data Quality Testing

### Test Coverage

```bash
# All tests
dbt test

# By test type
dbt test --select test_type:generic      # Schema tests
dbt test --select test_type:singular     # Custom SQL tests

# By layer
dbt test --select bronze.*
```

### Generic Tests (Schema Tests)

Defined in `models/bronze/properties.yml`:

```yaml
- unique: [customer_id]           # Primary key uniqueness
- not_null: [customer_id, name]   # Required fields
- relationships:                  # Referential integrity
    to: ref('bronze_store')
    field: store_id
- accepted_values:                # Domain validation
    values: ['Active', 'Inactive']
```

### Custom Generic Tests

**`generic_non_negative`** - Reusable test for numeric validation
```sql
-- tests/generic/generic_non_negative.sql
{% test generic_non_negative(model, column_name) %}
    SELECT *
    FROM {{ model }}
    WHERE {{ column_name }} < 0
{% endtest %}
```

**Usage in models:**
```yaml
columns:
  - name: quantity
    tests:
      - generic_non_negative
```

### Singular Tests

**`non_negative_test.sql`** - Custom SQL validation
```sql
-- Ensures sales amounts are never negative
SELECT *
FROM {{ ref('bronze_sales') }}
WHERE sale_amount < 0
```

### Test Results Interpretation

```bash
# Example output
Completed successfully

Done. PASS=15 WARN=0 ERROR=0 SKIP=0 TOTAL=15
```


Contributions welcome! Please:

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Make changes and test (`dbt test`)
4. Commit (`git commit -m 'Add amazing feature'`)
5. Push (`git push origin feature/amazing-feature`)
6. Open Pull Request

## 📄 License

This project is available for educational purposes.

## 👤 Author

**Suraj Mishra**

---