SELECT 
    z.Jahr,
    z.Monat,
    v.Vorname + ' ' + v.Nachname AS Verkaeufer,
    SUM(f.Umsatz) AS Umsatz
FROM dbo.FaktBestellung f
JOIN dbo.DimZeit z         ON f.ZeitID = z.ZeitID
JOIN dbo.DimVerkaeufer v   ON f.VerkaeuferID = v.VerkaeuferID
GROUP BY z.Jahr, z.Monat, v.Vorname, v.Nachname
ORDER BY v.Nachname, v.Vorname, z.Jahr, z.Monat;
