-- Datenbank
IF DB_ID(N'WideWorldImporters_DB') IS NULL
BEGIN
  CREATE DATABASE WideWorldImporters_DB;
END;
GO

USE WideWorldImporters_DB;
GO

-- Kunde
IF OBJECT_ID('dbo.Kunde','U') IS NOT NULL DROP TABLE dbo.Kunde;
CREATE TABLE dbo.Kunde
(
    KundenID     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Kunde PRIMARY KEY,
    Name         NVARCHAR(50)      NOT NULL,
    Strasse      NVARCHAR(50)      NULL,
    Stadt        NVARCHAR(50)      NULL,
    Bundesstaat  NVARCHAR(50)      NULL
);

-- Verkäufer
IF OBJECT_ID('dbo.Verkaeufer','U') IS NOT NULL DROP TABLE dbo.Verkaeufer;
CREATE TABLE dbo.Verkaeufer
(
    VerkaeuferID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Verkaeufer PRIMARY KEY,
    Vorname      NVARCHAR(50)      NOT NULL,
    Nachname     NVARCHAR(50)      NOT NULL,
    Email        NVARCHAR(100)     NULL,
    Telefon      NVARCHAR(20)      NULL
);

-- Produktkategorie
IF OBJECT_ID('dbo.Produktkategorie','U') IS NOT NULL DROP TABLE dbo.Produktkategorie;
CREATE TABLE dbo.Produktkategorie
(
    KategorieID  INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Produktkategorie PRIMARY KEY,
    Kategoriename NVARCHAR(50)     NOT NULL
);

-- Produkt
IF OBJECT_ID('dbo.Produkt','U') IS NOT NULL DROP TABLE dbo.Produkt;
CREATE TABLE dbo.Produkt
(
    ProduktID    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Produkt PRIMARY KEY,
    Produktname  NVARCHAR(100)     NOT NULL,
    KategorieID  INT               NOT NULL,
    CONSTRAINT FK_Produkt_Kategorie
        FOREIGN KEY (KategorieID) REFERENCES dbo.Produktkategorie(KategorieID)
        ON UPDATE NO ACTION ON DELETE NO ACTION
);

-- Lager
IF OBJECT_ID('dbo.Lager','U') IS NOT NULL DROP TABLE dbo.Lager;
CREATE TABLE dbo.Lager
(
    LagerID      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Lager PRIMARY KEY,
    Lagername    NVARCHAR(50)      NOT NULL
);

-- Lagerbestand
IF OBJECT_ID('dbo.Lagerbestand','U') IS NOT NULL DROP TABLE dbo.Lagerbestand;
CREATE TABLE dbo.Lagerbestand
(
    LagerbestandID  INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Lagerbestand PRIMARY KEY,
    LagerID         INT               NOT NULL,
    ProduktID       INT               NOT NULL,
    VerfuegbareMenge INT              NOT NULL,
    CONSTRAINT FK_Lagerbestand_Lager
        FOREIGN KEY (LagerID)   REFERENCES dbo.Lager(LagerID)
        ON UPDATE NO ACTION ON DELETE NO ACTION,
    CONSTRAINT FK_Lagerbestand_Produkt
        FOREIGN KEY (ProduktID) REFERENCES dbo.Produkt(ProduktID)
        ON UPDATE NO ACTION ON DELETE NO ACTION
);

-- Verkaufsauftrag
IF OBJECT_ID('dbo.Verkaufsauftrag','U') IS NOT NULL DROP TABLE dbo.Verkaufsauftrag;
CREATE TABLE dbo.Verkaufsauftrag
(
    AuftragsID   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Verkaufsauftrag PRIMARY KEY,
    Datum        DATETIME2(0)      NOT NULL,
    Umsatz       DECIMAL(18,2)     NOT NULL,
    KundenID     INT               NOT NULL,
    VerkaeuferID INT               NOT NULL,
    CONSTRAINT FK_VA_Kunde
        FOREIGN KEY (KundenID)     REFERENCES dbo.Kunde(KundenID)
        ON UPDATE NO ACTION ON DELETE NO ACTION,
    CONSTRAINT FK_VA_Verkaeufer
        FOREIGN KEY (VerkaeuferID) REFERENCES dbo.Verkaeufer(VerkaeuferID)
        ON UPDATE NO ACTION ON DELETE NO ACTION
);

-- Bestelldetail
IF OBJECT_ID('dbo.Bestelldetail','U') IS NOT NULL DROP TABLE dbo.Bestelldetail;
CREATE TABLE dbo.Bestelldetail
(
    BestelldetailID INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Bestelldetail PRIMARY KEY,
    Menge           INT               NOT NULL,
    Einzelpreis     DECIMAL(18,2)     NOT NULL,
    AuftragsID      INT               NOT NULL,
    ProduktID       INT               NOT NULL,
    CONSTRAINT FK_BD_Auftrag
        FOREIGN KEY (AuftragsID) REFERENCES dbo.Verkaufsauftrag(AuftragsID)
        ON UPDATE NO ACTION ON DELETE NO ACTION,
    CONSTRAINT FK_BD_Produkt
        FOREIGN KEY (ProduktID)  REFERENCES dbo.Produkt(ProduktID)
        ON UPDATE NO ACTION ON DELETE NO ACTION
);

-- sinnvolle FK-Indizes
CREATE INDEX IX_VA_KundenID     ON dbo.Verkaufsauftrag(KundenID);
CREATE INDEX IX_VA_VerkaeuferID ON dbo.Verkaufsauftrag(VerkaeuferID);
CREATE INDEX IX_BD_AuftragsID   ON dbo.Bestelldetail(AuftragsID);
CREATE INDEX IX_BD_ProduktID    ON dbo.Bestelldetail(ProduktID);
CREATE INDEX IX_LB_LagerID      ON dbo.Lagerbestand(LagerID);
CREATE INDEX IX_LB_ProduktID    ON dbo.Lagerbestand(ProduktID);
