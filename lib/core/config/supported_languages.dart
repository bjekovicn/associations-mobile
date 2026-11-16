enum SupportedLanguage {
  sr('sr', '🇷🇸 Srpski'),
  en('en', '🇬🇧 English'),
  de('de', '🇩🇪 Deutsch'),
  it('it', '🇮🇹 Italiano'),
  es('es', '🇪🇸 Español'),
  no('no', '🇳🇴 Norsk'),
  fr('fr', '🇫🇷 Français');

  const SupportedLanguage(this.code, this.label);

  final String code;
  final String label;

  String get seedAssetPath => 'assets/data/associations_seed_$code.json';

  static const SupportedLanguage fallback = SupportedLanguage.en;

  static final Set<String> codes =
      Set.unmodifiable(values.map((v) => v.code));

  static SupportedLanguage? fromCode(String? code) {
    if (code == null || code.isEmpty) {
      return null;
    }
    return SupportedLanguage.values.cast<SupportedLanguage?>().firstWhere(
          (v) => v!.code == code,
          orElse: () => null,
        );
  }

  static String normalize(String? code) {
    return fromCode(code)?.code ?? fallback.code;
  }
}
