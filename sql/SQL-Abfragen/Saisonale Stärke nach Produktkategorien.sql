SELECT
    z.Monat,
    p.Kategorie,
    SUM(f.Umsatz) AS Umsatz
FROM dbo.FaktBestellung f
JOIN dbo.DimZeit z      ON f.ZeitID = z.ZeitID
JOIN dbo.DimProdukt p   ON f.ProduktID = p.ProduktID
GROUP BY z.Monat, p.Kategorie
ORDER BY z.Monat, Umsatz DESC;
