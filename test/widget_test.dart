import 'package:astraveda/firebase_options.dart';
import 'package:astraveda/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('NoorAstra AI app loads', (tester) async {
    await tester.pumpWidget(const AstraVedaApp());
    expect(find.text('NoorAstra AI'), findsWidgets);
    if (!DefaultFirebaseOptions.configured) {
      expect(find.textContaining('Firebase'), findsWidgets);
    }
  });
}
