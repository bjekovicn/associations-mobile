# Dizajn sistem (Asocijacije)

Opšta pravila (slojevi `AppPalette` -> `AppColors` -> widget, `context.colors`,
`context.textTheme`) su u `guidelines/ARCHITECTURE.md`. Ovdje je samo ono što je
specifično za Asocijacije.

- Paleta: `plum`, `amber`... (`lib/core/theme/app_palette.dart`).
- Jedna (svijetla) tema, pa `copyWith`/`lerp` u ekstenzijama ne prave varijante. Za
  dark mode treba dodati `AppColors.dark` i `lerp`.
- `errorOverlayLight` (alpha 0.5, split ekran igre) i `errorOverlay` (alpha 0.6, history
  kartice) se razlikuju. Ta razlika je postojala u originalnom kodu i namjerno je
  sačuvana. Ako je slučajna, spoji ih u jedan token.
- `test/theme_test.dart` čuva pretpostavku o `Typography.englishLike2021`.
