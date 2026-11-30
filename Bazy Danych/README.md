dobra tutaj projekt bazy danych.

może to i głupie, ale patrząc na to, że teraz dość mocno siedzę w DBD (dead by daylight) to będę robił bazę danych opierając się o rzeczy z tej gry.
w sumie miałem wypisać tylko temat, ale dla siebie, żebym nie zapomniał co mam zrobić na święta :)
TABELE 
`characters (id, name, role)` — postacie z gry z określonym typem (`survivor` lub `killer`) oraz unikalną nazwą w ramach roli.
`perks (id, character_id, name, description)` — perki przypisane do konkretnej postaci (relacja 1:N: jedna postać posiada 3 swoje unikalne perki).
`status_effects (id, name)` — efekty statusu (np. Haste, Hindered, Exhausted, Exposed).
`perk_status_effects (perk_id, status_effect_id)` — tabela łącząca (relacja N:M między perkami a efektami statusu).
`builds (id, name, character_id, description)` — gotowe buildy (opcjonalnie powiązane z postacią).
`build_perks (build_id, perk_id, slot)` — tabela łącząca (relacja N:M między buildami a perkami, z ograniczeniem slotu 1–4 i unikalnością perka w obrębie jednego buildu).

generalnie to jest plan, opis zrobiony 30.11 więc zakładam że za miesiąc będę coś próbował, wtedy sobie sam podziękuje, że to zapisałem 
