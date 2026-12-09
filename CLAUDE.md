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

Feature-i u `app/`: ads, analytics, associations, categories, feedback, policy, reminder, review,
seed, settings, sound.

Podaci su u lokalnoj **ObjectBox** bazi. Remote sloj (`dio`) i Firebase (prijave i
feedback, Analytics, Remote Config za vrijeme reklama i podsjetnika u `policy`) postoje.
Podsjetnici (`reminder`) su lokalna obavještenja (`flutter_local_notifications`), a
prekidač i „dozvola tražena" su u `shared_preferences`. Remote repozitoriji ostaju svjesno, kao dokaz rada sa backendom.
Feature-i sa oba izvora koriste `data/local/` i `data/remote/`.

### Izuzeci za `core`

Pored composition roota, `core` smije da importuje feature `data` samo u:

- `core/network/dio_network_module.dart` (remote servisi),
- `core/storage/object_box_module.dart` (generisani `objectbox.g.dart`).

Isti spisak je u `tool/core_exceptions.txt` (čita ga `check_rules.sh`). Ne dodavati nove.

### Blocovi i ekrani

- `getIt` u UI-ju: samo `main.dart` i `home_screen.dart` (kreiranje `GameBloc`).
- Nema zavisnosti `ui/game` na `ui/home` (i obrnuto), osim kreiranja bloka u
  `home_screen.dart`.

## Reklame

- Interstitial samo kad društvo napusti ekran rezultata (`GameBloc.leaveResults`),
  nikad na startu runde. Vrijednosti i Remote Config ključevi: `docs/MONETIZATION.md`.
- Rewarded reklama za sada nema i ne daje ništa. Nova rewarded mjesta tek uz odobrenje.
- Statistika: partija se broji (`gamesPlayed`) kad runda počne.

## Jezici

Interfejs: `sr`, `en`, `de`, `es`, `fr`, `it`, `no`. Novi ključ ide u sve `.arb` fajlove.

## Testovi

- Nova logika u blocu, cubit-u ili repozitoriju dolazi s testom. Test ide u `test/`.
- Prije commita: `./guidelines/tool/check_rules.sh`, `flutter analyze` (bez primjedbi) i
  `flutter test` (sve prolazi). Isto pokreće CI (`.github/workflows/ci.yml`).

## Git

- Ne komitovati `android/build/`.
