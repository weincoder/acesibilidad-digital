# Aprendizajes de Accesibilidad Digital en Flutter (WCAG 2.2 AA)

Este documento recopila los aprendizajes técnicos, patrones recomendados y hallazgos prácticos obtenidos al diseñar, implementar y medir accesibilidad en la app demo [`flutter_a11y_demo/`](flutter_a11y_demo/) con **Flutter 3.50**.

---

## 1. Fundamentos del Árbol Semántico (`Semantics Tree`)

En Flutter, la interfaz se dibuja en un lienzo (Impeller/Skia), por lo que los lectores de pantalla (**TalkBack** en Android, **VoiceOver** en iOS/macOS y lectores web) no leen HTML ni vistas nativas directamente: leen el **árbol semántico** que Flutter genera en paralelo al árbol de widgets.

### Patrones clave implementados
- **Encabezados semánticos (`Semantics(header: true)`)**: marcan títulos de sección para permitir navegación rápida por encabezados en lectores de pantalla (`lib/screens/semantics_tab.dart`, `form_tab.dart`, `focus_and_actions_tab.dart`, `metrics_tab.dart`).
- **Agrupación coherente (`MergeSemantics`)**: combina título, horario, ponente y etiquetas informativas de una tarjeta en un solo anuncio fluido en lugar de obligar al usuario a deslizar 5 veces por la misma tarjeta.
- **Exclusión de elementos decorativos (`ExcludeSemantics`)**: evita anunciar íconos meramente visuales que no aportan información adicional al texto.
- **Regiones en vivo (`Semantics(liveRegion: true)`)**: informa automáticamente a los lectores de pantalla cuando cambia un estado o aparece un mensaje de validación sin mover el foco abruptamente.

### Aprendizajes prácticos descubiertos en código y pruebas
1. **`Switch` sin etiqueta propia falla `labeledTapTargetGuideline`**:
   - Envolver un `Switch` con `Semantics(label: ...)` *sin* fusionar nodos deja al nodo interno del `Switch` (`actions: [focus, tap]`, `flags: [hasToggledState]`) sin etiqueta semántica.
   - **Solución**: usar `MergeSemantics` envolviendo el texto descriptivo junto con el `Switch` (ver `lib/widgets/mode_banner.dart`) o usar directamente `SwitchListTile` (ver `lib/screens/form_tab.dart` y `metrics_tab.dart`). Así el lector anuncia etiqueta + estado en un único control táctil.
2. **Evitar lecturas duplicadas en `IconButton`**:
   - `IconButton(tooltip: '...')` ya expone su `tooltip` como nombre accesible para TalkBack/VoiceOver y satisface `labeledTapTargetGuideline`.
   - Si además se envuelve en `Semantics(label: '...')` con el mismo texto, los lectores de pantalla anuncian el texto **dos veces**.
   - **Solución**: usar `IconButton(tooltip: ...)` y, cuando tenga estado binario, complementar únicamente con `Semantics(toggled: isFavorite, child: IconButton(...))` (ver `lib/screens/semantics_tab.dart`).
3. **`MergeSemantics` no absorbe widgets con frontera semántica propia (`Chip`)**:
   - Los `Chip` de Material definen su propio `Semantics(container: true)`. Dentro de un `MergeSemantics`, el texto de un `Chip` permanece como nodo hijo separado en lugar de concatenarse en `mergedNode.label`.
   - **Solución**: cuando una insignia es puramente informativa (no interactiva), usar un `Container` estilizado permite que `MergeSemantics` consolide toda la tarjeta en una sola lectura continua.

---

## 2. Actualizaciones importantes de API en Flutter 3.50

Durante la implementación y análisis con `flutter analyze` se confirmaron dos cambios relevantes de versiones recientes de Flutter:

