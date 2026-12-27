# Monetizacija Asocijacija: odluke i plan (Faza 3)

Opšta pravila su u `guidelines/docs/monetization.md` i `monetization-playbook.md`.
Ovdje su samo odluke za Asocijacije: šta je u kodu, sa kojim vrijednostima i šta
slijedi. Prethodne faze (UMP, preload, bez reklame u prvoj partiji) su u dokumentu
„Monetizacija Asocijacija i Train Switchera — Faze 1–2".

## Polazni brojevi (novembar 2026)

| Metrika | Vrijednost |
|---|---|
| DAU | ≈ 76 (vikend ≈ 101, radni dan ≈ 66) |
| MAU | ≈ 1.300, raste |
| Prihod po DAU | ≈ 0,005 USD dnevno |
| Interstitiala po DAU | ≈ 2,8 dnevno |
| eCPM interstitial / baner | ≈ 1,3 USD / 0,14 USD |
| Zarada po zemljama | Srbija 70%, BiH 18%, Crna Gora 4%, EEA ≈ 7% |
| Vikend naspram radnog dana | ≈ 2,2× |

Zaključak: igra živi od interstitiala i od društava vikendom. Igrač vrijedi par
centi mjesečno, pa je zadržavanje (da se društvo vrati sljedeći vikend) vrjednije
od još jedne reklame večeras.

## U kodu (verzija 2.2.0)

### Interstitial

- Prikazuje se kad društvo **napusti ekran rezultata** (dugme „Nazad" ili sistemsko
  nazad), nikad na „Start" i nikad usred runde. Prekinuta runda nema reklamu.
- Učestalost (odluka 27. 12. 2026, prije toga poslije svake partije): bez reklame poslije
  prve dvije partije, zatim poslije svake druge (3, 5, 7…), uz najmanje 120 s razmaka.
- Sve tri vrijednosti su u Remote Configu:

| Ključ | Podrazumijevano | Dozvoljeno |
|---|---|---|
| `inter_first_after_games` | 1 | 1–10 |
| `inter_every_games` | 2 | 1–4 |
| `inter_min_gap_s` | 120 | 60–600 |

- Ne prikazuje se ni u prvih `inter_min_gap_s` sekundi poslije rewarded reklame.

### Zaključane kategorije (rewarded)

- Odluka 27. 12. 2026: polovina kategorija je zaključana (srpski 14 od 28, ostali jezici 9 od
  19). Oznaka je `needsUnlock` u `assets/data/associations_seed_*.json`.
- Jedna rewarded reklama, odgledana do kraja, otključava jednu kategoriju na **24 sata**. To piše
  iznad liste kategorija, u ponudi i na dugmetu, a na otključanoj kategoriji piše do kada važi.
- Drugog načina nema: ako reklama nije dostupna (nema interneta), kategorija ostaje zaključana i
  igrač dobija poruku da pokuša ponovo.
- Partija bez izbora kategorija koristi samo one koje su u tom trenutku otključane.
- Otključavanje važi za jezik na kojem je kategorija otključana.
- ID reklamne jedinice je `REWARDED_ID` u `.env` (GitHub secret `REWARDED_ID`).

| Ključ | Podrazumijevano | Dozvoljeno |
|---|---|---|
| `category_locks_on` | 1 | 0–1 (0 otključava sve kategorije svima) |

### Podsjetnici

- Dolaze samo igraču koji ne otvara igru, u 18h po lokalnom vremenu, poslije
  **3, 7, 14, 20, 28, 39, 55, 77, 108, 151…** dana. Prva tri se udvostručavaju, a
  svaki sljedeći je ×1,4 od prethodnog. Broj nije ograničen; unaprijed se planira
  sve što pada u naredne 2 godine (14 podsjetnika).
- Svaka posjeta (start ili povratak u aplikaciju) briše sve i planira ponovo od tog
  dana. Igrač koji redovno igra nikad ne dobije podsjetnik.
- Dozvola za obavještenja (Android 13+) se traži jednom, kad društvo izađe sa
  rezultata 3. partije, ili kad igrač uključi podsjetnike u podešavanjima. Nikad se
  ne traži u partiji u kojoj se nudi ocjena igre.
