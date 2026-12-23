/// Seating price tiers ordered from highest to lowest luminance/price.
enum Tier {
  platinum('platinum', 'Platinum', 'P', 0),
  gold('gold', 'Gold', 'G', 1),
  silver('silver', 'Silver', 'S', 2),
  bronze('bronze', 'Bronze', 'B', 3);

  const Tier(this.wireName, this.label, this.shortGlyph, this.rank);

  final String wireName;
  final String label;
  final String shortGlyph;
  final int rank;

  static Tier? tryParse(String? raw) => switch (raw?.trim().toLowerCase()) {
    'platinum' => Tier.platinum,
    'gold' => Tier.gold,
    'silver' => Tier.silver,
    'bronze' => Tier.bronze,
    _ => null,
  };
}
