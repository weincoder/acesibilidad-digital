# Aprendizajes de Accesibilidad Digital en Angular (WCAG 2.2 AA)

Este documento recopila los aprendizajes técnicos, patrones recomendados y hallazgos prácticos obtenidos al diseñar, implementar y medir accesibilidad en la app demo [`angular-a11y-demo/`](angular-a11y-demo/) con **Angular 22**, **`@angular/cdk/a11y`**, **Vitest** y **`axe-core`**.

---

## 1. Semántica HTML, Landmarks y ARIA en Plantillas Angular

En web, los lectores de pantalla (**NVDA**, **JAWS**, **VoiceOver**) y los usuarios de teclado dependen del **Accessibility Tree** que construye el navegador a partir del DOM.

### Patrones clave implementados
- **Metadatos del documento (`src/index.html`)**: definir `<html lang="es">` (WCAG 3.1.1) para la pronunciación correcta del lector de pantalla y `<title>` descriptivo (WCAG 2.4.2).
- **Landmarks nativos (`src/app/app.html`)**: estructurar la página con `<header>`, `<nav aria-label="...">`, `<main id="main-content" tabindex="-1">` y `<footer>`, evitando `<div>` genéricos para regiones estructurales.
- **Skip Link (`Saltar al contenido principal`)**: primer elemento enfocable de la página, oculto visualmente hasta recibir foco con `Tab` (`src/styles.css`), cumpliendo WCAG 2.4.1 (*Bypass Blocks*).
- **HTML nativo antes que ARIA**: usar `<button type="button">`, `<label for="...">`, `<fieldset>`/`<legend>` e `<input>` nativos en lugar de reconstruir controles con `<div>` clicables.
- **Binding dinámico de atributos ARIA en Angular**:
  - En Angular los atributos ARIA no son propiedades DOM estándar, por lo que deben enlazarse siempre con `[attr.aria-*]` y `[attr.role]`.
  - Pasar `null` cuando un atributo no aplica (por ejemplo `[attr.aria-invalid]="nameError() ? 'true' : null"`) elimina el atributo del DOM de forma limpia en lugar de renderizar `"false"` o `"undefined"`.

---

## 2. Capacidades clave de `@angular/cdk/a11y`

El CDK oficial de Angular resuelve problemas complejos de accesibilidad que son difíciles de mantener manualmente:

1. **`LiveAnnouncer`**:
   - Inyectado con `inject(LiveAnnouncer)` en `src/app/app.ts`, gestiona una región `aria-live` global para anunciar eventos dinámicos (`polite` para confirmaciones o cambios de contador, `assertive` para errores de formulario) sin acoplar texto oculto en cada componente.
   - Es fácil de probar en unit tests espiando el método: `vi.spyOn(TestBed.inject(LiveAnnouncer), 'announce')`.
2. **`cdkTrapFocus` y `cdkTrapFocusAutoCapture`**:
   - Aplicados sobre el contenedor del diálogo modal (`role="dialog" aria-modal="true" aria-labelledby="modal-title"`), mantienen el foco de teclado dentro del modal mientras permanece abierto.
   - Se complementan con cierre por tecla `Escape` (`@HostListener('document:keydown.escape')`) y restauración del foco al botón que abrió el modal (`modalTriggerRef.nativeElement.focus()`).
3. **`FocusMonitor`**:
   - Permite detectar si un elemento recibió foco por `keyboard`, `mouse`, `touch` o `program`.
   - **Buena práctica**: detener siempre el monitoreo en `ngOnDestroy()` (`focusMonitor.stopMonitoring(el)`) para evitar fugas de memoria.

---

## 3. Navegación por Teclado y Formularios Accesibles

### Patrón ARIA de pestañas (`tablist` / `tab` / `tabpanel`)
- Uso de **roving `tabindex`**: solo la pestaña activa tiene `tabindex="0"` y las demás `-1`, de modo que `Tab` entra al grupo de pestañas una sola vez.
- Navegación interna implementada con `ArrowRight`, `ArrowLeft`, `Home` y `End` (con `event.preventDefault()` y `.focus()` explícito en el botón destino).

