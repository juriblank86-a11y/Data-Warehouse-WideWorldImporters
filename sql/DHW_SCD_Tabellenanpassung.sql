/* Kontext */
IF DB_ID(N'DWH_WideWorldImporters') IS NULL
BEGIN
    CREATE DATABASE DWH_WideWorldImporters;
END;
GO
USE DWH_WideWorldImporters;
GO

/* 0) Transaktion optional: BEGIN TRAN; ... COMMIT; */

/* 1) FK Fakt -> DimKunde ermitteln und löschen */
DECLARE @fkFaktKunde sysname, @sql nvarchar(max);
SELECT @fkFaktKunde = fk.name
FROM sys.foreign_keys fk
JOIN sys.tables pt  ON pt.object_id  = fk.parent_object_id
JOIN sys.tables rt  ON rt.object_id  = fk.referenced_object_id
WHERE pt.name = 'FaktBestellung' AND rt.name = 'DimKunde';

IF @fkFaktKunde IS NOT NULL
BEGIN
  SET @sql = N'ALTER TABLE dbo.FaktBestellung DROP CONSTRAINT ' + QUOTENAME(@fkFaktKunde) + N';';
  EXEC sp_executesql @sql;
END
GO

/* 2) PK auf DimKunde (falls noch vorhanden) entfernen */
DECLARE @pkDimKunde sysname, @sql2 nvarchar(max);
SELECT @pkDimKunde = kc.name
FROM sys.key_constraints kc
WHERE kc.parent_object_id = OBJECT_ID('dbo.DimKunde') AND kc.[type] = 'PK';

IF @pkDimKunde IS NOT NULL
BEGIN
  SET @sql2 = N'ALTER TABLE dbo.DimKunde DROP CONSTRAINT ' + QUOTENAME(@pkDimKunde) + N';';
  EXEC sp_executesql @sql2;
END
GO

/* 3) SCD2-Spalten in DimKunde ergänzen */
IF COL_LENGTH('dbo.DimKunde','SCDID_Kunden') IS NULL
  ALTER TABLE dbo.DimKunde ADD SCDID_Kunden INT IDENTITY(1,1) NOT NULL;

IF COL_LENGTH('dbo.DimKunde','Startdatum') IS NULL
  ALTER TABLE dbo.DimKunde ADD Startdatum DATE NOT NULL CONSTRAINT DF_DimKunde_Startdatum DEFAULT('1900-01-01');

IF COL_LENGTH('dbo.DimKunde','Enddatum') IS NULL
  ALTER TABLE dbo.DimKunde ADD Enddatum DATE NULL;

IF COL_LENGTH('dbo.DimKunde','IsAktuell') IS NULL
  ALTER TABLE dbo.DimKunde ADD IsAktuell BIT NOT NULL CONSTRAINT DF_DimKunde_IsAktuell DEFAULT(1);
GO

/* 4) Neuen PK auf DimKunde setzen */
IF NOT EXISTS (SELECT 1 FROM sys.key_constraints 
               WHERE parent_object_id = OBJECT_ID('dbo.DimKunde') AND [type]='PK')
BEGIN
  ALTER TABLE dbo.DimKunde ADD CONSTRAINT PK_DimKunde PRIMARY KEY (SCDID_Kunden);
END
GO

/* 5) Business-Key-Absicherung (optional, aber empfohlen) */
IF NOT EXISTS (SELECT 1 FROM sys.indexes 
               WHERE object_id = OBJECT_ID('dbo.DimKunde') AND name='UX_DimKunde_KundenID_Startdatum')
BEGIN
  CREATE UNIQUE INDEX UX_DimKunde_KundenID_Startdatum ON dbo.DimKunde(KundenID, Startdatum);
END
GO

/* 6) Fakt: störende Indizes auf KundenID entfernen (falls existieren) */
IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.FaktBestellung') AND name='IX_Fakt_KundenID')
BEGIN
  DROP INDEX IX_Fakt_KundenID ON dbo.FaktBestellung;
END
GO

/* 7) Fakt: bestehenden PK temporär löschen (falls vorhanden), damit Spalten geändert werden können */
DECLARE @pkFakt sysname, @sql3 nvarchar(max);
SELECT @pkFakt = kc.name
FROM sys.key_constraints kc
WHERE kc.parent_object_id = OBJECT_ID('dbo.FaktBestellung') AND kc.[type] = 'PK';

IF @pkFakt IS NOT NULL
BEGIN
  SET @sql3 = N'ALTER TABLE dbo.FaktBestellung DROP CONSTRAINT ' + QUOTENAME(@pkFakt) + N';';
  EXEC sp_executesql @sql3;
END
GO

/* 8) Fakt: neue SCDID_Kunden-Spalte hinzufügen (NULL-able) */
IF COL_LENGTH('dbo.FaktBestellung','SCDID_Kunden') IS NULL
  ALTER TABLE dbo.FaktBestellung ADD SCDID_Kunden INT NULL;
GO

/* 9) Mapping Fakt.KundenID -> DimKunde.SCDID_Kunden (aktuelle Version bevorzugt) */
;WITH MapK AS
(
  SELECT f.BestellID, f.ProduktID, f.KundenID,
         ca.SCDID_Kunden
  FROM dbo.FaktBestellung f
  CROSS APPLY
  (
     SELECT TOP (1) dk.SCDID_Kunden
     FROM dbo.DimKunde dk
     WHERE dk.KundenID = f.KundenID
     ORDER BY dk.IsAktuell DESC, dk.Startdatum DESC, dk.SCDID_Kunden DESC
  ) ca
)
UPDATE f
SET f.SCDID_Kunden = m.SCDID_Kunden
FROM dbo.FaktBestellung f
JOIN MapK m
  ON m.BestellID = f.BestellID
 AND m.ProduktID = f.ProduktID
 AND m.KundenID = f.KundenID;

-- Sanity-Check: SELECT COUNT(*) AS Unmapped FROM dbo.FaktBestellung WHERE SCDID_Kunden IS NULL;
GO

/* 10) Fakt: Spalte NOT NULL erzwingen und KundenID entfernen */
ALTER TABLE dbo.FaktBestellung ALTER COLUMN SCDID_Kunden INT NOT NULL;

IF COL_LENGTH('dbo.FaktBestellung','KundenID') IS NOT NULL
  ALTER TABLE dbo.FaktBestellung DROP COLUMN KundenID;
GO

/* 11) Fakt: neuen PK mit SCDID_Kunden setzen */
ALTER TABLE dbo.FaktBestellung
  ADD CONSTRAINT PK_FaktBestellung
      PRIMARY KEY (BestellID, ProduktID, SCDID_Kunden, VerkaeuferID, LagerID, ZeitID);
GO

/* 12) Neuer FK auf DimKunde(SCDID_Kunden) + unterstützender Index */
ALTER TABLE dbo.FaktBestellung
  ADD CONSTRAINT FK_FaktBestellung_SCDID_Kunden
      FOREIGN KEY (SCDID_Kunden) REFERENCES dbo.DimKunde(SCDID_Kunden);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.FaktBestellung') AND name='IX_Fakt_SCDID_Kunden')
BEGIN
  CREATE INDEX IX_Fakt_SCDID_Kunden ON dbo.FaktBestellung(SCDID_Kunden);
END
GO
