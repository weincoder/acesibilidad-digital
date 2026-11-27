# Testing Automatizado de Accesibilidad en Flutter (`flutter_test`)

Flutter incluye 4 guías oficiales (`AccessibilityGuideline`) listas para ejecutarse en tests de widgets y pipelines de CI sin emulador.

---

## 1. Las 4 `AccessibilityGuideline` oficiales

| Guía (`package:flutter_test/flutter_test.dart`) | Qué valida automáticamente |
| --- | --- |
| `androidTapTargetGuideline` | Todos los targets táctiles miden al menos `48 × 48 dp`. |
| `iOSTapTargetGuideline` | Todos los targets táctiles miden al menos `44 × 44 pt`. |
| `labeledTapTargetGuideline` | Todo nodo con acción `tap`/`longPress` expone `label` o `tooltip` no vacío. |
| `textContrastGuideline` | El texto cumple contraste WCAG AA contra su fondo renderizado real. |

### Regla obligatoria: `ensureSemantics()` + `dispose()`
Sin `tester.ensureSemantics()`, Flutter no construye el árbol semántico durante el test:
```dart
testWidgets('Pantalla cumple todas las guías de accesibilidad', (tester) async {
  final handle = tester.ensureSemantics();
  try {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  } finally {
    handle.dispose();
  }
});
```
Puedes reutilizar [a11y_test_helper.dart](../examples/a11y_test_helper.dart) para encapsular este patrón en una sola llamada.

---

## 2. Pruebas clave más allá de las 4 guías

### A. Aserciones directas sobre el Semantics Tree (`tester.getSemantics`)
```dart
final mergedNode = tester.getSemantics(find.byKey(const Key('workshop_card')));
expect(mergedNode.label, contains('Taller'));

final stepper = tester.getSemantics(find.byKey(const Key('ticket_stepper')));
expect(stepper.value, equals('1 entrada'));
expect(stepper.getSemanticsData().hasAction(SemanticsAction.increase), isTrue);
```

### B. Escalado de texto extremo `2.0x` sin overflow (WCAG 1.4.4)
```dart
testWidgets('Resiste escalado 2.0x sin RenderFlex overflow', (tester) async {
  await tester.pumpWidget(
    const MediaQuery(
      data: MediaQueryData(
        size: Size(412, 915),
        textScaler: TextScaler.linear(2.0),
      ),
      child: MyApp(),
    ),
  );
  await tester.pumpAndSettle();

  expect(tester.takeException(), isNull);
});
```

### C. Validación positiva y negativa (anti-regresión)
Cuando una suite tenga fixtures de error o un modo de prueba inaccesible, afirma `doesNotMeetGuideline(...)` para demostrar que las guías atrapan defectos reales y no aprueban por omisión.

---

## 3. Trampas frecuentes al escribir tests de accesibilidad en Flutter

1. **`GestureDetector` pequeño sin `Semantics(container: true)`**:
   Un `GestureDetector` pequeño (`20×20`) alrededor de un `Icon` sin etiqueta puede fusionar su acción `tap` en un ancestro más grande (`isMergedIntoParent == true`), haciendo que `androidTapTargetGuideline` no lo detecte como target independiente.
2. **Nodos pegados al borde del viewport (`_isAtBoundary`)**:
   `MinimumTapTargetGuideline` ignora intencionalmente nodos recortados exactamente en el borde del viewport o scrollable para evitar falsos positivos por scroll. Asegura padding adecuado y tamaño de viewport suficiente en tus tests.
3. **`IndexedStack` y viewport por defecto (`800×600`)**:
   - En un `IndexedStack`, `find.byType(ListView).first` apunta siempre al primer tab aunque no esté visible. Usa `Key` explícitas en cada scroll/control.
   - Si un botón o campo queda debajo de `600px`, ajusta el viewport del test y restáuralo con `addTearDown`:
     ```dart
     tester.view.physicalSize = const Size(800, 1200);
     tester.view.devicePixelRatio = 1.0;
     addTearDown(tester.view.reset);
     ```
4. **Olvidar `handle.dispose()`**:
   Usa siempre `try / finally` o `addTearDown(handle.dispose)` para no dejar el handle semántico abierto si una aserción falla antes del final del test.
