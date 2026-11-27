/// Shared helpers for shop list visibility / image resolution.
class ShopVisibility {
  ShopVisibility._();

  /// Soft-deleted / placeholder shops must never appear in customer UI.
  static bool isVisibleShopName(String? name) {
    final value = (name ?? '').trim().toLowerCase();
    if (value.isEmpty) return false;
    if (value.contains('deleted')) return false;
    if (value.contains('محذوف')) return false;
    return true;
  }

  /// Prefer logo URL; fall back to cover image when logo is missing.
  static String? resolveImageUrl({
    String? imageUrl,
    String? coverImageUrl,
  }) {
    final logo = _safeUrl(imageUrl);
    if (logo != null) return logo;
    return _safeUrl(coverImageUrl);
  }

  static String? _safeUrl(String? value) {
    if (value == null) return null;
    final normalized = value.trim();
    if (normalized.isEmpty || normalized.toLowerCase() == 'null') {
      return null;
    }
    final uri = Uri.tryParse(normalized);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      return null;
    }
    return normalized;
  }
}
