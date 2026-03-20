# WideWorldImporters - Data Warehouse Architecture & ETL Design

## Projektübersicht
Dieses Projekt demonstriert den Aufbau eines vollständigen **Data Warehouses (DWH)** basierend auf der Microsoft "WideWorldImporters" Beispieldatenbank. Ziel des Projekts ist die Transformation einer transaktionalen Datenbank in ein analytisches **Star-Schema**, um performante Business Intelligence (BI) und Data Analytics Abfragen zu ermöglichen.

Das Projekt umfasst den gesamten Data Engineering Lebenszyklus – von der ersten konzeptionellen Datenmodellierung (ER/MER) bis hin zur finalen Implementierung mittels T-SQL inkl. der Berücksichtigung von **Slowly Changing Dimensions (SCD Typ 2)**. Zusätzlich enthält das Repository eine Python-basierte ETL-Pipeline.

## Tech Stack & Skills
- **Datenbanken:** MS SQL Server, T-SQL
- **ETL:** Python (pandas, pyodbc)
- **Data Modeling:** Konzeptionelles/Logisches Modellieren, ER-Diagramme, MER-Diagramme, 3. Normalform (3NF)
- **Data Warehousing:** Star-Schema Architektur, Fakt- und Dimensions-Tabellen, Slowly Changing Dimensions (SCD Typ 2)
- **Tools:** Draw.io (Visualisierung), Excel (Data Mapping & Objektbeschreibungen)

## Repository Struktur
Das Repository ist strukturiert in Konzeption, Skripte und Dokumentation:

- `sql/` - Beinhaltet T-SQL Skripte zur Generierung sowie SQL-Abfragen.
  - `Business_DB_Create.sql` / `Business_DB_Insert.sql` - Aufbau der Quell-Datenbank.
  - `DHW_Tabellenerstellung.sql` - Generierung der DWH-Struktur.
  - `DHW_SCD_Tabellenanpassung.sql` - Implementierung von Historisierung (SCD Type 2).
  - `SQL-Abfragen/` - Ordner mit analytischen Abfragen auf dem DWH.
- `python/` - Beinhaltet die Python ETL-Pipeline.
- `diagrams/` - Architektur-Diagramme (ER, MER, Star-Schema).
- `excel/` - Dokumentation des Data Mappings und der Speicherplatzberechnung.

## Architektur & Datenmodell

### 1. Star-Schema
Das Data Warehouse wurde als Star-Schema entworfen, um effiziente Aggregationen für Reports zu gewährleisten. 

![Star Schema](diagrams/WideWorldImporters_Starschema.png)

### 2. Slowly Changing Dimensions (SCD)
Um Änderungen in Stammdaten (z.B. Adressänderungen von Kunden) historisch korrekt abzubilden, wurden Slowly Changing Dimensions (Typ 2) in den Dimensionstabellen implementiert.

![SCD Architektur](diagrams/WideWorldImporters_Starschema_SCD.png)

## Setup & Ausführung
Um das Data Warehouse lokal nachzubauen:

1. Führe das Skript `Business_DB_Create.sql` im SQL Server aus, um die Source-Datenbank zu erstellen.
2. Fülle die Datenbank mit `Business_DB_Insert.sql` (bzw. über die Python ETL-Pipeline in `python/`).
3. Erstelle das DWH-Schema mit `DHW_Tabellenerstellung.sql`.
4. Appliziere die Historisierungstruktur mittels `DHW_SCD_Tabellenanpassung.sql`.

## Business Value (Warum dieses Projekt?)
- **Performance:** Reduzierung von komplexen Joins durch die Überführung von 3. Normalform (3NF) in ein denormalisiertes Star-Schema.
- **Historisierung:** Nachvollziehbarkeit von Datenänderungen durch SCD, was für Audits und zeitreihenbasierte Analysen kritisch ist.
- **Data Engineering:** Vollständige Python-ETL-Pipeline zur Automatisierung von Datenflüssen.
- **Strukturierte Planung:** Detaillierte Speicherplatzberechnungen und Mapping-Tabellen zeigen eine professionelle Herangehensweise.
