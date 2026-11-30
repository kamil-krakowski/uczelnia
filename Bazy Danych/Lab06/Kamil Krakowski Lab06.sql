/* ZADANIE 1 */

UPDATE produkty
SET ilosc_magazyn = ilosc_magazyn + 50
WHERE kategoria_id = 1;

/* ZADANIE 2 */

DELETE FROM pozycje_zamowien pz
USING zamowienia z
WHERE pz.zamowienie_id = z.id
  AND pz.ilosc = 1
  AND z.data_zamowienia < CURRENT_DATE - INTERVAL '180 days';

/* ZADANIE 3 */

BEGIN;

INSERT INTO zamowienia (klient_id, pracownik_id, data_zamowienia, status)
VALUES (1, 1, CURRENT_DATE, 'nowe');

INSERT INTO pozycje_zamowien (zamowienie_id, produkt_id, ilosc, cena_jednostkowa)
VALUES (currval(pg_get_serial_sequence('zamowienia', 'id')), 1, 2, 49.99);

INSERT INTO pozycje_zamowien (zamowienie_id, produkt_id, ilosc, cena_jednostkowa)
VALUES (currval(pg_get_serial_sequence('zamowienia', 'id')), 2, 1, 129.00);

COMMIT;

/* ZADANIE 4 */

SELECT DISTINCT k.id, k.imie, k.nazwisko
FROM klienci k
JOIN zamowienia z ON k.id = z.klient_id;

DELETE FROM klienci
WHERE id = 1;

/* Baza odrzuciła usunięcie klienta o id = 1, ponieważ w tabeli zamowienia istnieją powiązane z nim rekordy chronione kluczem obcym zamowienia_klient_id_fkey bez kaskadowego usuwania. */

/* ZADANIE 5 */

CREATE TABLE autorzy_lab (
    id SERIAL PRIMARY KEY,
    nazwa VARCHAR(100) NOT NULL
);

CREATE TABLE ksiazki_cascade_lab (
    id SERIAL PRIMARY KEY,
    autor_id INTEGER REFERENCES autorzy_lab(id) ON DELETE CASCADE,
    tytul VARCHAR(150) NOT NULL
);

CREATE TABLE ksiazki_setnull_lab (
    id SERIAL PRIMARY KEY,
    autor_id INTEGER REFERENCES autorzy_lab(id) ON DELETE SET NULL,
    tytul VARCHAR(150) NOT NULL
);

INSERT INTO autorzy_lab (nazwa) VALUES ('Autor A'), ('Autor B');

INSERT INTO ksiazki_cascade_lab (autor_id, tytul) VALUES (1, 'Książka Cascade 1');
INSERT INTO ksiazki_setnull_lab (autor_id, tytul) VALUES (2, 'Książka SetNull 1');

DELETE FROM autorzy_lab WHERE id = 1;
DELETE FROM autorzy_lab WHERE id = 2;

SELECT * FROM ksiazki_cascade_lab;
SELECT * FROM ksiazki_setnull_lab;

/*
ON DELETE CASCADE automatycznie usuwa powiązane wiersze podrzędne z ksiazki_cascade_lab, 
natomiast 
ON DELETE SET NULL pozostawia wiersz w ksiazki_setnull_lab, ale ustawia jego autor_id na NULL
*/

/* ZADANIE 6 */

UPDATE zamowienia
SET status = 'w realizacji'
WHERE status = 'nowe'
  AND data_zamowienia < CURRENT_DATE - INTERVAL '7 days';

/* ZADANIE 7 */

DELETE FROM pozycje_zamowien pz
USING produkty p
WHERE pz.produkt_id = p.id
  AND p.ilosc_magazyn < 5;

/* DELETE 65 */ 

/*
nie jest to bezpieczne działanie w systemie produkcyjnym, 
ponieważ bieżący stan magazynowy (ilosc_magazyn < 5) nie odzwierciedla historii sprzedaży z przeszłości i może bezpowrotnie usunąć historyczne pozycje zamówień tylko dlatego, 
że towar akurat się wyprzedaje.
*/

/* ZADANIE 8 */

BEGIN;

INSERT INTO zamowienia (klient_id, pracownik_id, data_zamowienia, status)
VALUES (1, 1, CURRENT_DATE, 'nowe');

INSERT INTO pozycje_zamowien (zamowienie_id, produkt_id, ilosc, cena_jednostkowa)
VALUES (currval(pg_get_serial_sequence('zamowienia', 'id')), 1, 1, 25.00);

COMMIT;

/* COMMIT */

BEGIN;

INSERT INTO zamowienia (klient_id, pracownik_id, data_zamowienia, status)
VALUES (1, 1, CURRENT_DATE, 'nowe');

INSERT INTO pozycje_zamowien (zamowienie_id, produkt_id, ilosc, cena_jednostkowa)
VALUES (currval(pg_get_serial_sequence('zamowienia', 'id')), 999999, 1, 25.00);

ROLLBACK;

/* 
ERROR:  insert or update on table "pozycje_zamowien" violates foreign key constraint "pozycje_zamowien_produkt_id_fkey"
Key (produkt_id)=(999999) is not present in table "produkty". 

SQL state: 23503
Detail: Key (produkt_id)=(999999) is not present in table "produkty".
*/

/* opis do zadań 2-3

Transakcja działa jak paczka – albo zapisuje się wszystko naraz (COMMIT), albo w razie błędu nic się nie zapisuje (ROLLBACK), 
więc w bazie nie zostaje np. samo zamówienie bez pozycji. 
Klucz obcy (FOREIGN KEY) pilnuje, żeby w bazie nie było pustych lub błędnych powiązań i nie pozwala usunąć głównego rekordu, 
jeśli coś z niego jeszcze korzysta. Przy usuwaniu rekordu nadrzędnego ON DELETE CASCADE kasuje też powiązane wiersze podrzędne, 
a ON DELETE SET NULL zostawia je, tylko wpisuje w nich NULL.

*/