### Formularios accesibles con Signals (`src/app/app.ts` y `src/app/app.html`)
- Usar `<form novalidate>` para ofrecer errores consistentes y accesibles controlados por la app.
- Enlazar cada `<input>` con `<label for="...">`, `autocomplete`, `aria-required="true"`, `aria-invalid="true"`, `aria-errormessage` y `aria-describedby` (colocando el **error primero**, ej. `'email-error email-help'`, antes que el texto de ayuda).
- Mostrar un resumen de errores enfocable (`tabindex="-1"`, `role="alert"`, `aria-labelledby`) con botones/enlaces directos a cada campo inválido.

### Aprendizaje real con VoiceOver: colisión entre `.focus()` y anuncios de error
Al probar el formulario con **VoiceOver en macOS**, detectamos dos causas por las que el lector cortaba el mensaje de error y solo leía el `<label>` del campo de correo:
1. **Timing de Change Detection**: llamar `emailInput.focus()` en el mismo tick que `formSubmitted.set(true)` ocurría *antes* de que Angular renderizara `<span id="email-error">` y `aria-invalid="true"` en el DOM.
2. **Interrupción de foco sobre `aria-live`**: en VoiceOver, mover el foco a un `<input>` interrumpe inmediatamente los anuncios simultáneos de `role="alert"` / `LiveAnnouncer('assertive')`.
- **Solución aplicada (patrón W3C WAI / GOV.UK)**:
  1. Ejecutar `ChangeDetectorRef.detectChanges()` antes de mover el foco para garantizar que el resumen de errores y los atributos ARIA ya existan en el DOM.
  2. Mover el foco al **resumen de errores** (`#errorSummary` con `tabindex="-1"` y enlaces a cada campo) para que VoiceOver lea el error completo sin ser interrumpido por el label del input, reforzando con `LiveAnnouncer(..., 'polite')`.
  3. Al pulsar el enlace del error hacia el campo, VoiceOver ya encuentra `aria-invalid="true"`, `aria-errormessage` y `aria-describedby="email-error email-help"` listos en el DOM.

### Aprendizaje real sobre `placeholder` y `axe-core` (`accname`)
- Durante las pruebas automatizadas con `axe-core`, comprobamos que un `<input placeholder="Ej. Sofía">` sin `<label>` **puede no disparar** la regla WCAG 2.0 A `label`, porque según el algoritmo *Accessible Name and Description Computation* (`accname`), `placeholder` funciona como nombre accesible de respaldo (fallando únicamente reglas de buenas prácticas como `label-title-only`).
- En cambio, el anti-patrón real de usar `<span>Nombre</span><input type="text">` sin `<label for>` ni `placeholder` sí viola directamente la regla `label` de WCAG 2.0 A.
- **Conclusión**: nunca depender solo de `placeholder` (desaparece al escribir y falla a nivel cognitivo/visual), y recordar que las herramientas automáticas no capturan todos los problemas de usabilidad accesible.

---

## 4. CSS Accesible, Contraste WCAG 2.2 y Optimización de Bundle

### Estilos inclusivos (`src/styles.css` y `src/app/app.css`)
- **Foco visible (`:focus-visible`)**: contorno nítido de `3px solid` con `outline-offset: 2px` (WCAG 2.4.7 / 2.4.11) sin desactivar nunca el `outline` por estética.
- **Movimiento reducido**: respetar `@media (prefers-reduced-motion: reduce)` (WCAG 2.3.3).
- **Objetivos táctiles**: `min-height: 44px` / `48px` en botones y controles interactivos (superando el mínimo de `24×24px` de WCAG 2.2 SC 2.5.8).
- **Utilidad `.sr-only`**: texto disponible para lectores de pantalla sin afectar el diseño visual.
- **Cálculo de contraste (`src/app/utils/wcag-contrast.ts`)**: validación matemática exacta de luminancia relativa W3C (`>= 4.5:1` AA normal, `>= 3.0:1` AA grande, `>= 7.0:1` AAA).

### Aprendizaje de rendimiento al integrar `axe-core` en el navegador
- Importar `axe-core` de forma estática en `A11yAuditService` provocó dos advertencias en `ng build`:
  1. El bundle inicial subió de **259 kB** a **942 kB** (excediendo el presupuesto de `500 kB`).
  2. Advertencia de optimización por módulo CommonJS (`axe-core` no es ESM).
