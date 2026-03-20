/* Datenbank anlegen, falls nicht vorhanden */
IF DB_ID(N'DWH_WideWorldImporters') IS NULL
BEGIN
    CREATE DATABASE DWH_WideWorldImporters;
END;
GO

/* Kontext setzen */
USE DWH_WideWorldImporters;
GO

/* In FK-Reihenfolge droppen (optional für idempotente Deploys) */
IF OBJECT_ID('dbo.FaktBestellung','U') IS NOT NULL DROP TABLE dbo.FaktBestellung;
IF OBJECT_ID('dbo.DimZeit','U')        IS NOT NULL DROP TABLE dbo.DimZeit;
IF OBJECT_ID('dbo.DimLager','U')       IS NOT NULL DROP TABLE dbo.DimLager;
IF OBJECT_ID('dbo.DimVerkaeufer','U')  IS NOT NULL DROP TABLE dbo.DimVerkaeufer;
IF OBJECT_ID('dbo.DimProdukt','U')     IS NOT NULL DROP TABLE dbo.DimProdukt;
IF OBJECT_ID('dbo.DimKunde','U')       IS NOT NULL DROP TABLE dbo.DimKunde;
GO

/* Dimensionen (unverändert außer DimLager) */
CREATE TABLE dbo.DimKunde
(
    KundenID    INT           NOT NULL CONSTRAINT PK_DimKunde PRIMARY KEY,
    [Name]      NVARCHAR(50)  NULL,
    Strasse     NVARCHAR(50)  NULL,
    Stadt       NVARCHAR(50)  NULL,
    Bundesstaat NVARCHAR(50)  NULL
);
GO

CREATE TABLE dbo.DimProdukt
(
    ProduktID   INT            NOT NULL CONSTRAINT PK_DimProdukt PRIMARY KEY,
    Produktname NVARCHAR(100)  NULL,
    Kategorie   NVARCHAR(50)   NULL
);
GO

CREATE TABLE dbo.DimVerkaeufer
(
    VerkaeuferID INT           NOT NULL CONSTRAINT PK_DimVerkaeufer PRIMARY KEY,
    Vorname      NVARCHAR(50)  NULL,
    Nachname     NVARCHAR(50)  NULL,
    Email        NVARCHAR(100) NULL,
    Telefon      NVARCHAR(20)  NULL
);
GO

/* DimLager mit IDENTITY und Unique-Index auf Lagername */
CREATE TABLE dbo.DimLager
(
    LagerID   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DimLager PRIMARY KEY,
    Lagername NVARCHAR(50)      NOT NULL
);
GO

/* Duplicate-Schutz auf Namen (optional, aber empfohlen) */
CREATE UNIQUE INDEX UX_DimLager_Lagername ON dbo.DimLager(Lagername);
GO

CREATE TABLE dbo.DimZeit
(
    ZeitID INT NOT NULL CONSTRAINT PK_DimZeit PRIMARY KEY,
    Tag    INT NULL,
    Woche  INT NULL,
    Monat  INT NULL,
    Jahr   INT NULL
);
GO

/* Fakttabelle mit FK auf DimLager(LagerID) */
CREATE TABLE dbo.FaktBestellung
(
    BestellID    INT            NOT NULL,
    ProduktID    INT            NOT NULL,
    KundenID     INT            NOT NULL,
    VerkaeuferID INT            NOT NULL,
    LagerID      INT            NOT NULL,
    ZeitID       INT            NOT NULL,
    Menge        INT            NULL,
    Einzelpreis  DECIMAL(12,2)  NULL,
    Umsatz       DECIMAL(12,2)  NULL,
    CONSTRAINT PK_FaktBestellung 
        PRIMARY KEY (BestellID, ProduktID, KundenID, VerkaeuferID, LagerID, ZeitID),
    CONSTRAINT FK_Fakt_Produkt 
        FOREIGN KEY (ProduktID)    REFERENCES dbo.DimProdukt(ProduktID),
    CONSTRAINT FK_Fakt_Kunde 
        FOREIGN KEY (KundenID)     REFERENCES dbo.DimKunde(KundenID),
    CONSTRAINT FK_Fakt_Verkaeufer 
        FOREIGN KEY (VerkaeuferID) REFERENCES dbo.DimVerkaeufer(VerkaeuferID),
    CONSTRAINT FK_Fakt_Lager 
        FOREIGN KEY (LagerID)      REFERENCES dbo.DimLager(LagerID),
    CONSTRAINT FK_Fakt_Zeit 
        FOREIGN KEY (ZeitID)       REFERENCES dbo.DimZeit(ZeitID)
);
GO

/* Performance-Indizes auf FK-Spalten der Fakt */
CREATE INDEX IX_Fakt_ProduktID    ON dbo.FaktBestellung(ProduktID);
CREATE INDEX IX_Fakt_KundenID     ON dbo.FaktBestellung(KundenID);
CREATE INDEX IX_Fakt_VerkaeuferID ON dbo.FaktBestellung(VerkaeuferID);
CREATE INDEX IX_Fakt_LagerID      ON dbo.FaktBestellung(LagerID);
CREATE INDEX IX_Fakt_ZeitID       ON dbo.FaktBestellung(ZeitID);
GO
