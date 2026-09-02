import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum TextScaleOption {
  small(0.85, 'Nhỏ', 'Small'),
  medium(1.0, 'Vừa', 'Medium'),
  large(1.15, 'Lớn', 'Large');

  final double scale;
  final String labelVi;
  final String labelEn;

  const TextScaleOption(this.scale, this.labelVi, this.labelEn);
}

class TextScaleNotifier extends Notifier<TextScaleOption> {
  @override
  TextScaleOption build() {
    return TextScaleOption.medium;
  }

  void setScale(TextScaleOption option) {
    state = option;
  }
}

final textScaleProvider = NotifierProvider<TextScaleNotifier, TextScaleOption>(
  () {
    return TextScaleNotifier();
  },
);

class AppLocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    return const Locale('vi');
  }

  void setLocale(Locale locale) {
    state = locale;
  }
}

final appLocaleProvider = NotifierProvider<AppLocaleNotifier, Locale>(() {
  return AppLocaleNotifier();
});
