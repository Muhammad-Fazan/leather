import 'package:flutter_test/flutter_test.dart';
import 'package:leather/main.dart';

void main() {
  testWidgets('Leather app boots to home brand', (tester) async {
    await tester.pumpWidget(const LeatherApp());
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('LEATHER'), findsWidgets);
  });
}
