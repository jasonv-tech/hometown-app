/// A phone country: ISO code, flag emoji, dial code, and the expected national
/// number length (for live formatting + validation). Curated to the markets the
/// app actually serves (US-first) plus common neighbors, so the picker is short
/// and fast rather than a 240-row scroll.
class Country {
  const Country(this.iso, this.flag, this.dial, this.name, this.nsnLength);

  final String iso;
  final String flag;
  final String dial; // without '+'
  final String name;
  final int nsnLength; // national significant number digit count (typical)

  String get dialPlus => '+$dial';
}

abstract final class Countries {
  static const us = Country('US', '🇺🇸', '1', 'United States', 10);

  /// US first (default market), then the common ones. Searchable in the picker.
  static const all = <Country>[
    us,
    Country('CA', '🇨🇦', '1', 'Canada', 10),
    Country('MX', '🇲🇽', '52', 'Mexico', 10),
    Country('GB', '🇬🇧', '44', 'United Kingdom', 10),
    Country('AU', '🇦🇺', '61', 'Australia', 9),
    Country('IN', '🇮🇳', '91', 'India', 10),
    Country('PH', '🇵🇭', '63', 'Philippines', 10),
    Country('BR', '🇧🇷', '55', 'Brazil', 11),
    Country('ES', '🇪🇸', '34', 'Spain', 9),
    Country('DE', '🇩🇪', '49', 'Germany', 11),
    Country('FR', '🇫🇷', '33', 'France', 9),
    Country('IT', '🇮🇹', '39', 'Italy', 10),
    Country('CO', '🇨🇴', '57', 'Colombia', 10),
    Country('AR', '🇦🇷', '54', 'Argentina', 10),
  ];

  static Country byIso(String iso) =>
      all.firstWhere((c) => c.iso == iso, orElse: () => us);

  static List<Country> search(String q) {
    final query = q.trim().toLowerCase();
    if (query.isEmpty) return all;
    return all
        .where((c) =>
            c.name.toLowerCase().contains(query) ||
            c.iso.toLowerCase().contains(query) ||
            c.dial.contains(query.replaceAll('+', '')))
        .toList();
  }
}
