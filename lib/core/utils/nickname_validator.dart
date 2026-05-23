class NicknameValidator {
  static final RegExp _allowedPattern = RegExp(r'^[가-힣a-zA-Z0-9]+$');
  static const List<String> blockedWords = [];

  static String? validate(String value) {
    final nickname = value.trim();
    if (nickname.length < 2 || nickname.length > 16) {
      return '닉네임은 2~16자여야 합니다.';
    }
    if (nickname.contains(RegExp(r'\s'))) {
      return '특수문자 및 공백은 사용할 수 없습니다.';
    }
    if (!_allowedPattern.hasMatch(nickname)) {
      return '한글, 영문, 숫자만 사용할 수 있습니다.';
    }
    if (blockedWords.any(nickname.contains)) {
      return '사용할 수 없는 닉네임입니다.';
    }
    return null;
  }

  static bool isValid(String value) => validate(value) == null;

  static String sanitize(String value) {
    final sanitized = value.replaceAll(RegExp(r'[^가-힣a-zA-Z0-9]'), '');
    if (sanitized.length < 2) return 'MateOn';
    if (sanitized.length > 16) return sanitized.substring(0, 16);
    return sanitized;
  }
}
