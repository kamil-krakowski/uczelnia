CREATE TABLE listy_zyczen (
    id SERIAL PRIMARY KEY,
    klient_id INTEGER NOT NULL REFERENCES klienci(id),
    nazwa VARCHAR(120) NOT NULL,
    data_utworzenia DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE pozycje_listy_zyczen (
    lista_id INTEGER NOT NULL REFERENCES listy_zyczen(id) ON DELETE CASCADE,
    produkt_id INTEGER NOT NULL REFERENCES produkty(id),
    data_dodania DATE NOT NULL DEFAULT CURRENT_DATE,
    priorytet INTEGER NOT NULL DEFAULT 1,
    PRIMARY KEY (lista_id, produkt_id)
);
INSERT INTO listy_zyczen (klient_id, nazwa, data_utworzenia) VALUES
(1, 'Lista główna', '2026-10-01'),
(1, 'Na prezent', '2026-10-15'),
(2, 'Do kupienia w tym miesiącu', '2026-11-02'),
(3, 'Ulubione sprzęty', '2026-11-10'),
(4, 'Lista zimowa', '2026-11-18');

INSERT INTO pozycje_listy_zyczen (lista_id, produkt_id, data_dodania, priorytet) VALUES
(1, 1, '2026-10-01', 1),
(1, 2, '2026-10-02', 2),
(2, 3, '2026-10-15', 1),
(3, 1, '2026-11-02', 2),
(3, 4, '2026-11-05', 1),
(4, 2, '2026-11-10', 1),
(5, 5, '2026-11-18', 3);

INSERT INTO pozycje_listy_zyczen (lista_id, produkt_id, priorytet)
VALUES (1, 999999, 1);

/*
 ERROR:  insert or update on table "pozycje_listy_zyczen" violates foreign key constraint "pozycje_listy_zyczen_produkt_id_fkey"
Key (produkt_id)=(999999) is not present in table "produkty". 

SQL state: 23503
Detail: Key (produkt_id)=(999999) is not present in table "produkty".
*/

SELECT
    k.imie,
    k.nazwisko,
    lz.nazwa AS nazwa_listy,
    p.nazwa AS produkt,
    p.cena,
    plz.priorytet
FROM pozycje_listy_zyczen plz
JOIN listy_zyczen lz ON plz.lista_id = lz.id
JOIN klienci k ON lz.klient_id = k.id
JOIN produkty p ON plz.produkt_id = p.id
ORDER BY k.nazwisko, lz.nazwa, plz.priorytet;