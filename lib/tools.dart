
class NXTRTools {
  static Map<String, Function> get tools => {
    'get_time': getTime,
    'calculate': calculate,
  };

  static String getTime() {
    return DateTime.now().toString();
  }

  static String calculate(String expression) {
    return 'الحاسبة غير مفعلة حالياً.';
  }
}
