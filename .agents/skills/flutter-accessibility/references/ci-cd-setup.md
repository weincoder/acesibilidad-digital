# Configuración de CI/CD para Accesibilidad en Flutter

Cómo automatizar las comprobaciones de accesibilidad en cada Pull Request y qué validar manualmente antes de cada release.

---

## 1. Quality Gates recomendados en CI

| Etapa | Comando / Herramienta | Criterio de fallo (Gate) |
| --- | --- | --- |
| 1. Análisis estático Dart/Flutter | `flutter analyze` | Cualquier error, warning o API deprecada (`SemanticsService.announce`, etc.) |
| 2. Verificación estática de anti-patrones a11y | [flutter-a11y-check.sh](../scripts/flutter-a11y-check.sh) | Uso de APIs deprecadas o tests de a11y sin `ensureSemantics()` |
| 3. Pruebas de widgets y `AccessibilityGuideline` | `flutter test --reporter expanded` | Cualquier violación de `androidTapTarget`, `iOSTapTarget`, `labeledTapTarget`, `textContrast` o overflow a `TextScaler.linear(2.0)` |
| 4. Verificación en suite dedicada (opcional) | `flutter test test/accessibility_test.dart` | Bloqueo inmediato de PR ante regresiones de accesibilidad |

---

## 2. Plantilla de GitHub Actions y adaptación a otros CI

- Plantilla completa lista para copiar: [github-actions-a11y.yml](../examples/github-actions-a11y.yml).
- **Adaptación rápida a GitLab CI / Azure DevOps / Bitbucket**: en una imagen con Flutter SDK instalado (por ejemplo `ghcr.io/cirruslabs/flutter:stable`), ejecuta:
  ```bash
  flutter pub get
  bash .agents/skills/flutter-accessibility/scripts/flutter-a11y-check.sh .
  ```
  El script ejecuta los chequeos estáticos, `flutter analyze` y `flutter test --reporter expanded`.

---

## 3. Verificación en desarrollo y pre-release (lo que CI no reemplaza)

1. **Durante el desarrollo**:
   - Activar `showSemanticsDebugger: true` en `MaterialApp` para inspeccionar visualmente los rectángulos, etiquetas, estados y acciones que expones a TalkBack y VoiceOver.
   - Revisar el **Semantics Tree** en Flutter DevTools.
2. **Antes de publicar a tiendas (pruebas en dispositivo real)**:
   - **Android**: recorrer flujos críticos con **TalkBack** activado y auditar pantallas con **Google Accessibility Scanner**.
   - **iOS / macOS**: recorrer flujos con **VoiceOver** y auditar con **Xcode Accessibility Inspector** (incluyendo *Dynamic Type* grande).
   - **Web / Desktop**: recorrer la app completa únicamente con teclado (`Tab`, `Shift+Tab`, `Enter`, `Space`, flechas y `Esc`).
