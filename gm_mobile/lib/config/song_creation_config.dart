enum SongCreationMode {
  description,
  exactLyrics,
  autoLyrics,
}

extension SongCreationModeValue on SongCreationMode {
  String get apiValue => switch (this) {
        SongCreationMode.description => 'description',
        SongCreationMode.exactLyrics => 'exact_lyrics',
        SongCreationMode.autoLyrics => 'auto_lyrics',
      };

  bool get requiresDescription => this == SongCreationMode.description;
  bool get requiresExactLyrics => this == SongCreationMode.exactLyrics;
  bool get requiresDescribedLyrics => this == SongCreationMode.autoLyrics;
  bool get requiresPromptOrTags => this != SongCreationMode.description;
}

enum SongVocalType { auto, female, male }

extension SongVocalTypeValue on SongVocalType {
  String get apiValue => name;
}

enum SongLanguage { es, en }

extension SongLanguageValue on SongLanguage {
  String get apiValue => name;
}

class SongCreationConfig {
  SongCreationConfig._();

  static const int creditCost = 1;
  static const List<double> durationOptions = [40, 60, 150];
  static const double defaultDuration = 40;
  static const SongVocalType defaultVocalType = SongVocalType.auto;
  static const SongLanguage defaultLanguage = SongLanguage.es;
  static const double defaultGuidanceScale = 10;
  static const int defaultInferStep = 100;
  static const double minGuidanceScale = 1;
  static const double maxGuidanceScale = 30;
  static const int minInferStep = 20;
  static const int maxInferStep = 200;
}
