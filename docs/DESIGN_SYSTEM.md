# Design system: boje i tipografija

Sve boje i tekst stilovi žive u `lib/core/theme/`. Widgeti ne pišu hex vrijednosti,
ni `fontSize`/`fontWeight`.

```
lib/core/theme/
  app_palette.dart      sirove vrijednosti (jedino mjesto sa hex kodovima)
  app_colors.dart       semantički tokeni boja (ThemeExtension)
  app_text_styles.dart  imenovani tekst stilovi (ThemeExtension)
  app_theme.dart        ThemeData koji ih povezuje (AppTheme.light)
```

## Slojevi

| Sloj | Šta je | Ko ga smije koristiti |
|------|--------|------------------------|
| `AppPalette` | sirove boje (`plum`, `amber`...) imenovane po izgledu | samo `AppColors` |
| `AppColors` | uloge boja (`primary`, `success`, `shadow`...) | widgeti, preko `context.colors` |
| `AppTextStyles` | uloge teksta (`pageTitle`, `dialogTitle`...) | widgeti, preko `context.textStyles` |

Tokeni se imenuju po **ulozi** (čemu služe), a ne po izgledu. Zato se brend boja može
promijeniti na jednom mjestu (`AppPalette`), a tokeni ostaju isti.

## Upotreba u widgetu

```dart
final colors = context.colors;

Container(color: colors.background);

Text(
  context.l10n.title,
  style: context.textStyles.pageTitle.copyWith(color: colors.primary),
);
```

- Tekst stilovi **ne nose boju**. Boja se dodaje sa `copyWith(color: colors.x)`.
- Za prozirnost token se koristi sa `colors.primary.withValues(alpha: ...)`. Ako se ista
  prozirnost ponavlja na više mjesta, dodaje se novi token u `AppColors`.
- `Colors.transparent` je dozvoljen (nije boja brenda).
- Gradijenti: liste boja su tokeni (`primaryGradientColors`...), a `begin`/`end`
  ostaju u widgetu.

## Pravila

1. Nema `Color(0x...)` i `Colors.xxx` (osim `transparent`) izvan `lib/core/theme/`.
2. Nema `fontSize`, `fontWeight`, `letterSpacing` ni `TextStyle(...)` u widgetima.
   Ako stil ne postoji, dodaje se u `AppTextStyles`.
3. Nove boje idu ovim redoslijedom: vrijednost u `AppPalette`, uloga u `AppColors`,
   upotreba u widgetu.
4. Metode koje vraćaju widgete (`_buildX`) su zabranjene. Koristi se posebna widget klasa.

## Provjera

```
grep -rnE "Color\(0x|Colors\.[a-zA-Z]+" lib | grep -vE "Colors\.transparent|/gen/|core/theme/|firebase_options"
grep -rnE "fontSize:|fontWeight:|TextStyle\(|letterSpacing" lib | grep -vE "/gen/|core/theme/"
```

Oba upita treba da vrate prazan rezultat (osim `DefaultTextStyle` widgeta).

## Napomene o implementaciji

- `AppTextStyles` se gradi iz `Typography.englishLike2021.merge(base.textTheme)`, jer
  sirovi `ThemeData.textTheme` nema veličine fonta (dodaju se tek pri lokalizaciji).
  To vrijedi za latinicu i ćirilicu. Za jezike sa drugim pismom (npr. CJK) treba
  prilagoditi. `test/theme_test.dart` čuva ovu pretpostavku.
- Aplikacija ima jednu (svijetlu) temu, pa `copyWith`/`lerp` u ekstenzijama ne prave
  varijante. Za dark mode treba dodati `AppColors.dark` i `lerp`.
- `errorOverlayLight` (alpha 0.5, split ekran igre) i `errorOverlay` (alpha 0.6, history
  kartice) se razlikuju. Ta razlika je postojala u originalnom kodu i namjerno je
  sačuvana, da se izgled ne promijeni. Ako je slučajna, spoji ih u jedan token.
