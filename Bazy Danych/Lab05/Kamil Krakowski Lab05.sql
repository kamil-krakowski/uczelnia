CREATE TABLE recenzje (
    id SERIAL PRIMARY KEY,
    produkt_id INTEGER NOT NULL REFERENCES produkty(id),
    klient_id INTEGER NOT NULL REFERENCES klienci(id),
    ocena INTEGER,
    recenzja TEXT
);

ALTER TABLE recenzje
ADD CONSTRAINT ocena_zakres CHECK (ocena BETWEEN 1 AND 5);

ALTER TABLE recenzje
ADD CONSTRAINT unikalna_recenzja_klient_produkt UNIQUE (klient_id, produkt_id);

ALTER TABLE recenzje
ADD COLUMN data_dodania DATE DEFAULT CURRENT_DATE;

ALTER TABLE recenzje
ALTER COLUMN recenzja TYPE VARCHAR(500);

ALTER TABLE recenzje
RENAME COLUMN recenzja TO komentarz;

INSERT INTO recenzje (produkt_id, klient_id, ocena)
VALUES (1, 1, 6);

/*
TRESC BLEDU

ERROR:  new row for relation "recenzje" violates check constraint "ocena_zakres"
Failing row contains (1, 1, 1, 6, null, 2026-11-24). 

SQL state: 23514
Detail: Failing row contains (1, 1, 1, 6, null, 2026-11-24).
*/

INSERT INTO recenzje (produkt_id, klient_id, ocena)
VALUES (1, 1, 5);

INSERT INTO recenzje (produkt_id, klient_id, ocena)
VALUES (1, 1, 4);

/*
TRESC BLEDU

ERROR:  duplicate key value violates unique constraint "unikalna_recenzja_klient_produkt"
Key (klient_id, produkt_id)=(1, 1) already exists. 

SQL state: 23505
Detail: Key (klient_id, produkt_id)=(1, 1) already exists.
*/

/* normalizacja */

CREATE TABLE klienci_3nf (
    id SERIAL PRIMARY KEY,
    imie VARCHAR(50) NOT NULL,
    nazwisko VARCHAR(50) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    miasto VARCHAR(100)
);

CREATE TABLE produkty_3nf (
    id SERIAL PRIMARY KEY,
    nazwa VARCHAR(150) NOT NULL,
    kategoria VARCHAR(100) NOT NULL,
    cena NUMERIC(10,2) NOT NULL
);

CREATE TABLE sprzedaz_3nf (
    id SERIAL PRIMARY KEY,
    klient_id INTEGER NOT NULL REFERENCES klienci_3nf(id),
    produkt_id INTEGER NOT NULL REFERENCES produkty_3nf(id),
    data_sprzedazy DATE NOT NULL,
    ilosc INTEGER NOT NULL
);

INSERT INTO klienci_3nf (imie, nazwisko, email, miasto)
SELECT DISTINCT
    klient_imie,
    klient_nazwisko,
    klient_email,
    klient_miasto
FROM sprzedaz_flat;

INSERT INTO produkty_3nf (nazwa, kategoria, cena)
SELECT DISTINCT
    produkt_nazwa,
    produkt_kategoria,
    produkt_cena
FROM sprzedaz_flat;

INSERT INTO sprzedaz_3nf (klient_id, produkt_id, data_sprzedazy, ilosc)
SELECT
    k.id,
    p.id,
    sf.data_sprzedazy,
    sf.ilosc
FROM sprzedaz_flat sf
JOIN klienci_3nf k
    ON k.email = sf.klient_email
JOIN produkty_3nf p
    ON p.nazwa = sf.produkt_nazwa
   AND p.kategoria = sf.produkt_kategoria
   AND p.cena = sf.produkt_cena;

   /*
    Normalizacja tej tabeli powoduje pozbycie się problemu:
    1. anomali w trakcie aktualizacji danych, gdzie trzebaby zmieniać 1 dane w wielu miejscach. 
    2. anomali w trakcie usuwania danych, gdzie usunięcie 1 rzeczy mogłoby nieodwracalnie usunąć inne dane. 
    3. anomali w trakcie wstawiania danych, gdzie istnieje możliwość dodania nowego klienta bez konieczności rejestrowania w tym samym momencie transakcji sprzedaży.
   */