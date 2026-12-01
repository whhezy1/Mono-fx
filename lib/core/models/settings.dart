enum FontScale { normal, large, xl }

enum NumberFormatStyle { comma, dot }

enum PrecisionPrefSetting { auto, d2, d4, d6 }

class UserSettings {
  const UserSettings({
    this.hideAmounts = false,
    this.passcodeOn = false,
    this.passcodeHash,
    this.fontScale = FontScale.normal,
    this.speakResults = false,
    this.reduceMotion = false,
    this.feedback = true,
    this.numberFormat = NumberFormatStyle.comma,
    this.precision = PrecisionPrefSetting.auto,
    this.manualRate = false,
    this.manualRates = const <String, String>{},
    this.dataSaver = false,
    this.biometricOn = false,
    this.biometricPrompted = false,
  });

  final bool hideAmounts;
  final bool passcodeOn;
  final String? passcodeHash;
  final FontScale fontScale;
  final bool speakResults;
  final bool reduceMotion;
  final bool feedback;
  final NumberFormatStyle numberFormat;
  final PrecisionPrefSetting precision;
  final bool manualRate;
  final Map<String, String> manualRates;
  final bool dataSaver;
  final bool biometricOn;
  final bool biometricPrompted;

  static const defaults = UserSettings();

  double get fontZoom => switch (fontScale) {
        FontScale.normal => 1.0,
        FontScale.large => 1.15,
        FontScale.xl => 1.3,
      };

  UserSettings copyWith({
    bool? hideAmounts,
    bool? passcodeOn,
    String? passcodeHash,
    bool clearPasscodeHash = false,
    FontScale? fontScale,
    bool? speakResults,
    bool? reduceMotion,
    bool? feedback,
    NumberFormatStyle? numberFormat,
    PrecisionPrefSetting? precision,
    bool? manualRate,
    Map<String, String>? manualRates,
    bool? dataSaver,
    bool? biometricOn,
    bool? biometricPrompted,
  }) {
    return UserSettings(
      hideAmounts: hideAmounts ?? this.hideAmounts,
      passcodeOn: passcodeOn ?? this.passcodeOn,
      passcodeHash: clearPasscodeHash ? null : (passcodeHash ?? this.passcodeHash),
      fontScale: fontScale ?? this.fontScale,
      speakResults: speakResults ?? this.speakResults,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      feedback: feedback ?? this.feedback,
      numberFormat: numberFormat ?? this.numberFormat,
      precision: precision ?? this.precision,
      manualRate: manualRate ?? this.manualRate,
      manualRates: manualRates ?? this.manualRates,
      dataSaver: dataSaver ?? this.dataSaver,
      biometricOn: biometricOn ?? this.biometricOn,
      biometricPrompted: biometricPrompted ?? this.biometricPrompted,
    );
  }

  Map<String, dynamic> toJson() => {
        'hideAmounts': hideAmounts,
        'passcodeOn': passcodeOn,
        'passcodeHash': passcodeHash,
        'fontScale': fontScale.name,
        'speakResults': speakResults,
        'reduceMotion': reduceMotion,
        'feedback': feedback,
        'numberFormat': numberFormat.name,
        'precision': switch (precision) {
          PrecisionPrefSetting.auto => 'auto',
          PrecisionPrefSetting.d2 => 2,
          PrecisionPrefSetting.d4 => 4,
          PrecisionPrefSetting.d6 => 6,
        },
        'manualRate': manualRate,
        'manualRates': manualRates,
        'dataSaver': dataSaver,
        'biometricOn': biometricOn,
        'biometricPrompted': biometricPrompted,
      };

  static UserSettings fromJson(dynamic raw) {
    if (raw is! Map) return defaults;
    final p = Map<String, dynamic>.from(raw);
    final precRaw = p['precision'];
    final precision = precRaw == 2
        ? PrecisionPrefSetting.d2
        : precRaw == 4
            ? PrecisionPrefSetting.d4
            : precRaw == 6
                ? PrecisionPrefSetting.d6
                : PrecisionPrefSetting.auto;
    final scaleRaw = p['fontScale'];
    final fontScale = scaleRaw == 'large'
        ? FontScale.large
        : scaleRaw == 'xl'
            ? FontScale.xl
            : FontScale.normal;
    final fmtRaw = p['numberFormat'];
    final manualRatesRaw = p['manualRates'];
    return UserSettings(
      hideAmounts: p['hideAmounts'] == true,
      passcodeOn: p['passcodeOn'] == true,
      passcodeHash: p['passcodeHash'] is String ? p['passcodeHash'] as String : null,
      fontScale: fontScale,
      speakResults: p['speakResults'] == true,
      reduceMotion: p['reduceMotion'] == true,
      feedback: p['feedback'] is bool ? p['feedback'] as bool : true,
      numberFormat: fmtRaw == 'dot' ? NumberFormatStyle.dot : NumberFormatStyle.comma,
      precision: precision,
      manualRate: p['manualRate'] == true,
      manualRates: manualRatesRaw is Map
          ? manualRatesRaw.map((k, v) => MapEntry('$k', '$v'))
          : const <String, String>{},
      dataSaver: p['dataSaver'] == true,
      biometricOn: p['biometricOn'] == true,
      biometricPrompted: p['biometricPrompted'] == true,
    );
  }
}
