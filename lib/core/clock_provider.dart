import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Injectable time seam overridden with Clock.fixed(...) in tests.
final clockProvider = Provider<Clock>((ref) => const Clock());
