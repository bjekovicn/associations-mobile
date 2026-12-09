@guidelines/ARCHITECTURE.md

# Associations (Flutter)

Mobilna igra asocijacija. Ove instrukcije su obavezne. Kad se pravilo ne može
ispoštovati, stani i pitaj, ne zaobilazi ga. Zajednička pravila (arhitektura, kod,
dizajn sistem) su u `guidelines/ARCHITECTURE.md` (git submodule `flutter-guidelines`).
Na početku svake sesije: `git submodule update --init --remote guidelines`; ako se
pomjerio, projekat se prvo uskladi s novim pravilima (CI pada dok je submodule iza `main`). Ovdje su samo pravila specifična
za Asocijacije. Detalji: `docs/ARCHITECTURE_REVIEW.md` (istorija popravki slojeva) i
`docs/DESIGN_SYSTEM.md` (paleta i napomene o temi).

## Feature-i i servisi

Feature-i u `app/`: ads, analytics, associations, categories, feedback, review, seed, settings, sound.

Podaci su u lokalnoj **ObjectBox** bazi. Remote sloj (`dio`) i Firebase (prijave i
feedback, Analytics za `ad_paid`) postoje. Remote repozitoriji ostaju svjesno, kao dokaz rada sa backendom.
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

## Jezici

Interfejs: `sr`, `en`, `de`, `es`, `fr`, `it`, `no`. Novi ključ ide u sve `.arb` fajlove.

## Testovi

- Nova logika u blocu, cubit-u ili repozitoriju dolazi s testom. Test ide u `test/`.
- Prije commita: `./guidelines/tool/check_rules.sh`, `flutter analyze` (bez primjedbi) i
  `flutter test` (sve prolazi). Isto pokreće CI (`.github/workflows/ci.yml`).

## Git

- Ne komitovati `android/build/`.