- Prekidač „Podsetnici za igru" u podešavanjima je podrazumijevano uključen.
- Tekstovi su na jeziku igre: tri poziva na igru koji se smjenjuju, bez lažne hitnosti.

| Ključ | Podrazumijevano | Dozvoljeno |
|---|---|---|
| `reminder_first_after_days` | 3 | 2–7 |
| `reminder_growth_pct` | 140 | 125–200 |
| `reminder_hour` | 18 | 10–21 |
| `reminders_on` | 1 | 0–1 |

### Kartica za Train Switcher

- Na početnom ekranu, ispod dugmeta „Počni igru“, stoji kartica koja preporučuje našu
  drugu igru i otvara je na Google Playu. Nije AdMob reklama i ništa ne košta.
- Kartica je jedan nizak red u okviru kao dugme za igru.
- Igrač je zatvara na ×, i tada se na tom telefonu više ne pojavljuje.
- Za sve se gasi ključem `other_game_card_on` = 0 u Remote Configu (vrijedi od narednog
  pokretanja igre).
- Link nosi `referrer` (`utm_source=associations`), pa se u Play Consoleu Train Switchera
  vidi koliko je instalacija došlo sa kartice.

| Ključ | Podrazumijevano | Dozvoljeno |
|---|---|---|
| `other_game_card_on` | 1 | 0–1 |

### Mjerenje

| Događaj | Kada | Parametri |
|---|---|---|
| `game_start` | runda počinje | `game_n`, `seconds`, `categories` |
| `game_end` | runda istekne | `game_n`, `duration_s`, `correct`, `incorrect` |
| `inter_result` | izlazak sa rezultata | `result`: shown, not_due, not_ready, off |
| `ad_paid` | prihod svakog prikaza | `format`, `place` (`game_end`, `unlock_category`), `value_micros`, … |
| `reward_offer` | otvorena je ponuda za otključavanje | `place`, `ready` |
| `reward_tap` | igrač je prihvatio ponudu | `place`, `ready` |
| `reward_done` | rewarded reklama je zatvorena | `place`, `earned` |
| `app_open_source` | start ili dodir podsjetnika | `source`: icon, reminder |
| `notification_permission` | odgovor na dozvolu | `granted` |
| `other_game_shown` | kartica je na ekranu pri startu | |
| `other_game_open` | dodir kartice, otvara se Play | |
| `other_game_close` | igrač je zatvorio karticu | |

Svojstvo korisnika `games_bucket`: `1-5`, `6-20`, `21-100`, `100+`.

## Sljedeći koraci, po vrijednosti

1. **Četiri sedmice samo mjeriti.** Bez novih izmjena reklama, da dobijemo osnovu:
   prihod po DAU, `not_ready` udio, D1/D7 i koliko igrača vrati podsjetnik.
2. **Medijacija: Unity adapter.** Unity je već izvor u AdMob medijaciji, ali bez
   adaptera u aplikaciji nikad ne pobjeđuje (145 zahtjeva, 0 prikaza). Dodati
   `gma_mediation_unity` i porediti eCPM 2 sedmice prije i poslije. Ovo je jedina
   stavka koja diže cijenu svakog prikaza bez ijedne reklame više.
3. **A/B test učestalosti:** `inter_every_games` 1 naspram 2. Cilj je prihod, a D7 je
   zaštita. Traje cijele sedmice (najmanje 3), jer igra živi vikendom. Sa ≈ 1.300 MAU
   vidi se samo razlika od ≈ 30% ili više.
4. **Rewarded, tek uz odobrenje** (prototip prvo, po pravilima): „▶ 3 runde bez
   reklama" na ekranu rezultata, kad bi sljedeći izlazak imao reklamu. Zamjenjuje do 3
   interstitiala jednom rewarded reklamom, pa ide samo kao A/B test sa ukupnim
   prihodom kao ciljem.
5. **Odloženo (odluka 9. 12. 2026):** kupovina u aplikaciji („Premium" bez reklama, sa
   svim kategorijama). Igra ostaje besplatna. Zaključane kategorije su uvedene 27. 12. 2026.
6. **Ne radimo:** baner (eCPM 0,14 USD, već isproban), app open reklame (društvo
   se vraća telefonu usred večeri), reklame na startu ili tokom runde, i više
   podsjetnika od formule.
