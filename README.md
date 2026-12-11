# TrendPulse: What's Actually Trending Right Now

Masai Mini Project exploring daily trending video snapshots across three countries (`US`, `GB`, and `IN`).

## Synthetic Dataset Disclaimer

The CSV files used across this repository (`USvideos.csv`, `GBvideos.csv`, `INvideos.csv`, and `categories.csv`) are **synthetic data** generated with a fixed random seed (`42`) and modelled on the public *Trending YouTube Video Statistics* dataset. They do **not** represent real YouTube data, real channels, or real videos. All metrics and findings apply strictly to this synthetic dataset.

None of the CSV files exceed 100 MB (each country file is ~4.5 MB), so all columns were kept intact without trimming.

## Modules

- [python_foundations/](python_foundations/) - Core Python loading, type conversion, data structures, scope, loops, and rule-based classification (`python_foundations.ipynb`).
- [numpy_pandas/](numpy_pandas/) - Vectorized NumPy engagement scoring, broadcasting, DataFrame cleaning, category joins, aggregations, and lifespan analysis (`numpy_pandas.ipynb`).
- [visualization_eda/](visualization_eda/) - Matplotlib, Seaborn, and Plotly charts, distribution/outlier checks, correlation heatmap, funnel, retention, cohorts, and content strategy briefing (`visualization_eda.ipynb`).
- [sql_spreadsheet/](sql_spreadsheet/) - Normalized relational CSVs, SQLite schema and 10 SQL queries (`schema_and_queries.sql`), formula-driven Excel workbook (`trendpulse_summary.xlsx`), and SQL-vs-Excel cross-check (`build_and_verify.ipynb`).

Each module is self-contained and reads only from its own `data/` folder. All random operations use `SEED = 42`.
