import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat/app/app.dart';

void main() {
  testWidgets('StageSeat renders event hero immediately on frame 1', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        child: const StageSeatApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Echoes of Dhaka Live'), findsOneWidget);
    expect(find.text('Pick your spot'), findsOneWidget);
  });
}
