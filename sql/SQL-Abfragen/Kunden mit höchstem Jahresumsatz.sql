SELECT 
    z.Jahr,
    k.[Name] AS Kunde,
    SUM(f.Umsatz) AS Jahresumsatz
FROM dbo.FaktBestellung f
JOIN dbo.DimZeit z    ON f.ZeitID = z.ZeitID
JOIN dbo.DimKunde k   ON f.SCDID_Kunden = k.SCDID_Kunden
GROUP BY z.Jahr, k.[Name]
ORDER BY z.Jahr, Jahresumsatz DESC;