1. **Anuncios semánticos (`SemanticsService.sendAnnouncement`)**:
   - `SemanticsService.announce(...)` está **deprecado** por ser incompatible con aplicaciones multi-ventana (y Android desaconseja anuncios forzados que interrumpen al usuario).
   - **Recomendación**: priorizar `Semantics(liveRegion: true)` para cambios visibles en la UI y usar `SemanticsService.sendAnnouncement(View.of(context), message, TextDirection.ltr)` únicamente cuando se necesite un anuncio explícito.
2. **Import de Material (`package:material_ui/material_ui.dart`)**:
   - A partir de Flutter 3.47+, `package:flutter/material.dart` emite advertencia `deprecated_member_use` en el analizador. Reemplazarlo por `package:material_ui/material_ui.dart` mantiene `flutter analyze` completamente limpio (`No issues found!`).

---

## 3. Foco, Teclado, Formularios y Gestos Personalizados

- **Orden lógico de teclado (`FocusTraversalGroup` + `OrderedTraversalPolicy`)**:
  - Permite definir explícitamente el recorrido con `Tab` mediante `FocusTraversalOrder(order: NumericFocusOrder(n))`, desacoplando el orden de navegación del orden visual en cuadrículas o `Wrap` (`lib/screens/focus_and_actions_tab.dart`).
- **Controles ajustables para lectores de pantalla**:
  - Usar `Semantics(label, value, increasedValue, decreasedValue, onIncrease, onDecrease)` habilita gestos nativos de ajuste (deslizar arriba/abajo en TalkBack y VoiceOver).
  - `CustomSemanticsAction` permite exponer acciones adicionales (por ejemplo, *"Restablecer a 1 entrada"*) en el menú contextual del lector de pantalla.
- **Formularios accesibles (`lib/screens/form_tab.dart`)**:
  - Mantener siempre `labelText` persistente (nunca depender solo de `hintText`, que desaparece al escribir).
  - Añadir `helperText`, `errorText` y `autofillHints`.
  - Al fallar la validación, mover el foco programáticamente con `FocusNode.requestFocus()` al primer campo inválido y mostrar un resumen en una región `Semantics(liveRegion: true)`.
- **Diálogos (`showDialog`)**:
  - `AlertDialog` gestiona automáticamente la barrera semántica (evitando que el lector acceda al fondo) y restaura el foco al botón disparador al cerrarse. Marcar el título con `Semantics(header: true)` mejora la orientación inicial.

---

## 4. Contraste, Áreas Táctiles y Escalado Dinámico (WCAG 2.2)

- **Contraste de color (WCAG 1.4.3 / 1.4.6)**:
  - Texto normal: mínimo **4.5:1** (AA) / **7.0:1** (AAA). Texto grande o componentes UI: mínimo **3.0:1**.
  - En Dart/Flutter moderno, los componentes `color.r`, `color.g` y `color.b` ya vienen normalizados en `[0.0, 1.0]`, simplificando el cálculo de luminancia relativa W3C (`lib/utils/wcag_contrast.dart`).
- **Tamaño mínimo de área táctil**:
  - Android (Material): **48 × 48 dp** (`androidTapTargetGuideline`).
  - iOS (HIG): **44 × 44 pt** (`iOSTapTargetGuideline`).
  - Configurar `constraints: BoxConstraints(minWidth: 48, minHeight: 48)` en `IconButton` y `minimumSize: Size(48, 48)` en botones garantiza cumplimiento en ambas plataformas.
- **Escalado de texto hasta 200% (WCAG 1.4.4)**:
  - Respetar siempre `MediaQuery.textScalerOf(context)` y evitar contenedores con `height` fija alrededor de texto.
  - Usar `Wrap`, `Expanded`, `Flexible` y contenedores desplazables (`ListView`) para prevenir errores de `RenderFlex overflow` a `2.0x`.

---

## 5. Medición y Pruebas Automatizadas de Accesibilidad

