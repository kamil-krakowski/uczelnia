-- 1. Wyświetl listę zamówień (id, data, status) razem z imieniem i nazwiskiem klienta.
SELECT z.id AS zamowienie_id, z.data_zamowienia, z.status, k.imie, k.nazwisko
FROM zamowienia z
JOIN klienci k ON z.klient_id = k.id;

-- 2. Dla każdej kategorii wyświetl średnią cenę produktów w tej kategorii (GROUP BY, AVG).
SELECT k.nazwa AS kategoria, AVG(p.cena) AS srednia_cena
FROM kategorie k
JOIN produkty p ON k.id = p.kategoria_id
GROUP BY k.id, k.nazwa;

-- 3. Wyświetl 5 klientów, którzy wydali najwięcej łącznie (suma ilosc * cena_jednostkowa po wszystkich ich zamówieniach).
SELECT k.id, k.imie, k.nazwisko, SUM(pz.ilosc * pz.cena_jednostkowa) AS wydana_kwota
FROM klienci k
JOIN zamowienia z ON k.id = z.klient_id
JOIN pozycje_zamowien pz ON z.id = pz.zamowienie_id
GROUP BY k.id, k.imie, k.nazwisko
ORDER BY wydana_kwota DESC
LIMIT 5;

-- 4. Wyświetl kategorie, w których jest więcej niż 5 produktów (HAVING).
SELECT k.nazwa, COUNT(p.id) AS liczba_produktow
FROM kategorie k
JOIN produkty p ON k.id = p.kategoria_id
GROUP BY k.id, k.nazwa
HAVING COUNT(p.id) > 5;

-- 5. Wyświetl produkty, które nigdy nie zostały zamówione (LEFT JOIN + WHERE ... IS NULL, albo NOT IN).
SELECT p.*
FROM produkty p
LEFT JOIN pozycje_zamowien pz ON p.id = pz.produkt_id
WHERE pz.id IS NULL;

-- 6. Wyświetl liczbę zamówień per status (GROUP BY status).
SELECT status, COUNT(*) AS liczba_zamowien
FROM zamowienia
GROUP BY status;

-- 7. Znajdź pracownika, który obsłużył najwięcej zamówień.
SELECT p.id, p.imie, p.nazwisko, COUNT(z.id) AS liczba_obsluzonych_zamowien
FROM pracownicy p
JOIN zamowienia z ON p.id = z.pracownik_id
GROUP BY p.id, p.imie, p.nazwisko
ORDER BY liczba_obsluzonych_zamowien DESC
LIMIT 1;

-- 8. Wyświetl liczbę zamówień złożonych przez każdego klienta, łącznie z klientami, którzy nie mają żadnego zamówienia (LEFT JOIN + COUNT, pomyśl czy liczyć z.id czy kl.id).
SELECT k.id, k.imie, k.nazwisko, COUNT(z.id) AS liczba_zamowien
FROM klienci k
LEFT JOIN zamowienia z ON k.id = z.klient_id
GROUP BY k.id, k.imie, k.nazwisko;

-- 9. Wyświetl 5 kategorii z najwyższą łączną wartością sprzedaży (suma ilosc * cena_jednostkowa po produktach z danej kategorii, przez pozycje_zamowien → produkty → kategorie).
SELECT k.nazwa, SUM(pz.ilosc * pz.cena_jednostkowa) AS wartosc_sprzedazy
FROM kategorie k
JOIN produkty p ON k.id = p.kategoria_id
JOIN pozycje_zamowien pz ON p.id = pz.produkt_id
GROUP BY k.id, k.nazwa
ORDER BY wartosc_sprzedazy DESC
LIMIT 5;

-- 10 Wyświetl produkty droższe niż średnia cena w obrębie własnej kategorii (nie globalna średnia — dla każdej kategorii osobno).
SELECT p1.nazwa, p1.cena, p1.kategoria_id
FROM produkty p1
WHERE p1.cena > (
    SELECT AVG(p2.cena)
    FROM produkty p2
    WHERE p2.kategoria_id = p1.kategoria_id
);

-- 11. Wyświetl klientów, którzy nigdy nie złożyli zamówienia.
SELECT k.*
FROM klienci k
LEFT JOIN zamowienia z ON k.id = z.klient_id
WHERE z.id IS NULL;

-- 12. Wyświetl łączną liczbę sprzedanych sztuk per kategoria (przez trzy złączone tabele: pozycje_zamowien, produkty, kategorie).
SELECT k.nazwa, SUM(pz.ilosc) AS suma_sztuk
FROM kategorie k
JOIN produkty p ON k.id = p.kategoria_id
JOIN pozycje_zamowien pz ON p.id = pz.produkt_id
GROUP BY k.id, k.nazwa;

-- 13. Wyświetl pracowników, którzy obsłużyli mniej zamówień niż wynosi średnia liczba zamówień na pracownika — uwzględnij też tych, którzy nie obsłużyli żadnego (LEFT JOIN + HAVING + podzapytanie z AVG).
SELECT p.id, p.imie, p.nazwisko, COUNT(z.id) AS liczba_zamowien
FROM pracownicy p
LEFT JOIN zamowienia z ON p.id = z.pracownik_id
GROUP BY p.id, p.imie, p.nazwisko
HAVING COUNT(z.id) < (
    SELECT AVG(zam_count) 
    FROM (
        SELECT COUNT(z2.id) AS zam_count 
        FROM pracownicy p2 
        LEFT JOIN zamowienia z2 ON p2.id = z2.pracownik_id 
        GROUP BY p2.id
    ) 
);

-- 14. Wyświetl 3 produkty najczęściej kupowane, licząc liczbę wystąpień w pozycje_zamowien (nie sumę wartości sprzedaży).
SELECT p.id, p.nazwa, COUNT(pz.id) AS liczba_wystapien
FROM produkty p
JOIN pozycje_zamowien pz ON p.id = pz.produkt_id
GROUP BY p.id, p.nazwa
ORDER BY liczba_wystapien DESC
LIMIT 3;