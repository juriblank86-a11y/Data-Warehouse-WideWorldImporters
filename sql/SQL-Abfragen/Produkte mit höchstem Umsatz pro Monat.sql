With m AS (
	SELECT 
		z.Jahr,
		z.Monat,
		p.Produktname,
		SUM(f.Umsatz) AS Umsatz
	FROM dbo.FaktBestellung f
	INNER JOIN dbo.DimZeit z ON f.ZeitID = z.ZeitID
	INNER JOIN dbo.DimProdukt p ON f.ProduktID = p.ProduktID
	GROUP BY z.Jahr, z.Monat, p.Produktname
),
rnk AS (
	SELECT m.*,
		ROW_NUMBER() OVER (PARTITION BY m.Jahr, m.Monat ORDER BY m.Umsatz DESC) AS rn
	FROM m
)
SELECT Jahr, Monat, Produktname, Umsatz
FROM rnk
WHERE rn = 1
ORDER BY Jahr, Monat;