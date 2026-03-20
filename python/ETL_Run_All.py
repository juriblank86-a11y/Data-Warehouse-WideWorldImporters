import subprocess
from sqlalchemy import create_engine, text
import urllib

# Verbindung zur DWH-Datenbank
params_target = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=localhost;"
    "DATABASE=DWH_WideWorldImporters;"
    "Trusted_Connection=yes;"
    "Encrypt=no;"
)
con_str_target = urllib.parse.quote_plus(params_target)
engine_target = create_engine(f"mssql+pyodbc:///?odbc_connect={con_str_target}")

def clear_fact_table():
    print("Leere FaktBestellung-Tabelle vor ETL.....")
    with engine_target.connect() as conn:
        conn.execute(text("DELETE FROM dbo.FaktBestellung"))
        conn.commit()
    print("FaktBestellung-Tabelle erfolgreich geleert.")

def run_script_live(script_name):
    print(f"Starte {script_name}...", flush=True)
    process = subprocess.Popen(
        ["python","-u", script_name],
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True
    )
    # Ausgabe Zeile fÃ¼r Zeile ausgeben, solange der Prozess lÃ¤uft
    for line in process.stdout:
        print(line, end='')  # end='' weil Zeilen already newline enthalten
    process.wait()
    if process.returncode != 0:
        print(f"Fehler bei {script_name} mit Code {process.returncode}")
        exit(1)
    else:
        print(f"{script_name} erfolgreich beendet.\n")

def main():
    # Fakt-Tabelle leeren
    clear_fact_table()

    scripts = [
        "ETL_DimZeit.py",
        "ETL_DimKunde.py",
        "ETL_DimLager.py",
        "ETL_DimProdukt.py",
        "ETL_DimVerkaeufer.py",
        "ETL_FaktBestellung.py",
    ]
    for script in scripts:
        run_script_live(script)
    print("Alle ETL-Skripte wurden erfolgreich ausgefÃ¼hrt.")

if __name__ == "__main__":
    main()

