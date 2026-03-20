WITH base AS (
  SELECT 
      z.Jahr,
      f.VerkaeuferID,
      f.SCDID_Kunden,
      SUM(f.Umsatz) AS Umsatz
  FROM dbo.FaktBestellung f
  JOIN dbo.DimZeit z ON f.ZeitID = z.ZeitID
  GROUP BY z.Jahr, f.VerkaeuferID, f.SCDID_Kunden
),
rnk AS (
  SELECT 
      b.*,
      ROW_NUMBER() OVER (PARTITION BY b.Jahr, b.VerkaeuferID ORDER BY b.Umsatz DESC) AS rn
  FROM base b
)
SELECT 
    r.Jahr,
    v.Vorname + ' ' + v.Nachname AS Verkaeufer,
    k.[Name] AS Kunde,
    r.Umsatz AS Kundenumsatz
FROM rnk r
JOIN dbo.DimVerkaeufer v ON r.VerkaeuferID = v.VerkaeuferID
JOIN dbo.DimKunde k      ON r.SCDID_Kunden = k.SCDID_Kunden
WHERE r.rn = 1
ORDER BY r.Jahr, Verkaeufer;
