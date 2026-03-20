import pandas as pd
from sqlalchemy import create_engine, text
import urllib

# Verbindung zur DWH-Datenbank (anstatt Staging)
params_target = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=localhost;"
    "DATABASE=DWH_WideWorldImporters;"
    "Trusted_Connection=yes;"
    "Encrypt=no;"
)
con_str_target = urllib.parse.quote_plus(params_target)
engine_target = create_engine(f"mssql+pyodbc:///?odbc_connect={con_str_target}")

def create_control_table():
    sql_create = """
    IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'control_table')
    CREATE TABLE dbo.control_table (
        Last_loading_Date datetime,
        FactTableName varchar(100),
        LoadedRows int NULL,
        ErrorCount int NULL
    )
    """
    with engine_target.connect() as conn:
        conn.execute(text(sql_create))
        conn.commit()
    print("Control Table erstellt (sofern noch nicht vorhanden).")

def insert_control_entry(last_date, fact_table_name, loaded_rows=0, error_count=0):
    df_control = pd.DataFrame({
        'Last_loading_Date': [last_date],
        'FactTableName': [fact_table_name],
        'LoadedRows': [loaded_rows],
        'ErrorCount': [error_count]
    })
    df_control.to_sql('control_table', engine_target, schema='dbo', if_exists='append', index=False)
    print(f"Eintrag fÃ¼r {fact_table_name} in Control Table eingefÃ¼gt.")

def read_control_table():
    df = pd.read_sql("SELECT * FROM dbo.control_table", engine_target)
    print("Inhalt der Control Table:")
    print(df)
    return df

def run_etl_control_table():
    create_control_table()
    # Standardinitialeintrag als Beispiel
    insert_control_entry('1900-01-01', 'FaktBestellung', loaded_rows=0, error_count=0)
    read_control_table()
    print("ETL Control Table abgeschlossen.")

if __name__ == "__main__":
    run_etl_control_table()
