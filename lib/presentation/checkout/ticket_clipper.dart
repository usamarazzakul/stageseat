import 'package:flutter/material.dart';

/// Custom notched ticket-stub silhouette clipper for the confirmed ticket card.
final class TicketClipper extends CustomClipper<Path> {
  const TicketClipper({
    this.notchRadius = 14.0,
    this.cornerRadius = 20.0,
    this.notchFraction = 0.64,
  });

  final double notchRadius;
  final double cornerRadius;
  final double notchFraction;

  @override
  Path getClip(Size size) {
    final ny = size.height * notchFraction;
    final r = cornerRadius;
    final nr = notchRadius;

    return Path()
      ..moveTo(r, 0)
      ..lineTo(size.width - r, 0)
      ..quadraticBezierTo(size.width, 0, size.width, r)
      ..lineTo(size.width, ny - nr)
      ..arcToPoint(
        Offset(size.width, ny + nr),
        radius: Radius.circular(nr),
        clockwise: false,
      )
      ..lineTo(size.width, size.height - r)
      ..quadraticBezierTo(size.width, size.height, size.width - r, size.height)
      ..lineTo(r, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - r)
      ..lineTo(0, ny + nr)
      ..arcToPoint(
        Offset(0, ny - nr),
        radius: Radius.circular(nr),
        clockwise: false,
      )
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();
  }

  @override
  bool shouldReclip(TicketClipper oldClipper) =>
      oldClipper.notchRadius != notchRadius ||
      oldClipper.cornerRadius != cornerRadius ||
      oldClipper.notchFraction != notchFraction;
}
