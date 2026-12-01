import 'package:astraveda/firebase_options.dart';
import 'package:astraveda/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AllAstrologyAI app loads', (tester) async {
    await tester.pumpWidget(const AstraVedaApp());
    expect(find.text('AllAstrologyAI'), findsWidgets);
    if (!DefaultFirebaseOptions.configured) {
      expect(find.textContaining('Firebase'), findsWidgets);
    }
  });
}
