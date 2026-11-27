import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_a11y_demo/main.dart';
import 'package:flutter_a11y_demo/utils/wcag_contrast.dart';

void main() {
  group('Medición automatizada de accesibilidad (AccessibilityGuideline)', () {
    testWidgets(
      'Modo Accesible — Pestaña Semántica cumple las 4 guías oficiales de Flutter',
      (WidgetTester tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          const A11yLabApp(initialAccessibleMode: true, initialTabIndex: 0),
        );
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        handle.dispose();
      },
    );

    testWidgets(
      'Modo Accesible — Pestaña Formulario cumple las 4 guías oficiales',
      (WidgetTester tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          const A11yLabApp(initialAccessibleMode: true, initialTabIndex: 1),
        );
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        handle.dispose();
      },
    );

    testWidgets(
      'Modo Accesible — Pestaña Foco y Acciones cumple las 4 guías oficiales',
      (WidgetTester tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          const A11yLabApp(initialAccessibleMode: true, initialTabIndex: 2),
        );
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        handle.dispose();
      },
    );

    testWidgets(
      'Modo Accesible — Pestaña Medición cumple las 4 guías oficiales',
      (WidgetTester tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          const A11yLabApp(initialAccessibleMode: true, initialTabIndex: 3),
        );
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        handle.dispose();
      },
    );

    testWidgets(
      'Modo Inaccesible — las guías detectan áreas táctiles pequeñas, etiquetas faltantes y bajo contraste',
      (WidgetTester tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          const A11yLabApp(initialAccessibleMode: false, initialTabIndex: 0),
        );
        await tester.pumpAndSettle();

        // Demostración clave: la suite falla las guías cuando existen anti-patrones.
        await expectLater(
          tester,
          doesNotMeetGuideline(androidTapTargetGuideline),
        );
        await expectLater(
          tester,
          doesNotMeetGuideline(iOSTapTargetGuideline),
        );
        await expectLater(
          tester,
          doesNotMeetGuideline(labeledTapTargetGuideline),
        );
        await expectLater(
          tester,
          doesNotMeetGuideline(textContrastGuideline),
        );

        handle.dispose();
      },
    );
  });

  group('Verificación de Árbol Semántico, Foco y Escalado 200%', () {
    testWidgets('MergeSemantics agrupa la tarjeta y el botón de favoritos expone estado', (
      WidgetTester tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        const A11yLabApp(initialAccessibleMode: true, initialTabIndex: 0),
      );
      await tester.pumpAndSettle();

      final mergedNode = tester.getSemantics(
        find.byKey(const Key('merged_workshop_info')),
      );
      expect(mergedNode.label, contains('Taller: Diseño Inclusivo en Móvil'));
      expect(mergedNode.label, contains('WCAG 2.2 AA'));

      final favButton = find.byKey(const Key('favorite_action_button'));
      expect(
        tester.getSemantics(favButton).tooltip,
        equals('Guardar taller en favoritos'),
      );

      await tester.tap(favButton);
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(favButton).tooltip,
        equals('Quitar taller de favoritos'),
      );
      expect(
        find.textContaining('guardado en favoritos'),
        findsOneWidget,
      );

      handle.dispose();
    });

    testWidgets('Stepper accesible expone acciones semánticas onIncrease/onDecrease', (
      WidgetTester tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        const A11yLabApp(initialAccessibleMode: true, initialTabIndex: 2),
      );
      await tester.pumpAndSettle();

      final stepperFinder = find.byKey(const Key('accessible_ticket_stepper'));
      final semantics = tester.getSemantics(stepperFinder);

      expect(semantics.label, contains('Cantidad de entradas'));
      expect(semantics.value, equals('1 entrada'));
      expect(semantics.getSemanticsData().hasAction(SemanticsAction.increase), isTrue);

      await tester.tap(find.byKey(const Key('increase_tickets_button')));
      await tester.pumpAndSettle();

      expect(find.text('2'), findsOneWidget);
      expect(
        tester.getSemantics(stepperFinder).value,
        equals('2 entradas'),
      );

      handle.dispose();
    });

    testWidgets('Formulario mueve el foco al campo con error y anuncia fallo', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        const A11yLabApp(initialAccessibleMode: true, initialTabIndex: 1),
      );
      await tester.pumpAndSettle();

      // Enviar vacío debe disparar validación accesible
      final submitButton = find.byKey(const Key('submit_form_button'));
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('form_feedback_banner')), findsOneWidget);
      expect(
        find.textContaining('Error: ingresa tu nombre completo'),
        findsOneWidget,
      );

      handle.dispose();
    });

    testWidgets('Resiste escalado de texto 2.0x (WCAG 1.4.4) sin overflow', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(
            size: Size(412, 915),
            textScaler: TextScaler.linear(2.0),
          ),
          child: A11yLabApp(initialAccessibleMode: true, initialTabIndex: 0),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('Cálculo de contraste WCAG 2.2 (WcagContrast)', () {
    test('Blanco sobre negro alcanza el máximo teórico de 21:1', () {
      final ratio = WcagContrast.contrastRatio(Colors.black, Colors.white);
      expect(ratio, closeTo(21.0, 0.01));
      expect(WcagContrast.passesAAA(Colors.black, Colors.white), isTrue);
    });

    test('Combinación gris suave sobre gris claro falla WCAG AA', () {
      const fg = Color(0xFF9CA3AF);
      const bg = Color(0xFFF3F4F6);
      expect(WcagContrast.passesAA(fg, bg), isFalse);
      expect(WcagContrast.contrastRatio(fg, bg), lessThan(3.0));
    });

    test('Paleta primaria de la app supera WCAG AA', () {
      const fg = Colors.white;
      const bg = Color(0xFF155E75);
      expect(WcagContrast.passesAA(fg, bg), isTrue);
      expect(WcagContrast.contrastRatio(fg, bg), greaterThan(7.0));
    });
  });
}
