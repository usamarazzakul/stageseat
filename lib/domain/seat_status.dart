/// Compact seat availability state stored in Uint8List by [code].
enum SeatStatus {
  available(0, 'Available'),
  sold(1, 'Sold'),
  blocked(2, 'Blocked');

  const SeatStatus(this.code, this.label);

  final int code;
  final String label;

  static SeatStatus fromCode(int code) => switch (code) {
    0 => SeatStatus.available,
    1 => SeatStatus.sold,
    2 => SeatStatus.blocked,
    _ => SeatStatus.blocked,
  };

  static SeatStatus? tryParse(String? raw) =>
      switch (raw?.trim().toLowerCase()) {
        'available' => SeatStatus.available,
        'sold' => SeatStatus.sold,
        'blocked' => SeatStatus.blocked,
        _ => null,
      };
}
