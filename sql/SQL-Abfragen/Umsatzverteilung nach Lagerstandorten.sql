SELECT 
    l.Lagername,
    SUM(f.Umsatz) AS Umsatz
FROM dbo.FaktBestellung f
JOIN dbo.DimLager l ON f.LagerID = l.LagerID
GROUP BY l.Lagername
ORDER BY Umsatz DESC;