- **Solución aplicada**:
  - Carga diferida mediante `const axeModule = await import('axe-core')` dentro de `runAudit()` (`src/app/services/a11y-audit.service.ts`), aislando `axe-core` en un *lazy chunk* que solo se descarga si el usuario pulsa auditar.
  - Declarar `"allowedCommonJsDependencies": ["axe-core"]` en `angular.json`.
  - Ajustar el presupuesto `anyComponentStyle` cuando el estilo del componente crece.
- **Resultado**: bundle inicial de **259.81 kB** (72.12 kB transferidos) y `ng build` con **0 advertencias**.

---

## 5. Medición y Pruebas Automatizadas en Angular 22

El proyecto implementa una estrategia de medición en **3 capas** (`npm run audit:a11y`):

### Capa 1 — Auditoría estática (`scripts/a11y-static-audit.mjs`)
Valida de forma instantánea invariantes estructurales del proyecto (`lang`, `<title>`, Skip Link, landmarks, `:focus-visible`, `prefers-reduced-motion` y `cdkTrapFocus`). En equipos de producción se complementa con `@angular-eslint/template/accessibility`.

### Capa 2 — Pruebas de componentes con Vitest + `jsdom` + `axe-core` (`src/app/app.spec.ts`)
- Angular 22 utiliza `@angular/build:unit-test` con **Vitest + `jsdom`**, permitiendo ejecutar `axe-core` en ~1.5 segundos en CI sin levantar un navegador completo.
- **Limitación importante de `jsdom`**: `jsdom` no calcula estilos visuales ni implementa `HTMLCanvasElement.getContext()`, por lo que la regla `color-contrast` de `axe-core` debe deshabilitarse en tests con `jsdom`:
  ```ts
  axe.run(element, {
    runOnly: { type: 'tag', values: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa'] },
    rules: { 'color-contrast': { enabled: false } },
  });
  ```
- **Cómo cubrir contraste de forma fiable**:
  1. Pruebas unitarias matemáticas sobre los tokens de color (`wcag-contrast.ts`).
  2. Auditoría en vivo en el navegador real (`A11yAuditService`, donde `color-contrast` sí corre).
  3. En pipelines E2E: **Playwright + `@axe-core/playwright`** y **Lighthouse CI**.
- **Validación positiva y negativa**:
  - Verificar `expect(results.violations).toEqual([])` en **todas** las pestañas en Modo Accesible.
  - Verificar que al activar Modo Inaccesible `axe-core` detecta exactamente `image-alt`, `button-name` y `label`, confirmando que los tests atrapan regresiones reales.
- **Pruebas funcionales de accesibilidad**: validar eventos de teclado (`ArrowRight`, `Home`, `End`), `aria-invalid`, `role="alert"`, `LiveAnnouncer`, `role="dialog"`, `aria-modal="true"` y cierre con `Escape`.

### Capa 3 — Medición en vivo en el navegador (`A11yAuditService`)
Permite auditar el DOM real con un clic desde la pestaña **Medición (axe-core)**, mostrando reglas aprobadas, número de violaciones, severidad (`critical`, `serious`, `moderate`) y etiquetas WCAG afectadas.

---

## 6. Flujo recomendado de verificación para equipos Angular

1. **Durante el desarrollo**:
   - Activar `@angular-eslint/template/accessibility` en el IDE.
   - Inspeccionar el **Accessibility Tree** en Chrome DevTools y probar la navegación completa solo con teclado (`Tab`, `Shift+Tab`, `Enter`, `Space`, flechas y `Esc`).
2. **En cada Pull Request (CI)**:
   ```bash
   npm run audit:a11y   # Auditoría estática + Vitest + axe-core
   npm run build        # Verificar presupuestos y 0 advertencias
   ```
   Complementar en CI con `@axe-core/playwright` y **Lighthouse CI** (`accessibility >= 0.95`) para validar contraste renderizado y layout real.
3. **Antes de release (pruebas manuales)**:
   - Lectores de pantalla reales: **VoiceOver** (macOS/Safari) y **NVDA** (Windows/Firefox o Chrome).
   - Zoom de navegador al **200%** y **400%** (WCAG 1.4.4 / 1.4.10 Reflow) y modo de alto contraste / movimiento reducido del SO.
