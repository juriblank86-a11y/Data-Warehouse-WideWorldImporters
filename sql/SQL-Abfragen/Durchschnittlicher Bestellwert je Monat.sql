WITH order_value AS (
  SELECT 
      f.BestellID,
      z.Jahr,
      z.Monat,
      SUM(f.Umsatz) AS Auftragswert
  FROM dbo.FaktBestellung f
  JOIN dbo.DimZeit z ON f.ZeitID = z.ZeitID
  GROUP BY f.BestellID, z.Jahr, z.Monat
)
SELECT 
    Jahr,
    Monat,
    ROUND(AVG(Auftragswert),2) AS DurchschnittlicherBestellwert
FROM order_value
GROUP BY Jahr, Monat
ORDER BY Jahr, Monat;
