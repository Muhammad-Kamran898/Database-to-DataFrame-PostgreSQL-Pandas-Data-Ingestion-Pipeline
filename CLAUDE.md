# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Database to DataFrame pipeline project - teaches PostgreSQL to Pandas DataFrame data ingestion using three progressively modern approaches.

## Prerequisites

1. Install PostgreSQL (latest) + pgAdmin 4
2. Run `sql/setup.sql` in pgAdmin to create database and tables
3. Install dependencies: `pip install -e .`

## Running

```bash
# Run the main script
python main.py

# Start Jupyter notebook
jupyter notebook notebooks/database_to_dataframe.ipynb
```

## Project Structure

- `sql/setup.sql` - PostgreSQL setup script (database, tables, sample data)
- `db_utils/` - Database connection utilities for three approaches:
  - psycopg2 (legacy) + SQLAlchemy
  - psycopg (v3) + SQLAlchemy
  - ADBC Driver (fastest)
- `notebooks/database_to_dataframe.ipynb` - Comprehensive Jupyter notebook with all examples

## Database Configuration

Update connection settings in `db_utils/__init__.py` DEFAULT_CONFIG or pass custom config:
```python
DB_CONFIG = {
    "host": "localhost",
    "port": 5432,
    "database": "data_pipeline",
    "user": "postgres",
    "password": "postgres",
}
```

## Development

- Python version: 3.11.14
- Dependencies: pandas, psycopg2, psycopg3, SQLAlchemy, ADBC driver, pyarrow