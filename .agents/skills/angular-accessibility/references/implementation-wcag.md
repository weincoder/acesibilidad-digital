# Implementación WCAG 2.2 AA en Angular

Patrones verificados para Angular moderno (standalone components, Signals y `@angular/cdk/a11y`).

---

## 1. Estructura de documento y Landmarks

- `src/index.html`:
  - Declarar idioma válido en `<html lang="es">` (o el idioma correspondiente, WCAG 3.1.1).
  - Incluir `<title>` descriptivo y actualizarlo por ruta con `TitleStrategy` o `route.title` (WCAG 2.4.2).
- Layout raíz:
  - Primer elemento enfocable: **Skip Link** hacia `#main-content` (WCAG 2.4.1):
    ```html
    <a class="skip-link" href="#main-content">Saltar al contenido principal</a>
    ```
  - Usar landmarks nativos: `<header>`, `<nav aria-label="...">`, `<main id="main-content" tabindex="-1">` y `<footer>`.
  - Mantener jerarquía de encabezados única (`<h1>` principal y luego `<h2>`, `<h3>` sin saltar niveles).

---

## 2. Bindings ARIA en plantillas Angular

Los atributos ARIA no son propiedades DOM estándar. Enlázalos siempre con `[attr.*]` y devuelve **`null`** cuando no apliquen para que Angular elimine el atributo del DOM:

```html
<input
  id="input-email"
  type="email"
  autocomplete="email"
  [attr.aria-required]="'true'"
  [attr.aria-invalid]="emailError() ? 'true' : null"
  [attr.aria-errormessage]="emailError() ? 'email-error' : null"
  [attr.aria-describedby]="emailError() ? 'email-error email-help' : 'email-help'"
/>
```

Evita:
- `[aria-invalid]="..."` (falla o no enlaza como atributo ARIA).
- `[attr.aria-invalid]="emailError() ? 'true' : 'false'"` si el campo ni siquiera ha sido validado aún (preferir `null` cuando no hay error).
- Depender solo de `placeholder` como etiqueta: `placeholder` desaparece al escribir y puede enmascarar errores en `axe-core` porque participa en `accname` como respaldo. Usar siempre `<label for="...">`.

---

## 3. Formularios accesibles (patrón compatible con VoiceOver y NVDA)

Un error frecuente en VoiceOver (macOS/iOS) es mover el foco directo a un `<input>` en el mismo tick en que cambia el estado de validación:
1. El DOM todavía no ha renderizado `<span id="email-error">` ni `aria-invalid="true"`.
2. Mover el foco al `<input>` interrumpe anuncios simultáneos de `role="alert"` / `LiveAnnouncer('assertive')`.

### Patrón recomendado (W3C WAI / GOV.UK)
1. Usar `<form novalidate (submit)="submitForm($event)">`.
2. Renderizar un **resumen de errores enfocable** (`#errorSummary`) con `tabindex="-1"`, `role="alert"` y enlaces/botones hacia cada campo con error.
3. En `submitForm()`:
   ```ts
   this.formSubmitted.set(true);
   if (this.formErrors().length > 0) {
     // 1. Garantizar que el resumen y aria-invalid/aria-errormessage ya existen en el DOM
     this.cdr.detectChanges();
     // 2. Enfocar el resumen de errores para que el lector lea el detalle completo
     this.errorSummaryRef?.nativeElement.focus();
     // 3. Refuerzo en 'polite' (no interrumpe el foco)
     this.liveAnnouncer.announce(summaryMessage, 'polite');
     return;
   }
   ```
4. En cada `<input>`, colocar el ID del error **primero** en `aria-describedby` (`'email-error email-help'`), antes que el texto de ayuda.

---

## 4. Anuncios dinámicos (`aria-live` vs. CDK `LiveAnnouncer`)

- **Región en vivo en el DOM** (`role="status"` + `aria-live="polite"`): ideal cuando el mensaje ya es visible en pantalla y cambia dinámicamente.
- **`LiveAnnouncer`** (`inject(LiveAnnouncer)` de `@angular/cdk/a11y`): ideal para feedback auditivo programático que no tiene un contenedor persistente (por ejemplo, "Filtro aplicado: 12 resultados").
- **Evitar duplicación en producción**: no anuncies el mismo mensaje a la vez en un contenedor `aria-live` visible y mediante `LiveAnnouncer.announce()`, ya que varios lectores de pantalla lo leerán dos veces.

---

## 5. Navegación por teclado, foco y diálogos modales

### Pestañas (`tablist` / `tab` / `tabpanel`)
- Aplicar **roving `tabindex`**: `[tabindex]="activeTab() === tab.id ? 0 : -1"`.
- Soportar `ArrowRight`, `ArrowLeft`, `Home` y `End` con `event.preventDefault()` y `.focus()` en el botón destino.

### Modales: `<dialog>` nativo vs. `cdkTrapFocus` / `@angular/cdk/dialog`
- **Modal propio sin overlays externos**: preferir `<dialog>` nativo con `.showModal()` (trampa de foco, *inertness*, top layer, `Esc` y retorno de foco nativos).
- **Apps con Angular Material / CDK Overlay** (tooltips, selectores o datepickers montados fuera del diálogo): usar `@angular/cdk/dialog` o un contenedor con:
  - `role="dialog"`, `aria-modal="true"`, `aria-labelledby="modal-title"`
  - `[cdkTrapFocus]="true"` y `[cdkTrapFocusAutoCapture]="true"`
  - Cierre con `Escape` y **retorno explícito del foco** al elemento disparador (`triggerRef.nativeElement.focus()`).

### `FocusMonitor` (`@angular/cdk/a11y`)
- Permite distinguir origen del foco (`keyboard`, `mouse`, `touch`, `program`).
- Liberar siempre en `ngOnDestroy()` con `this.focusMonitor.stopMonitoring(el)` para evitar fugas de memoria.

---

## 6. CSS accesible y contraste WCAG 2.2

- **Foco visible** (WCAG 2.4.7 / 2.4.11): nunca usar `outline: none` sin reemplazo de alto contraste.
  ```css
  :focus-visible {
    outline: 3px solid #0f62fe;
    outline-offset: 2px;
  }
  ```
- **Skip Link visible al enfocar**:
  ```css
  .skip-link {
    position: absolute;
    left: -9999px;
  }
  .skip-link:focus-visible {
    left: 1rem;
    top: 1rem;
    z-index: 1000;
  }
  ```
- **Movimiento reducido** (WCAG 2.3.3):
  ```css
  @media (prefers-reduced-motion: reduce) {
    *, *::before, *::after {
      animation-duration: 0.01ms !important;
      transition-duration: 0.01ms !important;
      scroll-behavior: auto !important;
    }
  }
  ```
- **Objetivos táctiles** (WCAG 2.2 SC 2.5.8): mínimo `24×24px`, recomendado `min-width: 44px; min-height: 44px`.
- **Contraste** (WCAG 1.4.3 / 1.4.6): texto normal `>= 4.5:1` (AA) / `>= 7.0:1` (AAA); texto grande o bordes/íconos de control `>= 3.0:1`.
