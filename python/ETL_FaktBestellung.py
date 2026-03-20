import urllib
import pandas as pd
from sqlalchemy import create_engine, text
from datetime import datetime

params_source = (
    "DRIVER={ODBC Driver 18 for SQL Server};SERVER=localhost;"
    "DATABASE=WideWorldImporters;Trusted_Connection=yes;Encrypt=no;"
)
con_str_source = urllib.parse.quote_plus(params_source)
engine_source = create_engine(f"mssql+pyodbc:///?odbc_connect={con_str_source}")

params_target = (
    "DRIVER={ODBC Driver 18 for SQL Server};SERVER=localhost;"
    "DATABASE=DWH_WideWorldImporters;Trusted_Connection=yes;Encrypt=no;"
)
con_str_target = urllib.parse.quote_plus(params_target)
engine_target = create_engine(f"mssql+pyodbc:///?odbc_connect={con_str_target}")

def update_control_table(fact_table_name, loaded_rows, error_count=0):
    now = datetime.now()
    with engine_target.connect() as conn:
        conn.execute(
            text("DELETE FROM dbo.control_table WHERE FactTableName = :fact"),
            {"fact": fact_table_name}
        )
        conn.execute(
            text("INSERT INTO dbo.control_table (Last_loading_Date, FactTableName, LoadedRows, ErrorCount) "
                 "VALUES (:dt, :fact, :rows, :err)"),
            {"dt": now, "fact": fact_table_name, "rows": int(loaded_rows), "err": int(error_count)}
        )
        conn.commit()

def extract_raw_data():
    orders = pd.read_sql(
        "SELECT OrderID, OrderDate, CustomerID, SalespersonPersonID FROM Sales.Orders",
        engine_source
    )
    order_lines = pd.read_sql(
        "SELECT OrderLineID, OrderID, StockItemID, Quantity, UnitPrice FROM Sales.OrderLines",
        engine_source
    )
    stock_holdings = pd.read_sql(
        "SELECT StockItemID, LTRIM(RTRIM(BinLocation)) AS BinLocation FROM Warehouse.StockItemHoldings",
        engine_source
    )

    dim_kunde = pd.read_sql("SELECT KundenID, SCDID_Kunden FROM dbo.DimKunde", engine_target)
    dim_produkt = pd.read_sql("SELECT ProduktID FROM dbo.DimProdukt", engine_target)
    dim_verkaeufer = pd.read_sql("SELECT VerkaeuferID FROM dbo.DimVerkaeufer", engine_target)
    dim_lager = pd.read_sql("SELECT LagerID, Lagername FROM dbo.DimLager", engine_target)
    dim_zeit = pd.read_sql("SELECT ZeitID, Tag FROM dbo.DimZeit", engine_target)
    dim_zeit['Tag'] = pd.to_numeric(dim_zeit['Tag'], errors='coerce').astype('Int64')

    return orders, order_lines, stock_holdings, dim_kunde, dim_produkt, dim_verkaeufer, dim_lager, dim_zeit

def transform_faktbestellung(orders, order_lines, stock_holdings, dim_kunde, dim_produkt, dim_verkaeufer, dim_lager, dim_zeit):
    df = pd.merge(order_lines, orders, on='OrderID', how='left')

    df['OrderDate'] = pd.to_datetime(df['OrderDate'], errors='coerce')
    df['OrderDateKey'] = df['OrderDate'].dt.strftime('%Y%m%d').astype('Int64')
    df = pd.merge(df, dim_zeit[['ZeitID','Tag']], left_on='OrderDateKey', right_on='Tag', how='left')

    df = pd.merge(df, dim_kunde, left_on='CustomerID', right_on='KundenID', how='left')
    df = pd.merge(df, dim_produkt, left_on='StockItemID', right_on='ProduktID', how='left')
    df = pd.merge(df, dim_verkaeufer, left_on='SalespersonPersonID', right_on='VerkaeuferID', how='left')

    df = pd.merge(df, stock_holdings, on='StockItemID', how='left')
    df = pd.merge(df, dim_lager, left_on='BinLocation', right_on='Lagername', how='left')

    df_out = pd.DataFrame({
        'BestellID':    df['OrderID'],
        'ProduktID':    df['ProduktID'],
        'SCDID_Kunden': df['SCDID_Kunden'],
        'VerkaeuferID': df['VerkaeuferID'],
        'LagerID':      df['LagerID'],
        'ZeitID':       df['ZeitID'],
        'Menge':        df['Quantity'],
        'Einzelpreis':  df['UnitPrice'],
        'Umsatz':       df['Quantity'] * df['UnitPrice']
    })
    return df_out

def load_faktbestellung(df):
    df.to_sql('FaktBestellung', engine_target, schema='dbo', if_exists='append', index=False)
    print("FaktBestellung erfolgreich geladen.")

def run_etl_faktbestellung():
    (orders, order_lines, stock_holdings,
     dim_kunde, dim_produkt, dim_verkaeufer, dim_lager, dim_zeit) = extract_raw_data()

    df_transformed = transform_faktbestellung(
        orders, order_lines, stock_holdings,
        dim_kunde, dim_produkt, dim_verkaeufer, dim_lager, dim_zeit
    )

    print(f"Fehlende ZeitID: {df_transformed['ZeitID'].isnull().sum()}")
    print(f"Fehlende SCDID_Kunden: {df_transformed['SCDID_Kunden'].isnull().sum()}")
    print(f"Fehlende ProduktID: {df_transformed['ProduktID'].isnull().sum()}")
    print(f"Fehlende VerkaeuferID: {df_transformed['VerkaeuferID'].isnull().sum()}")
    print(f"Fehlende LagerID: {df_transformed['LagerID'].isnull().sum()}")

    load_faktbestellung(df_transformed)
    update_control_table("FaktBestellung", len(df_transformed), error_count=0)
    print("ETL FaktBestellung abgeschlossen.")

if __name__ == "__main__":
    run_etl_faktbestellung()
