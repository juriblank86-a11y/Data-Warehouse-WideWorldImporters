import urllib
import pandas as pd
from sqlalchemy import create_engine, text

# Quelle: WideWorldImporters (OLTP)
params_source = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=localhost;"
    "DATABASE=WideWorldImporters;"
    "Trusted_Connection=yes;"
    "Encrypt=no;"
)
con_str_source = urllib.parse.quote_plus(params_source)
engine_source = create_engine(f"mssql+pyodbc:///?odbc_connect={con_str_source}")

# Ziel: DWH_WideWorldImporters (DWH)
params_target = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=localhost;"
    "DATABASE=DWH_WideWorldImporters;"
    "Trusted_Connection=yes;"
    "Encrypt=no;"
)
con_str_target = urllib.parse.quote_plus(params_target)
engine_target = create_engine(f"mssql+pyodbc:///?odbc_connect={con_str_target}")

def extract_lager():
    sql = """
        SELECT DISTINCT
            LTRIM(RTRIM(BinLocation)) AS BinLocation
        FROM Warehouse.StockItemHoldings
        WHERE BinLocation IS NOT NULL
          AND LTRIM(RTRIM(BinLocation)) <> ''
        ORDER BY BinLocation
    """
    return pd.read_sql(sql, engine_source)

def transform_lager(df):
    # Nur Lagername Ã¼bernehmen; LagerID kommt als IDENTITY aus dem DWH
    out = pd.DataFrame()
    out['Lagername'] = df['BinLocation']
    return out[['Lagername']]

def load_lager(df):
    with engine_target.connect() as conn:
        # Tabelle leeren fÃ¼r konsistenten Rebuild
        conn.execute(text("DELETE FROM dbo.DimLager"))
        conn.commit()
    # Lagername schreiben; LagerID wird automatisch vom DWH vergeben
    df.to_sql('DimLager', engine_target, schema='dbo', if_exists='append', index=False)
    print(f"{len(df)} Lager (distinct BinLocation) geladen.")

def run_etl_lager():
    print("ETL DimLager gestartet...")
    src = extract_lager()
    print(f"Quelle: {len(src)} distinct BinLocation")
    df = transform_lager(src)
    load_lager(df)
    print("ETL DimLager abgeschlossen.")

if __name__ == "__main__":
    run_etl_lager()
