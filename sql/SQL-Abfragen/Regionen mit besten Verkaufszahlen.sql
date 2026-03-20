SELECT 
    COALESCE(k.Bundesstaat, k.Stadt, 'unbekannt') AS Region,
    SUM(f.Umsatz) AS Umsatz
FROM dbo.FaktBestellung f
JOIN dbo.DimKunde k ON f.SCDID_Kunden = k.SCDID_Kunden
GROUP BY COALESCE(k.Bundesstaat, k.Stadt, 'unbekannt')
ORDER BY Umsatz DESC;
