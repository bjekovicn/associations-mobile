@guidelines/ARCHITECTURE.md

# Associations (Flutter)

Mobilna igra asocijacija. Ove instrukcije su obavezne. Kad se pravilo ne može
ispoštovati, stani i pitaj, ne zaobilazi ga. Zajednička pravila (arhitektura, kod,
dizajn sistem) su u `guidelines/ARCHITECTURE.md` (git submodule `flutter-guidelines`).
Na početku svake sesije: `git submodule update --init --remote guidelines`; ako se
pomjerio, projekat se prvo uskladi s novim pravilima (CI pada dok je submodule iza `main`). Ovdje su samo pravila specifična
za Asocijacije. Detalji: `docs/ARCHITECTURE_REVIEW.md` (istorija popravki slojeva) i
`docs/DESIGN_SYSTEM.md` (paleta i napomene o temi), `docs/MONETIZATION.md` (odluke o
reklamama, podsjetnicima i mjerenju).

## Feature-i i servisi

| Feature | Šta radi | Podaci |
|---|---|---|
| `associations` | pojmovi, kategorije, napredak igrača i promjena jezika (`ChangeLanguage`) | ObjectBox, puni se iz `assets/data/`; remote (`dio`) postoji ali se ne koristi |
| `stats` | broj odigranih partija | `shared_preferences` |
| `settings` | jezik, zvuk, tilt, opis pojma | `shared_preferences` |
| `review` | ocjena igre u prodavnici | `shared_preferences` |
| `reminder` | lokalna obavještenja (`flutter_local_notifications`) i odakle je igra otvorena | `shared_preferences` (prekidač i „dozvola tražena") |
| `ads` | interstitial i rewarded i njihov prihod | AdMob + UMP, ništa se ne čuva |
| `unlocks` | zaključane kategorije: šta je zaključano i otključavanje na 24 sata uz rewarded reklamu | `shared_preferences` (do kada je otključano, po jeziku) |
| `other_games` | kartica na početnom ekranu koja preporučuje Train Switcher (samo Android) | `shared_preferences` (zatvorena) |
| `policy` | vrijeme reklama i podsjetnika, prekidači kartice druge igre i zaključanih kategorija | Firebase Remote Config |
| `analytics` | događaji; ne zna ni za jedan drugi feature | Firebase Analytics |
| `feedback` | prijava greške u pojmu i prijedlozi | Firestore, anonimna prijava |
| `sound` | zvučni efekti; prekidač provjerava `GameBloc` | ništa |

`ui/home` prikazuje kategorije iz `app/associations`, podešavanja i prijedloge, `ui/game`
partiju i rezultate. Ekrani se otvaraju rutom (`AppRoute` u `ui/shared/navigation`), a
gradi ih `core/config/app_router.dart`.

Kategorije, pojmovi i punjenje baze su jedan feature: baza se mijenja u jednoj
transakciji (`SeedRepositoryImpl`), a pojam uvijek nosi svoju kategoriju. Verzija podataka
je `DatabaseVersionLocalService.CURRENT_DATA_VERSION`. Imena `@Entity` klasa se ne mijenjaju:
to su imena tabela u ObjectBox-u.

Remote repozitoriji (`*RemoteRepositoryImpl` i `data/services/remote/`, okruženje `remote` u injectable) ostaju svjesno, kao
dokaz rada sa backendom. Aplikacija se uvijek pokreće sa okruženjem `local`, pa je
registrovana samo jedna implementacija.

### Blocovi i ekrani

- `GameBloc` živi koliko i ruta partije. Ekran rezultata je zamijeni i dobije isti blok
  (`BlocProvider.value`).
- Globalni cubiti (`settings`, `feedback`, `review`, `reminder`) su u `ui/shared/state` i
  prave se jednom u `main.dart`.

## Reklame

- Interstitial samo kad društvo napusti ekran rezultata (`GameBloc.leaveResults`),
  nikad na startu runde. Vrijednosti i Remote Config ključevi: `docs/MONETIZATION.md`.
- Rewarded reklama postoji na jednom mjestu (`unlock_category`): otključava jednu zaključanu
  kategoriju na 24 sata. Bez odgledane reklame nema otključavanja, ni kad nema interneta.
  Nova rewarded mjesta tek uz odobrenje.
- Zaključana je polovina kategorija u svakom jeziku (`needsUnlock` u `assets/data/`). Partija bez
  izbora kategorija nikad ne uključuje zaključane (`RandomGameCategories`).
- Statistika: partija se broji (`gamesPlayed`) kad runda počne.

## Jezici

Interfejs: `sr`, `en`, `de`, `es`, `fr`, `it`, `no`. Novi ključ ide u sve `.arb` fajlove.

## Testovi

- Nova logika u blocu, cubit-u ili repozitoriju dolazi s testom. Test ide u `test/`.
- Prije commita: `./guidelines/tool/check_rules.sh`, `flutter analyze` (bez primjedbi) i
  `flutter test` (sve prolazi). Isto pokreće CI (`.github/workflows/ci.yml`).

## Git

- Ne komitovati `android/build/`.
