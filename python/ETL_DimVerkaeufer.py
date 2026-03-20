import urllib
import pandas as pd
from sqlalchemy import create_engine, text

# Verbindungsaufbau zur Quelldatenbank
params_source = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=localhost;"
    "DATABASE=WideWorldImporters;"
    "Trusted_Connection=yes;"
    "Encrypt=no;"
)
con_str_source = urllib.parse.quote_plus(params_source)
engine_source = create_engine(f"mssql+pyodbc:///?odbc_connect={con_str_source}")

# Verbindung zur Zieldatenbank (DWH)
params_target = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=localhost;"
    "DATABASE=DWH_WideWorldImporters;"
    "Trusted_Connection=yes;"
    "Encrypt=no;"
)
con_str_target = urllib.parse.quote_plus(params_target)
engine_target = create_engine(f"mssql+pyodbc:///?odbc_connect={con_str_target}")

# Extraktion der VerkÃ¤uferdaten
def extract_sellers():
    query = """
        SELECT 
            PersonID AS VerkaeuferID,
            LEFT(FullName, CHARINDEX(' ', FullName) - 1) AS Vorname,
            SUBSTRING(FullName, CHARINDEX(' ', FullName) + 1, LEN(FullName)) AS Nachname,
            EmailAddress AS Email,
            PhoneNumber AS Telefon
        FROM Application.People
        WHERE IsSalesperson = 1
    """
    return pd.read_sql(query, engine_source)

# Transformation (hier minimal, da SQL bereits Vor- und Nachname splitet)
def transform_sellers(df):
    # ggf. Nachnamen/Namen bereinigen, z.B. Trim
    df['Vorname'] = df['Vorname'].str.strip()
    df['Nachname'] = df['Nachname'].str.strip()
    return df[['VerkaeuferID', 'Vorname', 'Nachname', 'Email', 'Telefon']]

# Laden in das Datawarehouse
def load_sellers(df):
    with engine_target.connect() as conn:
        conn.execute(text("DELETE FROM dbo.DimVerkaeufer"))
        conn.commit()
    df.to_sql('DimVerkaeufer', engine_target, schema='dbo', if_exists='append', index=False)
    print("VerkÃ¤uferdaten erfolgreich geladen.")

def run_etl_sellers():
    df_raw = extract_sellers()
    df_transformed = transform_sellers(df_raw)
    load_sellers(df_transformed)
    print("ETL VerkÃ¤ufer abgeschlossen.")

if __name__ == "__main__":
    run_etl_sellers()
