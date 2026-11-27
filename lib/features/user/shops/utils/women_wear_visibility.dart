/// Customer catalog shows ladies / girls wear.
///
/// Never use the substring "men's" as a block — it matches inside "Women's".
class WomenWearVisibility {
  WomenWearVisibility._();

  static const _womenSignal = [
    'women',
    'woman',
    'ladies',
    'lady',
    'girls',
    'girl',
    'نسائي',
    'نسائية',
    'بنات',
    'فتيات',
    'سيدات',
  ];

  static const _garmentAllow = [
    'abaya',
    'abayas',
    'kaftan',
    'mukhawar',
    'mukhawwar',
    'makhawir',
    'makhawirs',
    'shayla',
    'jalabiya',
    'jellabiya',
    'galabeya',
    'accessories',
    'accessory',
    'kids',
    'kid',
    'عباية',
    'عبايات',
    'كفتان',
    'مخور',
    'مخوّر',
    'مخاور',
    'شيلة',
    'جلابية',
    'اكسسوار',
    'إكسسوار',
    'أطفال',
  ];

  /// Men's-only markers. Do NOT include "men's" (substring of "Women's").
  static const _block = [
    'kandura',
    'kanduras',
    'bisht',
    'thobe',
    'thawb',
    'dishdasha',
    'dishdash',
    'menswear',
    "men's wear",
    "men's clothing",
    ' for men',
    'gents',
    'male ',
    'رجالي',
    'كندورة',
    'كندوره',
    'بشت',
    'ثوب',
    'دشداشة',
  ];

  static bool isMenWear({
    String? name,
    String? categoryName,
  }) {
    final text = _haystack(name, categoryName);
    if (text.isEmpty) return false;
    if (_womenSignal.any(text.contains)) return false;
    return _block.any(text.contains);
  }

  static bool isVisible({
    String? name,
    String? categoryName,
  }) {
    final text = _haystack(name, categoryName);
    if (text.isEmpty) return false;
    // "Women's Abayas" / "Women's Jalabiyas" must pass.
    if (_womenSignal.any(text.contains)) return true;
    if (_block.any(text.contains)) return false;
    return _garmentAllow.any(text.contains);
  }

  static String _haystack(String? name, String? categoryName) {
    return '${name ?? ''} ${categoryName ?? ''}'.trim().toLowerCase();
  }
}