### A. Medición interactiva en tiempo real (dentro de la app)
- **`showSemanticsDebugger: true`** en `MaterialApp`: superpone las cajas, etiquetas, estados y acciones reales del árbol semántico directamente sobre la interfaz. Ideal para demos, revisiones de diseño y depuración rápida.
- **Simulador de `TextScaler` (`1.0x` – `2.0x`)**: permite auditar visualmente el comportamiento del layout sin cambiar la configuración global del dispositivo (`lib/screens/metrics_tab.dart`).
- **Medidor de contraste en vivo**: valida pares de color frente a umbrales WCAG AA y AAA.

### B. Medición automatizada en CI (`test/accessibility_test.dart`)
Flutter incluye de fábrica 4 guías (`AccessibilityGuideline`) dentro de `flutter_test`:

| Guía oficial (`flutter_test`) | Qué verifica automáticamente |
| --- | --- |
| `androidTapTargetGuideline` | Todos los objetivos táctiles miden al menos `48 × 48 dp`. |
| `iOSTapTargetGuideline` | Todos los objetivos táctiles miden al menos `44 × 44 pt`. |
| `labeledTapTargetGuideline` | Todo nodo con acción `tap`/`longPress` expone una etiqueta o `tooltip` no vacío. |
| `textContrastGuideline` | El texto cumple ratio de contraste WCAG AA contra su fondo renderizado real. |

### Aprendizajes críticos al escribir tests de accesibilidad en Flutter
1. **Activar y liberar semántica en cada test**:
   ```dart
   final handle = tester.ensureSemantics();
   // ... pruebas y expectLater(tester, meetsGuideline(...))
   handle.dispose();
   ```
   Sin `tester.ensureSemantics()`, el árbol semántico no se construye durante el test.
2. **Probar también el caso negativo (regresión intencional)**:
   - Verificar `meetsGuideline(...)` en **Modo Accesible** y `doesNotMeetGuideline(...)` en **Modo Inaccesible** demuestra que la suite realmente detecta defectos y no aprueba por omisión.
3. **Trampa sutil con `GestureDetector` y `MinimumTapTargetGuideline`**:
   - Un `GestureDetector` pequeño (`20×20`) alrededor de un `Icon` sin etiqueta y sin `Semantics(container: true)` puede fusionar su acción `tap` en un ancestro más grande (`isMergedIntoParent == true`), haciendo que `androidTapTargetGuideline` lo pase por alto.
   - Adicionalmente, `MinimumTapTargetGuideline` omite nodos pegados exactamente al borde de un scrollable o del viewport (`_isAtBoundary`) para evitar falsos positivos por recorte de scroll.
4. **Cuidado con `IndexedStack` y el viewport por defecto (`800×600`) en tests**:
   - Cuando varias pestañas viven dentro de un `IndexedStack`, `find.byType(ListView).first` apunta siempre al primer tab (aunque esté oculto). Conviene asignar claves explícitas (`Key('form_list_view')`) o configurar `tester.view.physicalSize` (con `addTearDown(tester.view.reset)`) para interactuar con controles debajo de los 600 px.
5. **Prueba automatizada de escalado extremo (`2.0x`)**:
   - Renderizar la pantalla con `MediaQueryData(textScaler: TextScaler.linear(2.0))` y afirmar `expect(tester.takeException(), isNull)` convierte WCAG 1.4.4 en una prueba repetible de CI.

---

## 6. Flujo recomendado de verificación para equipos Flutter

1. **Durante el desarrollo**: activar `showSemanticsDebugger` y revisar el **Semantics Tree** en Flutter DevTools.
2. **En cada Pull Request (CI)**:
   ```bash
   flutter analyze
   flutter test
   ```
   Ejecutando las 4 `AccessibilityGuideline`, aserciones del árbol semántico (`tester.getSemantics`) y pruebas con `TextScaler.linear(2.0)`.
3. **Pruebas manuales y nativas antes de release**:
   - **Android**: TalkBack + *Google Accessibility Scanner*.
   - **iOS / macOS**: VoiceOver + *Xcode Accessibility Inspector*.
   - **Web / Desktop**: navegación exclusiva con teclado (`Tab`, `Shift+Tab`, `Enter`, `Space`, `Esc`).
