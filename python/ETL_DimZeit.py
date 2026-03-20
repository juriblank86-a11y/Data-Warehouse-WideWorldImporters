import pandas as pd
from sqlalchemy import create_engine, text
import urllib

params_target = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=localhost;"
    "DATABASE=DWH_WideWorldImporters;"
    "Trusted_Connection=yes;"
    "Encrypt=no;"
)
con_str_target = urllib.parse.quote_plus(params_target)
engine_target = create_engine(f"mssql+pyodbc:///?odbc_connect={con_str_target}")

def create_time_dimension(jahre):
    all_dfs = []
    for jahr in jahre:
        dates = pd.date_range(start=f'{jahr}-01-01', end=f'{jahr}-12-31', freq='D')
        df_year = pd.DataFrame({
            'Tag':   dates.strftime('%Y%m%d').astype(int),
            'Woche': dates.isocalendar().week.astype(int),
            'Monat': dates.month.astype(int),
            'Jahr':  dates.year.astype(int)
        })
        all_dfs.append(df_year)

    df = pd.concat(all_dfs, ignore_index=True)
    df['ZeitID'] = df['Tag'].astype(int)

    y_min, y_max = int(min(jahre)), int(max(jahre))
    with engine_target.connect() as conn:
        conn.execute(
            text("DELETE FROM dbo.DimZeit WHERE Jahr BETWEEN :ymin AND :ymax"),
            {"ymin": y_min, "ymax": y_max}
        )
        conn.commit()

    df[['ZeitID','Tag','Woche','Monat','Jahr']].to_sql(
        'DimZeit', engine_target, schema='dbo', if_exists='append', index=False
    )
    print(f"Zeittabelle für Jahre {jahre} erfolgreich erstellt und geladen (DELETE + deterministische Keys).")

if __name__ == "__main__":
    create_time_dimension(list(range(2000, 2020)))
