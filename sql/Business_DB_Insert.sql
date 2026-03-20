-- Produktkategorien
INSERT INTO dbo.Produktkategorie (Kategoriename) VALUES
(N'USB Novelties'),
(N'Mugs'),
(N'Clothing');

-- Produkte
INSERT INTO dbo.Produkt (Produktname, KategorieID) VALUES
(N'USB missile launcher (Green)', 1),
(N'DBA joke mug – White',        2),
(N'DBA joke mug – Black',        2),
(N'Company T-Shirt L',           3),
(N'Company Hoodie XL',           3);

-- Lager
INSERT INTO dbo.Lager (Lagername) VALUES
(N'L-1'), (N'K-9'), (N'J-12');

-- Lagerbestand
INSERT INTO dbo.Lagerbestand (LagerID, ProduktID, VerfuegbareMenge) VALUES
(1, 1, 500),
(1, 2, 800),
(2, 3, 300),
(2, 4, 200),
(3, 5, 150);

-- Kunden
INSERT INTO dbo.Kunde (Name, Strasse, Stadt, Bundesstaat) VALUES
(N'Contoso Ltd.',   N'Main St 1',    N'Seattle',   N'WA'),
(N'Northwind AG',   N'Bahnhofstr.7', N'Zürich',    N'ZH'),
(N'Fabrikam GmbH',  N'Ring 12',      N'Berlin',    N'BE'),
(N'Adventure SA',   N'Rue 5',        N'Geneva',    N'GE'),
(N'Wingtip Toys',   N'1st Ave 10',   N'New York',  N'NY');

-- Verkäufer
INSERT INTO dbo.Verkaeufer (Vorname, Nachname, Email, Telefon) VALUES
(N'Anna',  N'Schmidt',  N'anna.schmidt@example.com',  N'+49 30 123456'),
(N'Peter', N'Meier',    N'peter.meier@example.com',   N'+49 30 234567'),
(N'Julia', N'Keller',   N'julia.keller@example.com',  N'+49 30 345678');

-- Verkaufsaufträge
INSERT INTO dbo.Verkaufsauftrag (Datum, Umsatz, KundenID, VerkaeuferID) VALUES
('2025-01-10',  249.90, 1, 1),
('2025-01-12',  129.90, 2, 2),
('2025-02-03',  399.80, 3, 1),
('2025-02-15',  159.90, 4, 3),
('2025-03-01',  289.90, 5, 2);

-- Bestelldetails
-- VA 1
INSERT INTO dbo.Bestelldetail (Menge, Einzelpreis, AuftragsID, ProduktID) VALUES
(3,  49.90, 1, 1),
(2,  50.00, 1, 2);

-- VA 2
INSERT INTO dbo.Bestelldetail (Menge, Einzelpreis, AuftragsID, ProduktID) VALUES
(1, 79.90, 2, 3),
(1, 50.00, 2, 2);

-- VA 3
INSERT INTO dbo.Bestelldetail (Menge, Einzelpreis, AuftragsID, ProduktID) VALUES
(2,  99.95, 3, 4),
(2, 100.00, 3, 5);

-- VA 4
INSERT INTO dbo.Bestelldetail (Menge, Einzelpreis, AuftragsID, ProduktID) VALUES
(1, 59.90, 4, 3);

-- VA 5
INSERT INTO dbo.Bestelldetail (Menge, Einzelpreis, AuftragsID, ProduktID) VALUES
(1,  89.90, 5, 5),
(2, 100.00, 5, 4);
