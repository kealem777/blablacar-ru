import 'package:flutter_test/flutter_test.dart';
import 'package:blablacar_ru/main.dart';

void main() {
  testWidgets('Welcome screen renders title and buttons', (WidgetTester tester) async {
    await tester.pumpWidget(const BlaBlaCarApp());
    expect(find.text('Путь'), findsOneWidget);
    expect(find.text('Начать'), findsOneWidget);
    expect(find.text('Уже есть аккаунт'), findsOneWidget);
  });
}
