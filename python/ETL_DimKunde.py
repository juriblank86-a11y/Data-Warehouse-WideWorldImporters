import urllib
from sqlalchemy import create_engine, text
import pandas as pd
import re

# US-Bundesstaaten-Lookup
state_map = {
    "AL": "Alabama", "AK": "Alaska", "AZ": "Arizona", "AR": "Arkansas", "CA": "California",
    "CO": "Colorado", "CT": "Connecticut", "DE": "Delaware", "FL": "Florida", "GA": "Georgia",
    "HI": "Hawaii", "ID": "Idaho", "IL": "Illinois", "IN": "Indiana", "IA": "Iowa",
    "KS": "Kansas", "KY": "Kentucky", "LA": "Louisiana", "ME": "Maine", "MD": "Maryland",
    "MA": "Massachusetts", "MI": "Michigan", "MN": "Minnesota", "MS": "Mississippi", "MO": "Missouri",
    "MT": "Montana", "NE": "Nebraska", "NV": "Nevada", "NH": "New Hampshire", "NJ": "New Jersey",
    "NM": "New Mexico", "NY": "New York", "NC": "North Carolina", "ND": "North Dakota", "OH": "Ohio",
    "OK": "Oklahoma", "OR": "Oregon", "PA": "Pennsylvania", "RI": "Rhode Island", "SC": "South Carolina",
    "SD": "South Dakota", "TN": "Tennessee", "TX": "Texas", "UT": "Utah", "VT": "Vermont",
    "VA": "Virginia", "WA": "Washington", "WV": "West Virginia", "WI": "Wisconsin", "WY": "Wyoming"
}

# Verbindung zur Quelle
params_source = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=localhost;"
    "DATABASE=WideWorldImporters;"
    "Trusted_Connection=yes;"
    "Encrypt=no;"
)
con_str_source = urllib.parse.quote_plus(params_source)
engine_source = create_engine(f"mssql+pyodbc:///?odbc_connect={con_str_source}")

# Verbindung zum DWH
params_target = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=localhost;"
    "DATABASE=DWH_WideWorldImporters;"
    "Trusted_Connection=yes;"
    "Encrypt=no;"
)
con_str_target = urllib.parse.quote_plus(params_target)
engine_target = create_engine(f"mssql+pyodbc:///?odbc_connect={con_str_target}")

# Extraktion
def extract_customers():
    query = """
        SELECT
            CustomerID,
            CustomerName,
            DeliveryAddressLine1,
            DeliveryAddressLine2,
            PostalAddressLine2,
            PostalPostalCode
        FROM Sales.Customers
    """
    return pd.read_sql(query, engine_source)

# Transformation, inkl. Bundesstaaten-Ausschreibung
def transform_customers(df):
    df_out = pd.DataFrame()
    df_out['KundenID'] = df['CustomerID']
    df_out['Name'] = df['CustomerName']
    df_out['Strasse'] = df['DeliveryAddressLine2'].fillna('') + (
        " " + df['DeliveryAddressLine1'].fillna('')
    )
    df_out['Stadt'] = (df['PostalPostalCode'].fillna('') + " " + df['PostalAddressLine2'].fillna('')).str.strip()

    def extract_state(name):
        match = re.search(r"\(([^,]+),\s*([A-Z]{2})\)", str(name))
        if match:
            return match.group(2)
        else:
            return None

    def expand_state(abbr):
        if abbr in state_map:
            return state_map[abbr]
        elif abbr == 'unbekannt' or abbr is None:
            return 'unbekannt'
        else:
            return abbr

    abbrs = df_out['Name'].apply(extract_state)
    df_out['Bundesstaat'] = abbrs.apply(expand_state)
    return df_out[['KundenID', 'Name', 'Strasse', 'Stadt', 'Bundesstaat']]

# Laden ins DWH
def load_customers(df):
    with engine_target.connect() as conn:
        conn.execute(text("DELETE FROM dbo.DimKunde"))
        conn.commit()
    df.to_sql('DimKunde', engine_target, schema='dbo', if_exists='append', index=False)
    print("Kundendaten erfolgreich geladen.")

def run_etl_kunden():
    df_raw = extract_customers()
    df_transformed = transform_customers(df_raw)
    load_customers(df_transformed)
    print("ETL Kunden abgeschlossen.")

if __name__ == "__main__":
    run_etl_kunden()
