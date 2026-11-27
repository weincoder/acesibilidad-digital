# A11y Lab — Demos de Implementación y Medición de Accesibilidad en Angular y Flutter

[![Angular Accessibility CI](https://github.com/weincoder/acesibilidad-digital/actions/workflows/angular-a11y.yml/badge.svg)](https://github.com/weincoder/acesibilidad-digital/actions/workflows/angular-a11y.yml)
[![Flutter Accessibility CI](https://github.com/weincoder/acesibilidad-digital/actions/workflows/flutter-a11y.yml/badge.svg)](https://github.com/weincoder/acesibilidad-digital/actions/workflows/flutter-a11y.yml)

Este repositorio contiene **dos aplicaciones demo equivalentes** —una en **Angular 22** y otra en **Flutter 3.50**— diseñadas para mostrar de forma práctica cómo **implementar** y **medir** accesibilidad digital bajo **WCAG 2.2 AA** en ambas tecnologías.

Ambas aplicaciones comparten el mismo dominio (**A11y Lab: Reserva de Taller Inclusivo**) e incluyen un conmutador global **Modo Accesible vs. Modo Inaccesible (Antes / Después)** para observar en tiempo real cómo los anti-patrones rompen la experiencia y cómo las pruebas automatizadas los detectan.

---

## Estructura del Repositorio

```text
acesibilidad-digital/
├── README.md                  # Esta guía comparativa
├── .agents/skills/            # Skills reutilizables (angular-accessibility y flutter-accessibility)
├── .github/workflows/         # Pipelines de GitHub Actions para accesibilidad en Angular y Flutter
├── angular-a11y-demo/         # App Web Angular 22 + @angular/cdk/a11y + axe-core + Vitest
└── flutter_a11y_demo/         # App Multiplataforma Flutter 3.50 + Semantics + AccessibilityGuideline
```

---

## Comparativa: Implementación y Medición (Angular vs. Flutter)

| Dimensión WCAG 2.2 | Angular (`angular-a11y-demo`) | Flutter (`flutter_a11y_demo`) |
| --- | --- | --- |
| **Árbol semántico y encabezados** | Landmarks HTML5 (`<header>`, `<nav>`, `<main>`, `<footer>`), jerarquía `h1 -> h2 -> h3`, skip link (`Saltar al contenido principal`). | `Semantics(header: true, label: ..., toggled: ...)`, `MergeSemantics` para agrupar tarjetas, `ExcludeSemantics` para íconos decorativos. |
| **Anuncios dinámicos (lectores de pantalla)** | Regiones `role="status"` / `aria-live="polite"` / `role="alert"` y `LiveAnnouncer` de `@angular/cdk/a11y`. | `Semantics(liveRegion: true)` y `SemanticsService.sendAnnouncement(...)`. |
| **Formularios y errores** | `<label for>`, `aria-required`, `aria-invalid`, `aria-describedby`, resumen con `role="alert"` y `.focus()` al primer campo inválido. | `TextFormField` con `labelText`, `helperText`, `errorText`, `autofillHints`, `SwitchListTile`, `liveRegion` y `FocusNode.requestFocus()`. |
| **Teclado, foco y diálogos** | Patrón ARIA `tablist`/`tab`/`tabpanel` con flechas (`←`, `→`, `Home`, `End`), modal con `cdkTrapFocus` + cierre con `Esc` + retorno de foco, `FocusMonitor` y `:focus-visible`. | `FocusTraversalGroup` + `OrderedTraversalPolicy` (`NumericFocusOrder`), `showDialog` con barrera semántica y retorno de foco, `onIncrease`/`onDecrease` y `CustomSemanticsAction`. |
| **Contraste y escalado** | Utilidad `wcag-contrast.ts` (AA `>= 4.5:1`, AAA `>= 7:1`), calculadora interactiva, `prefers-reduced-motion`. | Utilidad `wcag_contrast.dart`, simulador en vivo de `MediaQuery.textScaler` hasta **200% (WCAG 1.4.4)** y calculadora de contraste. |
| **Áreas táctiles** | Botones `>= 44x44px` / `48x48px` (WCAG 2.2 SC 2.5.8). | `BoxConstraints(minWidth: 48, minHeight: 48)` verificado por `androidTapTargetGuideline` (48dp) e `iOSTapTargetGuideline` (44pt). |
| **Inspección en vivo dentro de la app** | **Auditoría `axe-core` en tiempo real** sobre el DOM (reglas `wcag2a`, `wcag2aa`, `wcag21aa`, `wcag22aa`). | Interruptor **`showSemanticsDebugger`** para superponer en vivo el árbol semántico real de TalkBack/VoiceOver. |
| **Medición automatizada (CI)** | `npm run audit:a11y`: auditoría estática + **Vitest + `axe-core`** verificando 0 violaciones en Modo Accesible y detección real en Modo Inaccesible. | `flutter test`: valida las 4 **`AccessibilityGuideline`** oficiales (`androidTapTarget`, `iOSTapTarget`, `labeledTapTarget`, `textContrast`), árbol semántico y escalado 2.0x sin overflow. |

---

## Cómo ejecutar cada demo y sus mediciones

### 1. Angular (`angular-a11y-demo`)

```bash
cd angular-a11y-demo

# Ejecutar servidor de desarrollo (http://localhost:4200)
npm start

# Ejecutar auditoría estática + suite de accesibilidad con Vitest y axe-core
npm run audit:a11y

# Compilar build de producción
npm run build
```

**Qué probar en la app Angular:**
1. Navega con `Tab` al cargar la página para ver el **Skip Link** (`Saltar al contenido principal`).
2. Muévete entre pestañas con las flechas `←`, `→`, `Home` y `End`.
3. En **Teclado y Modal**, abre el diálogo modal y verifica que `Tab` queda atrapado (`cdkTrapFocus`) y `Esc` devuelve el foco al botón origen.
4. Ve a **Medición (axe-core)** y pulsa **Ejecutar auditoría axe-core ahora**:
   - En **Modo Accesible**: `0` violaciones WCAG.
   - Cambia a **Modo Inaccesible** (botón superior derecho) y vuelve a auditar: `axe-core` reportará violaciones reales (`image-alt`, `button-name`, `color-contrast`, etc.).

> **Nota técnica sobre CI en Web:** En `jsdom` (Vitest) la regla `color-contrast` de `axe-core` se deshabilita porque `jsdom` no calcula estilos visuales/canvas; por ello se complementa con pruebas unitarias matemáticas de luminancia (`wcag-contrast.ts`), auditoría en navegador real (`A11yAuditService`), y en pipelines E2E se recomienda `@axe-core/playwright` o Lighthouse CI.

---

### 2. Flutter (`flutter_a11y_demo`)

```bash
cd flutter_a11y_demo

# Ejecutar análisis estático
flutter analyze

# Ejecutar suite completa de pruebas automatizadas de accesibilidad
flutter test

# Ejecutar la app (ejemplo en macOS o Chrome)
flutter run -d chrome
# o en macOS / simulador iOS / emulador Android:
flutter run
```

**Qué probar en la app Flutter:**
1. En el `AppBar` (o en la pestaña **Medición**), activa **Semantics Debugger** (`showSemanticsDebugger`) para visualizar los rectángulos y etiquetas exactas que reciben TalkBack y VoiceOver.
2. En la pestaña **Medición**, desliza el control de **Escalado dinámico de texto** hasta **200%** para comprobar que la interfaz se adapta sin recortes ni errores de overflow.
3. En **Foco**, recorre los botones con `Tab` para ver el orden lógico impuesto por `OrderedTraversalPolicy` y prueba el contador ajustable compatible con gestos de incremento/decremento.
4. Alterna el interruptor de **Modo Accesible / Inaccesible** y revisa `test/accessibility_test.dart`: verás cómo en Modo Accesible pasan las 4 guías oficiales (`meetsGuideline`) y en Modo Inaccesible todas fallan (`doesNotMeetGuideline`), demostrando la capacidad real de detección en CI.

---

## Recomendaciones para llevar la medición a producción (CI/CD)

1. **Angular / Web:**
   - **Linting en desarrollo:** `@angular-eslint/template/accessibility` para detectar problemas en plantillas HTML al escribir código.
   - **Pruebas de componentes:** `axe-core` en Vitest/Jest (como en `src/app/app.spec.ts`).
   - **Pruebas E2E con contraste real:** Playwright + `@axe-core/playwright` y **Lighthouse CI** (umbral mínimo `accessibility >= 0.95`).
   - **Pruebas manuales:** Teclado puro + NVDA (Windows) / VoiceOver (macOS).
2. **Flutter / Móvil:**
   - **Pruebas de widgets en CI:** Las 4 `AccessibilityGuideline` de `flutter_test` en cada pantalla clave + pruebas con `TextScaler.linear(2.0)`.
   - **Herramientas nativas del SO:** **Accessibility Scanner** (Android / TalkBack) y **Accessibility Inspector** de Xcode (iOS / VoiceOver).
   - **Inspección visual:** `showSemanticsDebugger: true` y Flutter DevTools (Semantics Tree).
