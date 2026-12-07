import 'package:flutter_test/flutter_test.dart';
import 'package:solexcare/main.dart';

void main() {
  testWidgets('SolexCare démarre et affiche la navigation', (tester) async {
    await tester.pumpWidget(const SolexCareApp());
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Accueil'), findsWidgets);
    expect(find.text('Maintenance'), findsWidgets);
  });
}
