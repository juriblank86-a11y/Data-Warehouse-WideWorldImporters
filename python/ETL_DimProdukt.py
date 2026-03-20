import urllib
import pandas as pd
from sqlalchemy import create_engine, text


params_source = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=localhost;"
    "DATABASE=WideWorldImporters;"
    "Trusted_Connection=yes;"
    "Encrypt=no;"
)
con_str_source = urllib.parse.quote_plus(params_source)
engine_source = create_engine(f"mssql+pyodbc:///?odbc_connect={con_str_source}")

params_target = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=localhost;"
    "DATABASE=DWH_WideWorldImporters;"
    "Trusted_Connection=yes;"
    "Encrypt=no;"
)
con_str_target = urllib.parse.quote_plus(params_target)
engine_target = create_engine(f"mssql+pyodbc:///?odbc_connect={con_str_target}")


def extract_products():
    query = """SELECT 
        si.StockItemID AS ProduktID,
        si.StockItemName AS Produktname,
        STRING_AGG(sg.StockGroupName, ', ') AS Kategorie
        FROM Warehouse.StockItems si
        LEFT JOIN Warehouse.StockItemStockGroups sisg ON si.StockItemID = sisg.StockItemID
        LEFT JOIN Warehouse.StockGroups sg ON sisg.StockGroupID = sg.StockGroupID
        GROUP BY si.StockItemID, si.StockItemName"""

    return pd.read_sql(query, engine_source)


def transform_products(df):
    df_out = pd.DataFrame()
    df_out['ProduktID'] = df['ProduktID']
    df_out['Produktname'] = df['Produktname']
    df_out['Kategorie'] = df['Kategorie'].apply(lambda x: x.split(', ')[-1] if pd.notnull(x) else 'unbekannt')
    return df_out[['ProduktID', 'Produktname', 'Kategorie']]


def load_products(df):
    with engine_target.connect() as conn:
        conn.execute(text("DELETE FROM dbo.DimProdukt"))
        conn.commit()
    df.to_sql('DimProdukt', engine_target, schema='dbo', if_exists='append', index=False)
    print("Produktdaten erfolgreich geladen.")


def run_etl_products():
    df_raw = extract_products()
    df_transformed = transform_products(df_raw)
    load_products(df_transformed)
    print("ETL Produkt abgeschlossen.")

if __name__ == "__main__":
    run_etl_products()
