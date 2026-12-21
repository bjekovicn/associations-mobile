# Architecture review: greške u slojevima i zavisnostima

Cilj: čisti slojevi i čiste zavisnosti. Pravilo smjera zavisnosti:

```
ui  ->  domain  <-  data
          ^
         core (samo infrastruktura, ne zna za feature-e)
```

- `ui` zna samo za `domain` (repozitorije, entitete) i `core` helpere.
- `domain` ne zna ni za šta osim za sebe (entiteti, apstraktni repozitoriji, `Failure`).
- `data` implementira `domain`, ne zna za `ui`.
- `core` ne importuje `app/*` ni `ui/*`.

Ovo je istorija: putanje i imena u tačkama 1–9 su iz vremena kad je popravka rađena.
Današnje stanje je u tački 10 i na slici u `README.md`.

Status: DONE = urađeno i commitovano, TODO = nije urađeno, SKIP = svjesno ostavljeno.

---

## 1. UI direktno koristi infrastrukturu (DONE)

**Greška.** Widgeti su zvali `FirebaseReportService`, `SeedService` i
`SharedPreferencesService` preko `getIt`.

- `review_wrapper.dart`, `information_screen.dart` -> `FirebaseReportService`
- `settings_screen.dart` -> `SeedService.reseedForLanguageChange` (reseed baze iz widgeta)
- 11 UI fajlova importovalo `core/storage/shared_preferences_module`

**Zašto je loše.** UI se ne može testirati bez Firebasea i baze. Svaka promjena
storage-a dira ekrane. Poslovna operacija (promjena jezika + reseed) je živjela u widgetu.

**Popravka.**
- `FeedbackRepository` (`lib/app/feedback/`), commit `feedback repository`.
- `SettingsRepository` (`lib/app/settings/`), commit `settings repository`.
  Promjena jezika je jedna operacija: `changeLanguage`.

## 2. Repozitorij miješa data slojeve i domain granice (DONE)

**Greška.**
- `AssociationsLocalRepository` je primao ObjectBox `Store` i sam čitao
  `CategoryLocalModel` box. To je prelazak granice između feature-a.
- Isti repozitorij je imao `addAssociationReport`, koji je slao podatke na Firebase
  (lokalni repozitorij šalje na server).
- `userUuid` je bio u domain interfejsu, a lokalna implementacija ga nije koristila
  (curenje detalja remote implementacije).

**Popravka.** Commit `feedback repository` i `associations repository cleanup`.
Kategorije se čitaju preko `CategoriesLocalService`. `userUuid` je izašao iz
interfejsa. Remote implementacija ga dobija iz `SettingsRepository`.

**Napomena.** Repozitorij i dalje zavisi od izvora podataka drugog feature-a.
Čistije bi bilo preko `CategoriesRepository` (domain), ali to traži izmjenu
mappera i integration testa.

## 3. Ručno sastavljanje `GameBloc`-a u UI-ju (DONE)

**Greška.** `home_screen._startGame` je sam pravio `GameBloc` i znao njegov
konstruktor, repozitorij i prefs. Uz to je generisana injectable registracija bila
`GameBloc(gh<int>(), gh<List<int>>(), ...)`, što bi pukla čim neko pozove
`getIt<GameBloc>()`. To je i bio razlog zašto se blok pravio ručno.

**Popravka.** Commit `game bloc factory`. `@factoryParam` na `seconds` i
`categoriesIdList`, poziv `getIt<GameBloc>(param1: ..., param2: ...)`.

## 4. UI stanje u domain entitetu (DONE)

**Greška.** `CategoryEntity.isSelected` je bilo UI stanje (selekcija) u domain
entitetu i polje nije bilo `final`.

**Popravka.** Selekcija je u `CategoryLoaded.selectedIds` (`HomeState`).
Domain entitet je čist. Commit `category selection state`.

## 5. Domain zavisi od Fluttera (DONE)

**Greška.** `SettingsRepository` (domain) importuje `flutter/foundation`
zbog `ValueListenable<String> languageListenable`.

**Popravka.** `Stream<String> languageChanges` u domain-u, most prema `ValueNotifier`-u je u data implementaciji. `main.dart` koristi `StreamBuilder`. Commit `settings language stream`.

## 6. `core` zavisi od `app/*/data` (DONE, osim remote)

**Greška.** Obrnut smjer zavisnosti. `core` importuje feature-e:
- `core/storage/seed_service.dart` i `answered_progress_migration.dart`
  importuju lokalne ObjectBox modele feature-a.
- `core/network/dio_network_module.dart` importuje remote servise feature-a
  (namjerno ostaje, remote je dokaz da je aplikacija radila sa backendom).

**Popravka.** Commit `move seed out of core`.
- `SeedService` -> `lib/app/seed/data/local/seed_service.dart`
- `AnsweredProgressMigration` -> `lib/app/associations/data/local/migrations/`
- `DatabaseVersionManager` ostaje u `core/storage` (zavisi samo od
  `shared_preferences`, nema veze sa feature-ima).

