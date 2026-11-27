import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_a11y_demo/main.dart';

void main() {
  testWidgets('A11yLabApp renderiza pestañas principales y permite alternar modo', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const A11yLabApp());
    await tester.pumpAndSettle();

    expect(find.text('A11y Lab — Flutter'), findsOneWidget);
    expect(find.text('Modo Accesible (WCAG 2.2 AA)'), findsOneWidget);

    await tester.tap(find.byKey(const Key('mode_toggle_switch')));
    await tester.pumpAndSettle();

    expect(
      find.text('Modo Inaccesible (Anti-patrones activos)'),
      findsOneWidget,
    );
  });
}
