---
name: flutter-accessibility
description: >-
  Use this skill when implementing, auditing, testing, or setting up CI/CD
  pipelines for WCAG 2.2 AA digital accessibility in Flutter applications
  (Semantics Tree, MergeSemantics, ExcludeSemantics, liveRegion,
  FocusTraversalGroup, AccessibilityGuideline widget tests, TextScaler 2.0x,
  and GitHub Actions).
---

# Flutter Accessibility (WCAG 2.2 AA): Implementación, Testing y CI

Guía operativa para diseñar, auditar, probar y automatizar en CI la accesibilidad digital en aplicaciones Flutter (Android TalkBack, iOS/macOS VoiceOver y teclado en Web/Desktop).

## Cuándo cargar cada referencia

Para mantener el contexto enfocado, lee solo el documento correspondiente a la tarea actual:

- **Implementación del Semantics Tree, foco, formularios, contraste y APIs modernas**: [implementation-semantics.md](./references/implementation-semantics.md)
- **Pruebas automatizadas con `AccessibilityGuideline`, `getSemantics` y `TextScaler 2.0x`**: [testing-guidelines.md](./references/testing-guidelines.md)
- **Configuración de `flutter analyze`, quality gates y CI/CD**: [ci-cd-setup.md](./references/ci-cd-setup.md)
- **Plantillas listas para copiar**:
  - Workflow CI: [github-actions-a11y.yml](./examples/github-actions-a11y.yml)
  - Helper reutilizable de tests: [a11y_test_helper.dart](./examples/a11y_test_helper.dart)
- **Script ejecutable de verificación local/CI**: [flutter-a11y-check.sh](./scripts/flutter-a11y-check.sh)

---

## Flujo de trabajo recomendado

### 1. Auditar estado base del proyecto
Ejecuta el script de comprobación apuntando a la raíz del proyecto Flutter:

```bash
bash .agents/skills/flutter-accessibility/scripts/flutter-a11y-check.sh <ruta-proyecto-flutter>
```

Comprueba la versión de Flutter/Dart en `pubspec.yaml` y si existen pruebas de accesibilidad en `test/`.

### 2. Implementar patrones accesibles en el Semantics Tree
Consulta [implementation-semantics.md](./references/implementation-semantics.md) y aplica:
1. **Jerarquía y agrupación semántica**:
   - `Semantics(header: true)` en encabezados de sección.
   - `MergeSemantics` para agrupar tarjetas informativas en un solo anuncio (evitar meter `Chip` decorativos con `container: true` si quieres que se fusionen en una sola lectura).
   - `ExcludeSemantics` en íconos o imágenes meramente decorativas.
2. **Controles interactivos sin duplicados ni etiquetas faltantes**:
   - `IconButton(tooltip: '...')` ya expone etiqueta accesible; si tiene estado binario, añade solo `Semantics(toggled: value, child: IconButton(...))` sin repetir `label`.
   - `Switch`: usar `SwitchListTile` o envolver texto + `Switch` en `MergeSemantics` (nunca solo `Semantics(label: ...)` sobre un `Switch` suelto).
   - Área táctil mínima: `48 × 48 dp` (`BoxConstraints(minWidth: 48, minHeight: 48)` / `minimumSize: Size(48, 48)`), cubriendo Android (`48dp`) e iOS (`44pt`).
3. **Anuncios dinámicos y actualizaciones de API**:
   - Preferir `Semantics(liveRegion: true)` para cambios visibles de estado o validación.
   - Si requieres anuncio imperativo en Flutter moderno, usar `SemanticsService.sendAnnouncement(View.of(context), message, TextDirection.ltr)` en lugar del deprecado `SemanticsService.announce(...)`.
4. **Foco, formularios y gestos ajustables**:
   - `FocusTraversalGroup` + `OrderedTraversalPolicy` (`NumericFocusOrder`) para orden lógico con `Tab`.
   - `TextFormField` con `labelText` persistente (nunca solo `hintText`), `helperText`, `errorText`, `autofillHints` y `FocusNode.requestFocus()` al primer campo inválido.
   - `Semantics(label, value, increasedValue, decreasedValue, onIncrease, onDecrease)` y `CustomSemanticsAction` para steppers/controles ajustables.
5. **Escalado dinámico hasta 200% (WCAG 1.4.4)**:
   - Respetar `MediaQuery.textScalerOf(context)`, evitar alturas fijas alrededor de texto y usar `Wrap`, `Flexible`, `Expanded` y contenedores desplazables.

### 3. Escribir pruebas automatizadas de accesibilidad
Consulta [testing-guidelines.md](./references/testing-guidelines.md) y apóyate en [a11y_test_helper.dart](./examples/a11y_test_helper.dart):
1. **Activar y liberar semántica** en cada `testWidgets`:
   ```dart
   final handle = tester.ensureSemantics();
   // ...
   handle.dispose();
   ```
2. **Validar las 4 guías oficiales** en cada pantalla/pestaña clave:
   - `androidTapTargetGuideline` (`48×48 dp`)
   - `iOSTapTargetGuideline` (`44×44 pt`)
   - `labeledTapTargetGuideline`
   - `textContrastGuideline`
3. **Inspeccionar el árbol semántico** con `tester.getSemantics(finder)` (etiquetas fusionadas, `tooltip`, `value`, `SemanticsAction.increase`).
4. **Probar escalado extremo `2.0x`** envolviendo la pantalla en `MediaQuery(data: MediaQueryData(size: Size(412, 915), textScaler: TextScaler.linear(2.0)), ...)` y verificar `expect(tester.takeException(), isNull)`.
5. **Validar caso negativo (opcional recomendado)** con `doesNotMeetGuideline(...)` sobre fixtures de regresión para confirmar que la suite detecta defectos reales.

### 4. Configurar CI/CD
Consulta [ci-cd-setup.md](./references/ci-cd-setup.md) y adopta [github-actions-a11y.yml](./examples/github-actions-a11y.yml) para ejecutar `flutter analyze`, los chequeos estáticos y `flutter test` en cada Pull Request.

---

## Verificación final (Validation Steps)

Antes de dar la tarea por terminada, valida en la raíz del proyecto Flutter:

1. **Script completo de verificación (estático + `flutter analyze` + `flutter test`)**:
   ```bash
   bash .agents/skills/flutter-accessibility/scripts/flutter-a11y-check.sh <ruta-proyecto-flutter>
   ```
   Debe terminar con código `0`:
   - `flutter analyze` con `No issues found!`
   - Todas las pruebas `AccessibilityGuideline`, semántica y `TextScaler.linear(2.0)` en verde.
2. **Inspección visual rápida (si se ejecuta la app)**:
   - Activar `showSemanticsDebugger: true` en `MaterialApp` para inspeccionar cajas y etiquetas exactas.
