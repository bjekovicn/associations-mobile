# Associations (Flutter)

Mobilna igra asocijacija. Ove instrukcije su obavezne. Kad se pravilo ne može
ispoštovati, stani i pitaj, ne zaobilazi ga. Detalji: `docs/ARCHITECTURE_REVIEW.md`
(slojevi i zavisnosti) i `docs/DESIGN_SYSTEM.md` (boje i tipografija).

## Arhitektura

Smjer zavisnosti je jednosmjeran i ne smije se obrnuti:

```
ui  ->  domain  <-  data
          ^
         core (samo infrastruktura, ne zna za feature-e)
```

```
lib/
  app/<feature>/domain/   entiteti, apstraktni repozitoriji
  app/<feature>/data/     implementacije (local/ i remote/: models, mappers, sources, repositories)
  core/                   config, DI, error_handling, network, storage, theme, extensions, gen
  ui/<feature>/           screens/, widgets/, state/
  ui/shared/              screens/, widgets/ koje dijele feature-i
```

Feature-i u `app/`: ads, associations, categories, feedback, review, seed, settings, sound.

### Pravila slojeva

- **`ui`** importuje samo `app/*/domain` i `core` (helperi, extensions, theme, gen, config).
  Nikad `app/*/data`, ni pakete infrastrukture (`dio`, `objectbox`, `cloud_firestore`,
  `shared_preferences`, `google_mobile_ads`, `in_app_review`, `url_launcher`).
- **`domain`** importuje samo sebe, `fpdart` i `core/error_handling/failure.dart`. Nikad
  Flutter, `dio`, ObjectBox, Firebase, `ui` ni `data`. Nema UI stanja u entitetima.
- **`data`** implementira `domain` interfejse. Ne zna za `ui`. Repozitorij vraća
  `Either<Failure, T>`, izuzetke mapira kroz `FailureMapper.fromException`.
- **`core`** ne importuje `ui`, `domain` ni feature `data`. Poznati izuzeci: composition
  root (`dependencies_config.dart`), `dio_network_module.dart` (remote servisi) i
  `object_box_module.dart` (generisani `objectbox.g.dart`). Ne dodavati nove.
- Dependency injection: `injectable` + `get_it`. `getIt` se zove samo u `main.dart` i
  tamo gdje se kreira `GameBloc` (`home_screen.dart`). Widgeti ne zovu `getIt`.
  Widgeti koriste `context.read/watch/select`.
- Prije importa iz `core/` ili `data/` u `ui/` (ili `core/` u `domain/`) pitaj se
  postoji li domain interfejs koji to izražava. Ako ne postoji, napravi ga.
- Poslovne operacije žive u repozitoriju ili bloc/cubit-u, nikad u widgetu.
- Nema zavisnosti `ui/game` na `ui/home` (i obrnuto), osim kreiranja bloka u
  `home_screen.dart`. Zajedničko stanje i widgeti idu u `ui/shared`.

### State management

- `flutter_bloc`. Blocovi i cubiti žive u `ui/<feature>/state/<ime>/`
  (npr. `state/game/game_bloc.dart`, `game_event.dart`, `game_state.dart`).
- Svaki state tip ima svoj folder. Ne miješati fajlove različitih tipova u istom folderu.

## Pravila koda

- **Uvijek zagrade za blok.** `if`, `else`, `for`, `while` nikad bez `{ }`, ni za jedan
  `return`. Ispravno: `if (x) {\n  return;\n}`. Zabranjeno: `if (x) return;`.
  Izuzetak su collection `if`/`else` unutar lista widgeta.
- Zabranjene su metode koje vraćaju widgete (`_buildX`). Koristi se posebna widget klasa.
- **Nikad privatni widgeti.** Nema `class _Nesto extends StatelessWidget` ni
  `StatefulWidget`, ni u istom fajlu sa drugim widgetom. Svaki widget je javna klasa
  u svom fajlu (jedan widget po fajlu). Jedini izuzetak je `State` klasa
  StatefulWidget-a (`_NestoState`), koja ostaje u fajlu svog widgeta.
- Nema `Color(0x...)` ni `Colors.xxx` (osim `transparent`) izvan `lib/core/theme/`.
  Nema `fontSize`, `fontWeight`, `TextStyle(...)` u widgetima. Koristi `context.colors`
  i `context.textStyles`. Nove boje: `AppPalette` -> `AppColors` -> widget.
- Tekstovi kroz lokalizaciju (`context.l10n`), ne hardkodirani stringovi.
- Redoslijed importa: prvo `dart:`, zatim paketi (`package:`), pa tek onda fajlovi iz
  projekta sa skraćenim putanjama (`'/ui/...'`, `'/app/...'`, `'/core/...'`), nikad
  relativni (`'../'`) ni `package:associations/`. Izuzetak: `test/` koristi
  `package:associations/`, jer skraćena putanja tamo ne radi.
- Generisane fajlove (`*.g.dart`, `*.config.dart`, `core/gen/`) ne uređivati ručno.
  Regeneriši (`dart run build_runner build`).

## Organizacija fajlova

- `screens/` i `widgets/` su odvojeni. Ne miješati ih u istom folderu.
- Podfolder je opravdan samo kad ima **više od jednog fajla**. Folder sa jednim
  fajlom se ne pravi, fajl ostaje u roditeljskom folderu.
- Widgeti se grupišu po namjeni (npr. `active/`, `overlays/`, `inputs/`, `status/`).
- Novi `shared` widget ide u `ui/shared/widgets/`, samo ako ga koriste bar dva feature-a.

## Testovi

- Nova logika u blocu, cubit-u ili repozitoriju dolazi s testom. Test ide u `test/`.
- Prije commita: `flutter analyze` (bez primjedbi) i `flutter test` (sve prolazi).

## Provjere (pokreni prije commita kad diraš slojeve ili UI)

```
# ui ne smije u data
grep -rn "app/[a-z_]*/data" lib/ui
# domain ne smije u ui/data ni u infrastrukturu
grep -rnE "/ui/|/data/|package:(flutter|dio|objectbox|cloud_firestore)" lib/app/*/domain
# core ne smije u ui/domain
grep -rnE "/ui/|app/[a-z_]*/domain" lib/core --include=*.dart | grep -vE "/gen/|\.config\.dart"
# relativni i package:associations importi u lib
grep -rnE "^import '(\.|package:associations)" lib | grep -v "\.config\.dart"
# privatni widgeti (svaki widget je javna klasa u svom fajlu)
grep -rnE "^class _[A-Za-z0-9]+ extends (StatelessWidget|StatefulWidget)" lib --include=*.dart | grep -v "/gen/"
# if/for/while bez zagrada
grep -rnE "^\s*(if|for|while)\s*\(.*\)\s*[^{ ].*;\s*$" lib
# boje i tipografija
grep -rnE "Color\(0x|Colors\.[a-zA-Z]+" lib | grep -vE "Colors\.transparent|/gen/|core/theme/|firebase_options"
grep -rnE "fontSize:|fontWeight:|(^|[^a-zA-Z])TextStyle\(|letterSpacing" lib | grep -vE "/gen/|core/theme/"
```

## Git

- Commit poruke kratke, malim slovima, opisuju šta se promijenilo.
- Ne komitovati `android/build/`.
