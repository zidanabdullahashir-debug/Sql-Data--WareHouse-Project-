# Sql-Data--WareHouse-Project-
Welcome To The **Data Warehouse and analytics Project** repository!
This Project demonstrates a comprehensive data warehousing and analytics solution, from building a data warehouse to generating actionable insights.Designed as a portfolio Project highlights industry best practices in data engineering and analytics

🔄 How It Works
Layer	What it does
🥉 Bronze	Loads raw CSV data from CRM and ERP as-is into SQL Server
🥈 Silver	Cleans, standardizes, and normalizes the data
🥇 Gold	Business-ready star schema (views) for reporting


# 🏗️ SQL Data Warehouse Project

A modern data warehouse built in **SQL Server** using the **Medallion Architecture** (Bronze → Silver → Gold). It consolidates sales data from two source systems (CRM and ERP) into a clean star schema ready for analytics.

## 🏛️ Data Architecture

The project follows the **Medallion Architecture** with three layers:

<img width="1826" height="1110" alt="image" src="https://github.com/user-attachments/assets/8d944cf9-4297-45bd-b533-6a8192c392d3" />




| Layer | Object type | Load | Transformations | Data model |
|-------|-------------|------|-----------------|------------|
| **Bronze** | Tables | Batch, full load (truncate & insert) | None | As-is |
| **Silver** | Tables | Batch, full load (truncate & insert) | Cleaning, standardization, normalization, derived columns, enrichment | As-is |
| **Gold** | Views | No load | Data integration, aggregations, business logic | Star schema |

**Gold layer models:**
- `gold.dim_customers`
- `gold.dim_products`
- `gold.fact_sales`

## 📂 Repository Structure

```
├── datasets/    # Source CSVs (CRM and ERP)
├── scripts/     # SQL: init, bronze, silver, gold
├── tests/       # Data quality checks (silver and gold)
└── docs/        # Architecture, data model, data catalog, naming conventions
```

## 🚀 Getting Started

1. Install **SQL Server Express** and **SSMS**
2. Run `scripts/init_database.sql` to create the `DataWarehouse` database and schemas
3. Run the Bronze scripts (`ddl_bronze.sql`, then `proc_load_bronze.sql`) and run `EXEC bronze.load_bronze;`
4. Run the Silver scripts (`ddl_silver.sql`, then `proc_load_silver.sql`) and run `EXEC silver.load_silver;`
5. Run `scripts/gold/ddl_gold.sql` to create the star schema views
6. Validate with the scripts in `tests/`

> ⚠️ `init_database.sql` drops and recreates the `DataWarehouse` database. Use with care.

## 🧰 Skills Demonstrated

SQL Development · ETL Pipelines · Data Modeling · Data Quality Testing · Data Architecture

## 👤 Author

**Zidan Abdulla Hashir**[Data Warehouse project Draw IO.drawio](https://github.com/user-attachments/files/36091520/Data.Warehouse.project.Draw.IO.drawio)


## 🙏 Credits

Built following Baraa Khatib Salkini's SQL data warehouse course.

## 📄 License

Licensed under the [MIT License](LICENSE).
