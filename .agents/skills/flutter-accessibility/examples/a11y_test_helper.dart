import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ejecuta las 4 AccessibilityGuideline oficiales de Flutter sobre [widget]
/// asegurando activar y liberar correctamente el SemanticsHandle.
Future<void> expectMeetsAllA11yGuidelines(
  WidgetTester tester,
  Widget widget, {
  Size? surfaceSize,
}) async {
  if (surfaceSize != null) {
    tester.view.physicalSize = surfaceSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  final handle = tester.ensureSemantics();
  try {
    await tester.pumpWidget(widget);
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  } finally {
    handle.dispose();
  }
}

/// Verifica que [widget] resista escalado dinámico de texto (por defecto 2.0x,
/// WCAG 1.4.4) en un viewport móvil sin lanzar excepciones de RenderFlex overflow.
Future<void> expectNoOverflowAtTextScale(
  WidgetTester tester,
  Widget widget, {
  double scaleFactor = 2.0,
  Size viewportSize = const Size(412, 915),
}) async {
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: viewportSize,
        textScaler: TextScaler.linear(scaleFactor),
      ),
      child: widget,
    ),
  );
  await tester.pumpAndSettle();

  expect(tester.takeException(), isNull);
}
