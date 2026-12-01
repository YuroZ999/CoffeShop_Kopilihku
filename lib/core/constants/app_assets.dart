class AppAssets {
  static const welcome = 'assets/images/welcome.jpg';
  static const hot = 'assets/images/hot.jpg';
  static const cold = 'assets/images/cold.jpg';
  static const others = 'assets/images/others.jpg';

  static String forCategory(String category) => switch (category) {
        'Hot' => hot,
        'Cold' => cold,
        _ => others,
      };
}
