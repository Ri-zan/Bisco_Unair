
import 'package:flutter_test/flutter_test.dart';
import 'package:hand_prosthetic_controller/main.dart';

void main() {
  testWidgets('Opening screen tampil saat aplikasi dibuka',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProstheticApp());

    expect(find.text('PROSTHETIC'), findsOneWidget);
    expect(find.text('HAND'), findsOneWidget);
    expect(find.text('START'), findsOneWidget);

    expect(
      find.text('SMART VOICE-CONTROLLED\nPROSTHETIC SYSTEM'),
      findsOneWidget,
    );
  });
}
