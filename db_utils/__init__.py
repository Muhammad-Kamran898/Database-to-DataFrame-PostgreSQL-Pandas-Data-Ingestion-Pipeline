"""
Database utilities for connecting to PostgreSQL using three approaches:
1. psycopg2 (legacy) + SQLAlchemy
2. psycopg3 (modern) + SQLAlchemy
3. ADBC Driver (fastest)
"""

from typing import Optional, Any
import pandas as pd
from sqlalchemy import create_engine, Engine, MetaData, Table
from sqlalchemy.engine import Connection
from sqlalchemy.orm import Session

# =============================================================================
# CONNECTION CONFIGURATION
# =============================================================================

# Default connection parameters - modify these for your setup
DEFAULT_CONFIG = {
    "host": "localhost",
    "port": 5432,
    "database": "data_pipeline",
    "user": "postgres",
    "password": "KAmr38$*",  # Change this to your password
}


def get_connection_string(
    config: Optional[dict] = None,
    driver: str = "postgresql",
) -> str:
    """
    Generate a SQLAlchemy connection string for PostgreSQL.

    Args:
        config: Connection configuration dictionary
        driver: Driver name (postgresql, postgresql+psycopg2, postgresql+psycopg)

    Returns:
        SQLAlchemy connection string
    """
    cfg = config or DEFAULT_CONFIG
    return (
        f"{driver}://{cfg['user']}:{cfg['password']}"
        f"@{cfg['host']}:{cfg['port']}/{cfg['database']}"
    )


# =============================================================================
# APPROACH 1: PSYCOPG2 (LEGACY) + SQLALCHEMY
# =============================================================================

def create_psycopg2_engine(config: Optional[dict] = None) -> Engine:
    """
    Create a SQLAlchemy engine using psycopg2 (legacy driver).

    Args:
        config: Connection configuration dictionary

    Returns:
        SQLAlchemy Engine instance
    """
    conn_string = get_connection_string(config, "postgresql+psycopg2")
    return create_engine(conn_string, pool_pre_ping=True)


def read_sql_psycopg2(
    query: str,
    config: Optional[dict] = None,
    **kwargs
) -> pd.DataFrame:
    """
    Read SQL query into DataFrame using psycopg2.

    Args:
        query: SQL query string
        config: Connection configuration dictionary
        **kwargs: Additional arguments passed to pd.read_sql

    Returns:
        DataFrame containing query results
    """
    engine = create_psycopg2_engine(config)
    return pd.read_sql(query, engine, **kwargs)


# =============================================================================
# APPROACH 2: PSYCOPG3 (MODERN) + SQLALCHEMY
# =============================================================================

def create_psycopg3_engine(config: Optional[dict] = None) -> Engine:
    """
    Create a SQLAlchemy engine using psycopg (v3).

    Args:
        config: Connection configuration dictionary

    Returns:
        SQLAlchemy Engine instance
    """
    conn_string = get_connection_string(config, "postgresql+psycopg")
    return create_engine(conn_string, pool_pre_ping=True, poolclass=None)


def read_sql_psycopg3(
    query: str,
    config: Optional[dict] = None,
    **kwargs
) -> pd.DataFrame:
    """
    Read SQL query into DataFrame using psycopg3.

    Args:
        query: SQL query string
        config: Connection configuration dictionary
        **kwargs: Additional arguments passed to pd.read_sql

    Returns:
        DataFrame containing query results
    """
    engine = create_psycopg3_engine(config)
    return pd.read_sql(query, engine, **kwargs)


# =============================================================================
# APPROACH 3: ADBC DRIVER (FASTEST)
# =============================================================================

def create_adbc_engine(config: Optional[dict] = None) -> Engine:
    """
    Create a SQLAlchemy engine using ADBC driver.

    Args:
        config: Connection configuration dictionary

    Returns:
        SQLAlchemy Engine instance
    """
    cfg = config or DEFAULT_CONFIG
    # ADBC uses a different connection string format
    conn_string = (
        f"postgresql+adbc://{cfg['user']}:{cfg['password']}"
        f"@{cfg['host']}:{cfg['port']}/{cfg['database']}"
    )
    return create_engine(conn_string)


def read_sql_adbc(
    query: str,
    config: Optional[dict] = None,
    **kwargs
) -> pd.DataFrame:
    """
    Read SQL query into DataFrame using ADBC driver.

    Args:
        query: SQL query string
        config: Connection configuration dictionary
        **kwargs: Additional arguments passed to pd.read_sql

    Returns:
        DataFrame containing query results
    """
    engine = create_adbc_engine(config)
    return pd.read_sql(query, engine, **kwargs)


