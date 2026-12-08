import 'package:flutter/services.dart';

/// Автоформатирование российского номера телефона:
/// - `includeCountryCode == true`: `+7 (999) 123-45-67`
/// - `includeCountryCode == false`: `(999) 123-45-67`
class RuPhoneInputFormatter extends TextInputFormatter {
  final bool includeCountryCode;

  const RuPhoneInputFormatter({this.includeCountryCode = true});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    if (includeCountryCode) {
      if (digits.startsWith('8')) {
        digits = '7${digits.substring(1)}';
      } else if (!digits.startsWith('7')) {
        digits = '7$digits';
      }
      if (digits.length > 11) {
        digits = digits.substring(0, 11);
      }
      final local = digits.length > 1 ? digits.substring(1) : '';
      final formatted = '+7${_formatLocal(local)}';
      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    } else {
      if ((digits.startsWith('7') || digits.startsWith('8')) &&
          digits.length > 10) {
        digits = digits.substring(1);
      }
      if (digits.length > 10) {
        digits = digits.substring(0, 10);
      }
      final formatted = _formatLocal(digits).trimLeft();
      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  static String _formatLocal(String local) {
    if (local.isEmpty) return '';
    final buf = StringBuffer(' (');
    if (local.length <= 3) {
      buf.write(local);
      return buf.toString();
    }
    buf.write(local.substring(0, 3));
    buf.write(') ');
    if (local.length <= 6) {
      buf.write(local.substring(3));
      return buf.toString();
    }
    buf.write(local.substring(3, 6));
    buf.write('-');
    if (local.length <= 8) {
      buf.write(local.substring(6));
      return buf.toString();
    }
    buf.write(local.substring(6, 8));
    buf.write('-');
    buf.write(local.substring(8));
    return buf.toString();
  }
}

/// Разрешает в имени только буквы (кириллица/латиница), пробелы и дефис.
final TextInputFormatter personNameInputFormatter =
    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Zа-яА-ЯёЁ\s\-]'));

/// Проверяет, что имя не содержит цифр и состоит минимум из 2 букв.
bool isValidPersonName(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return false;
  if (RegExp(r'\d').hasMatch(trimmed)) return false;
  final lettersOnly = trimmed.replaceAll(RegExp(r'[^a-zA-Zа-яА-ЯёЁ]'), '');
  return lettersOnly.length >= 2;
}
