class ApiConfig {
  static const String baseUrl = 'https://www.thecocktaildb.com/api/json/v1/1';

  /// Menu kurasi: hanya minuman non-alkohol dari kategori Coffee/Tea & Cocoa.
  static const List<String> menuIds = [
    '12782', // Thai Coffee - Hot
    '12774', // Masala Chai - Hot
    '12730', // Castillian Hot Chocolate - Hot
    '12736', // Drinking Chocolate - Hot
    '12770', // Iced Coffee - Cold
    '12784', // Thai Iced Coffee - Cold
    '12768', // Frappe - Cold
    '12786', // Thai Iced Tea - Cold
    '12734', // Chocolate Drink - Others
    '12750', // Spanish chocolate - Others
  ];

  static const Map<String, String> categoryById = {
    '12782': 'Hot',
    '12774': 'Hot',
    '12730': 'Hot',
    '12736': 'Hot',
    '12770': 'Cold',
    '12784': 'Cold',
    '12768': 'Cold',
    '12786': 'Cold',
    '12734': 'Others',
    '12750': 'Others',
  };

  static const Map<String, List<String>> moodById = {
    '12782': ['Fokus', 'Hangat'],
    '12774': ['Santai', 'Hangat'],
    '12730': ['Manis', 'Hangat'],
    '12736': ['Manis', 'Hangat'],
    '12770': ['Segar', 'Fokus'],
    '12784': ['Segar', 'Manis'],
    '12768': ['Manis', 'Santai'],
    '12786': ['Segar', 'Manis'],
    '12734': ['Manis', 'Santai'],
    '12750': ['Manis', 'Hangat'],
  };

  static const Set<String> bestSellerIds = {'12770', '12768', '12782', '12730'};

  static const Duration timeout = Duration(seconds: 10);
}

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}