# =============================================================================
# UNIVERSAL FUNCTIONS
# =============================================================================

def get_engine(
    approach: str = "psycopg2",
    config: Optional[dict] = None,
) -> Engine:
    """
    Get a database engine using the specified approach.

    Args:
        approach: One of 'psycopg2', 'psycopg3', or 'adbc'
        config: Connection configuration dictionary

    Returns:
        SQLAlchemy Engine instance
    """
    if approach == "psycopg2":
        return create_psycopg2_engine(config)
    elif approach == "psycopg3":
        return create_psycopg3_engine(config)
    elif approach == "adbc":
        return create_adbc_engine(config)
    else:
        raise ValueError(f"Unknown approach: {approach}. Use 'psycopg2', 'psycopg3', or 'adbc'")


def read_sql(
    query: str,
    approach: str = "psycopg2",
    config: Optional[dict] = None,
    **kwargs
) -> pd.DataFrame:
    """
    Read SQL query into DataFrame using specified approach.

    Args:
        query: SQL query string
        approach: One of 'psycopg2', 'psycopg3', or 'adbc'
        config: Connection configuration dictionary
        **kwargs: Additional arguments passed to pd.read_sql

    Returns:
        DataFrame containing query results
    """
    if approach == "psycopg2":
        return read_sql_psycopg2(query, config, **kwargs)
    elif approach == "psycopg3":
        return read_sql_psycopg3(query, config, **kwargs)
    elif approach == "adbc":
        return read_sql_adbc(query, config, **kwargs)
    else:
        raise ValueError(f"Unknown approach: {approach}. Use 'psycopg2', 'psycopg3', or 'adbc'")


def read_table(
    table_name: str,
    schema: Optional[str] = "public",
    approach: str = "psycopg2",
    config: Optional[dict] = None,
    **kwargs
) -> pd.DataFrame:
    """
    Read an entire table into a DataFrame.

    Args:
        table_name: Name of the table to read
        schema: Database schema (default: 'public')
        approach: Database approach to use
        config: Connection configuration dictionary
        **kwargs: Additional arguments passed to pd.read_sql

    Returns:
        DataFrame containing table data
    """
    query = f'SELECT * FROM "{schema}"."{table_name}"'
    return read_sql(query, approach, config, **kwargs)


# =============================================================================
# CONNECTION CONTEXT MANAGERS
# =============================================================================

class DatabaseConnection:
    """Context manager for database connections."""

    def __init__(
        self,
        approach: str = "psycopg2",
        config: Optional[dict] = None,
    ):
        self.approach = approach
        self.config = config or DEFAULT_CONFIG
        self.engine = None
        self.connection = None

    def __enter__(self) -> Connection:
        self.engine = get_engine(self.approach, self.config)
        self.connection = self.engine.connect()
        return self.connection

    def __exit__(self, exc_type, exc_val, exc_tb):
        if self.connection:
            self.connection.close()
        if self.engine:
            self.engine.dispose()


# =============================================================================
# UTILITY FUNCTIONS
# =============================================================================

def list_tables(
    schema: str = "public",
    approach: str = "psycopg2",
    config: Optional[dict] = None,
) -> pd.DataFrame:
    """
    List all tables in a schema.

    Args:
        schema: Database schema name
        approach: Database approach to use
        config: Connection configuration dictionary

    Returns:
        DataFrame with table information
    """
    query = f"""
        SELECT table_name
        FROM information_schema.tables
        WHERE table_schema = '{schema}'
        AND table_type = 'BASE TABLE'
        ORDER BY table_name;
    """
    return read_sql(query, approach, config)


def get_table_columns(
    table_name: str,
    schema: str = "public",
    approach: str = "psycopg2",
    config: Optional[dict] = None,
) -> pd.DataFrame:
    """
    Get column information for a table.

    Args:
        table_name: Name of the table
        schema: Database schema name
        approach: Database approach to use
        config: Connection configuration dictionary

    Returns:
        DataFrame with column information
    """
    query = f"""
        SELECT
            column_name,
            data_type,
            is_nullable,
            column_default,
            character_maximum_length
        FROM information_schema.columns
        WHERE table_schema = '{schema}'
        AND table_name = '{table_name}'
        ORDER BY ordinal_position;
    """
    return read_sql(query, approach, config)


def execute_query(
    query: str,
    approach: str = "psycopg2",
    config: Optional[dict] = None,
) -> None:
    """
    Execute a SQL query (INSERT, UPDATE, DELETE, DDL).

    Args:
        query: SQL query to execute
        approach: Database approach to use
        config: Connection configuration dictionary
    """
    engine = get_engine(approach, config)
    with engine.connect() as conn:
        conn.execute(query)
        conn.commit()