**Preostalo (svjesno).**
- `core/network/dio_network_module.dart` -> remote servisi (remote ostaje).
- `core/storage/object_box_module.dart` importuje generisani `objectbox.g.dart`,
  koji agregira sve modele. To je ograničenje ObjectBox generatora.
- `core/config/dependencies_config.dart` je composition root (injectable) i
  po prirodi zna za sve slojeve, pa mu je import `SeedService`-a u redu.

## 7. `Failure` zavisi od `dio` (DONE)

**Greška.** `Failure` (u `core`, koristi ga domain) importuje `dio` jer
`Failure.handle` zna za `DioException`. Domain interfejsi tako posredno vuku Dio.

**Popravka.** Commit `failure mapper`. `Failure` je čist tip (`code`, `message`). Mapiranje iznimki je u `FailureMapper.fromException` (`core/error_handling/failure_mapper.dart`) koji zovu samo data repozitorijumi. Domain sada importuje samo `fpdart` i vlastite entitete. Dodan `test/failure_mapper_test.dart`.

## 8. `getIt` pozivi iz UI-ja (DONE, čeka verifikaciju)

**Greška.** 10 UI fajlova je zvalo `getIt<...>()` (`SettingsRepository`,
`FeedbackRepository`, `AppConfig`, `SoundPlayerService`), a UI je direktno
koristio `InterstitialAd`, `InAppReview` i `url_launcher`.

**Popravka.** Commit `ui cubits`.
- `SettingsCubit`, `FeedbackCubit` (`ui/home/state/<name>/`) i `ReviewCubit`
  (`ui/game/state/review/`), kreirani jednom u `main.dart` kroz `MultiBlocProvider`.
  Widgeti koriste `context.read/watch/select`.
- Novi domain servisi: `AdsRepository`, `SoundRepository`, `ReviewRepository`
  (implementacije u `app/ads`, `app/sound`, `app/review`).
- `GameBloc` dobio `StartGameEvent` (brojač igara, interstitial, učitavanje) i
  sam svira zvuk.
- `getIt` u UI-ju ostaje samo u `main.dart` i `home_screen.dart` (kreiranje
  blokova).

**Pravila koja su iz ovoga proizašla.**
- Metode koje vraćaju widgete (`_buildX`) su zabranjene. Ako treba wrapper
  (npr. `BlocListener`), postaje korijen u `build`, ili posebna widget klasa.
- State/cubit fajlovi idu u `state/` folder feature-a, pored postojećih blocova.

**Napomena.** `AdBannerWidget` sada traži `adUnitId` (trenutno nije u upotrebi).

## 9. Ostalo (nije slojevi, ali vrijedi znati)

- **Mrtvi remote repozitoriji.** Aplikacija se uvijek inicijalizuje sa
  `'local'`. Remote ostaje svjesno, kao dokaz rada sa backendom.
- **Bootstrap.** `MobileAds.instance.initialize()` nije `await`-an, a
  `configureDependencies` miješa dotenv, Firebase, get_it i AdMob. Environment je
  hardkodiran na `'local'`.
- **Mali broj testova.** Oko 350 linija za cijelu aplikaciju, nema testova za
  `GameBloc` ni repozitorije. Posljedica ranijih miješanja slojeva.
- **Varijante kao grane** (`associations_de`, `associations_sr`). Svaku ispravku
  treba raditi u više grana. Pravi alat su Android flavor-i.

## 10. Usklađivanje sa zajedničkim pravilima (DONE, decembar 2026)

- **Bez izuzetaka u `core`.** Svi `@module` su u `core/config/modules/`, pa
  `tool/core_exceptions.txt` više ne postoji. Retrofit servisi se registruju sami.
- **Bez krugova.** `settings -> seed -> associations -> settings` i `ads <-> analytics` su
  presječeni. Promjenu jezika radi `ChangeLanguage`, a `analytics` ne zna ni za jedan
  drugi feature.
- **`categories` i `seed` su dio `associations`.** Dijele modele i jednu transakciju.
- **`SharedPreferencesService` je podijeljen** po vlasnicima: `settings`, `stats`, `review`
  i ID igrača za remote. Ključevi na telefonu su isti.
- **Repozitoriji ne zavise jedan od drugog.** Jezik i prekidač za zvuk čita `GameBloc`.
- **Navigacija ide preko `AppRoute`**, pa `ui/home` ne importuje `ui/game`.

**Preostalo.** `Failure` i dalje nosi tekst na srpskom (`core/error_handling/response_message.dart`)
i `CommonError` ga prikazuje bez obzira na jezik igre. Prelazak na `FailureType` i
`context.l10n` mijenja tekst koji igrač vidi, pa čeka odluku.

---

## Šta je zajednički uzrok

Većina grešaka dolazi iz istog mjesta: **`getIt` i konkretne klase su bile
dostupne svuda**, pa je najlakše bilo uzeti konkretan servis tamo gdje treba, a ne
proći kroz domain interfejs. Pravilo za ubuduće: prije nego što importuješ
nešto iz `core/` ili `data/` u `ui/` (ili `core/` u `domain/`), pitaj se postoji
li domain interfejs koji to izražava.
