import 'package:flutter_test/flutter_test.dart';
import 'package:smartlib/main.dart';

void main() {
  testWidgets('SmartLibApp smoke test', (WidgetTester tester) async {
    expect(const SmartLibApp(), isNotNull);
  });
}
