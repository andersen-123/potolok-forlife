
class ValidationRule {
  final String? Function(String?) validator;
  final String errorMessage;

  const ValidationRule({
    required this.validator,
    required this.errorMessage,
  });
}

class FormValidator {
  static String? validateRequired(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null 
        ? 'Поле "$fieldName" обязательно для заполнения'
        : 'Это поле обязательно для заполнения';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Номер телефона обязателен';
    }
    
    // Удаляем все символы кроме цифр
    final cleanPhone = value.replaceAll(RegExp(r'[^\d+]'), '');
    
    if (cleanPhone.length < 10) {
      return 'Номер телефона должен содержать минимум 10 цифр';
    }
    
    // Проверяем формат для российских номеров
    if (cleanPhone.startsWith('7') || cleanPhone.startsWith('8')) {
      if (cleanPhone.length != 11) {
        return 'Неверный формат российского номера телефона';
      }
    } else if (cleanPhone.startsWith('+')) {
      if (cleanPhone.length < 11) {
        return 'Номер телефона слишком короткий';
      }
    } else {
      if (cleanPhone.length != 10) {
        return 'Номер телефона должен содержать 10 цифр';
      }
    }
    
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email обязателен';
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Введите корректный email адрес';
    }
    
    return null;
  }

  static String? validateName(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null 
        ? 'Поле "$fieldName" обязательно для заполнения'
        : 'Это поле обязательно для заполнения';
    }
    
    if (value.trim().length < 2) {
      return 'Минимальная длина - 2 символа';
    }
    
    if (value.trim().length > 100) {
      return 'Максимальная длина - 100 символов';
    }
    
    // Проверяем на наличие цифр в имени
    if (RegExp(r'\d').hasMatch(value)) {
      return 'Имя не должно содержать цифры';
    }
    
    return null;
  }

  static String? validateObjectName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Название объекта обязательно';
    }
    
    if (value.trim().length < 3) {
      return 'Минимальная длина названия - 3 символа';
    }
    
    if (value.trim().length > 200) {
      return 'Максимальная длина названия - 200 символов';
    }
    
    return null;
  }

  static String? validateArea(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Площадь обязательна';
    }
    
    final area = double.tryParse(value.replaceAll(',', '.'));
    if (area == null) {
      return 'Введите корректное число';
    }
    
    if (area <= 0) {
      return 'Площадь должна быть больше 0';
    }
    
    if (area > 10000) {
      return 'Слишком большая площадь (максимум 10000 м²)';
    }
    
    return null;
  }

  static String? validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Цена обязательна';
    }
    
    final price = double.tryParse(value.replaceAll(',', '.'));
    if (price == null) {
      return 'Введите корректную цену';
    }
    
    if (price <= 0) {
      return 'Цена должна быть больше 0';
    }
    
    if (price > 1000000) {
      return 'Слишком высокая цена (максимум 1 000 000 ₽)';
    }
    
    return null;
  }

  static String? validatePositiveNumber(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null 
        ? 'Поле "$fieldName" обязательно для заполнения'
        : 'Это поле обязательно для заполнения';
    }
    
    final number = double.tryParse(value.replaceAll(',', '.'));
    if (number == null) {
      return 'Введите корректное число';
    }
    
    if (number <= 0) {
      return 'Значение должно быть больше 0';
    }
    
    return null;
  }

  static String? validateNonNegativeNumber(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null 
        ? 'Поле "$fieldName" обязательно для заполнения'
        : 'Это поле обязательно для заполнения';
    }
    
    final number = double.tryParse(value.replaceAll(',', '.'));
    if (number == null) {
      return 'Введите корректное число';
    }
    
    if (number < 0) {
      return 'Значение не может быть отрицательным';
    }
    
    return null;
  }
}

class FormFieldValidator {
  final List<ValidationRule> rules;
  final String? fieldName;

  const FormFieldValidator({
    required this.rules,
    this.fieldName,
  });

  String? validate(String? value) {
    for (final rule in rules) {
      final error = rule.validator(value);
      if (error != null) {
        return rule.errorMessage;
      }
    }
    return null;
  }
}

// Предустановленные валидаторы для часто используемых полей
class CommonValidators {
  static const FormFieldValidator phone = FormFieldValidator(
    rules: [
      ValidationRule(
        validator: FormValidator.validatePhone,
        errorMessage: 'Введите корректный номер телефона',
      ),
    ],
  );

  static const FormFieldValidator email = FormFieldValidator(
    rules: [
      ValidationRule(
        validator: FormValidator.validateEmail,
        errorMessage: 'Введите корректный email адрес',
      ),
    ],
  );

  static const FormFieldValidator required = FormFieldValidator(
    rules: [
      ValidationRule(
        validator: FormValidator.validateRequired,
        errorMessage: 'Это поле обязательно для заполнения',
      ),
    ],
  );

  static const FormFieldValidator objectName = FormFieldValidator(
    rules: [
      ValidationRule(
        validator: FormValidator.validateObjectName,
        errorMessage: 'Введите корректное название объекта (3-200 символов)',
      ),
    ],
  );

  static const FormFieldValidator area = FormFieldValidator(
    rules: [
      ValidationRule(
        validator: FormValidator.validateArea,
        errorMessage: 'Введите корректную площадь',
      ),
    ],
  );

  static const FormFieldValidator price = FormFieldValidator(
    rules: [
      ValidationRule(
        validator: FormValidator.validatePrice,
        errorMessage: 'Введите корректную цену',
      ),
    ],
  );

  static FormFieldValidator name(String fieldName) => const FormFieldValidator(
    rules: [
      ValidationRule(
        validator: FormValidator.validateName,
        errorMessage: 'Введите корректное имя (2-100 символов, без цифр)',
      ),
    ],
  );
}

// Утилиты для форматирования и масок ввода
class InputFormatters {
  static String formatPhone(String value) {
    // Удаляем все символы кроме цифр и +
    String cleaned = value.replaceAll(RegExp(r'[^\d+]'), '');
    
    // Форматируем для российских номеров
    if (cleaned.startsWith('7') && cleaned.length == 11) {
      return '+7 (${cleaned.substring(1, 4)}) ${cleaned.substring(4, 7)}-${cleaned.substring(7, 9)}-${cleaned.substring(9)}';
    } else if (cleaned.startsWith('8') && cleaned.length == 11) {
      return '+7 (${cleaned.substring(1, 4)}) ${cleaned.substring(4, 7)}-${cleaned.substring(7, 9)}-${cleaned.substring(9)}';
    }
    
    return value;
  }

  static String formatArea(String value) {
    if (value.isEmpty) return value;
    
    final number = double.tryParse(value.replaceAll(',', '.'));
    if (number == null) return value;
    
    // Форматируем с 2 знаками после запятой
    return number.toStringAsFixed(2).replaceAll('.', ',');
  }

  static String formatPrice(String value) {
    if (value.isEmpty) return value;
    
    final number = double.tryParse(value.replaceAll(',', '.'));
    if (number == null) return value;
    
    // Форматируем как целое число
    return number.round().toString();
  }
}
