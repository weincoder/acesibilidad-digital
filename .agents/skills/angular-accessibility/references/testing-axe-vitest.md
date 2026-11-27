# Testing de Accesibilidad en Angular (3 Capas)

Estrategia práctica para validar accesibilidad en desarrollo y CI combinando velocidad (unit/component tests) con fidelidad visual (navegador real).

---

## Capa 1 — Auditoría estática y Linting (segundos)

1. **`@angular-eslint/template/accessibility`** (en tiempo de escritura y CI):
   Detecta en plantillas HTML: imágenes sin `alt`, eventos `(click)` en elementos no interactivos sin teclado, `tabindex` positivos, labels desconectados, `autofocus`, etc.
2. **Script estático de invariantes** ([a11y-static-check.mjs](../scripts/a11y-static-check.mjs)):
   Comprueba `<html lang>`, `<title>`, Skip Link, landmarks, `:focus-visible`, `prefers-reduced-motion` y anti-patrones comunes en CSS/HTML.

---

## Capa 2 — Pruebas de componentes con Vitest / Jest + `jsdom` + `axe-core`

Permite ejecutar auditorías WCAG 2.2 AA en ~1-2 segundos sin levantar un navegador.

### Helper reutilizable para `jsdom`
```ts
import axe from 'axe-core';

export async function runAxeInJsdom(element: HTMLElement) {
  // jsdom no calcula layout/canvas: deshabilitar color-contrast aquí
  // y cubrirlo con tests unitarios de paleta + Playwright en navegador real.
  return axe.run(element, {
    runOnly: {
      type: 'tag',
      values: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa'],
    },
    rules: {
      'color-contrast': { enabled: false },
    },
  });
}
```

### Qué probar en cada componente o pantalla clave
1. **Auditoría `axe-core` en todos los estados relevantes**:
   - Estado inicial, cada pestaña/vista, estado con errores de validación visibles y estado con modales/diálogos abiertos:
     ```ts
     const results = await runAxeInJsdom(fixture.nativeElement as HTMLElement);
     expect(results.violations).toEqual([]);
     ```
2. **Navegación por teclado y gestión de foco**:
   - Despachar `KeyboardEvent('keydown', { key: 'ArrowRight' | 'ArrowLeft' | 'Home' | 'End' | 'Escape' })`.
   - Verificar `document.activeElement` al enviar un formulario inválido (foco en resumen de errores), al pulsar el enlace del error (foco en el `<input>`), y al cerrar un modal (retorno al botón disparador).
3. **Atributos ARIA y `LiveAnnouncer`**:
   - Comprobar `aria-invalid`, `aria-errormessage`, `aria-describedby` (error antes de ayuda), `aria-expanded`, `aria-selected`, `role="dialog"`, `aria-modal="true"`.
   - Espiar `LiveAnnouncer`:
     ```ts
     const announcer = TestBed.inject(LiveAnnouncer);
     const spy = vi.spyOn(announcer, 'announce');
     // ... acción ...
     expect(spy).toHaveBeenCalledWith(expect.stringContaining('error'), 'polite');
     ```
4. **Contraste matemático sobre tokens de diseño**:
   - Escribir tests unitarios sobre la función de luminancia relativa W3C para validar los pares foreground/background definidos en el design system (`>= 4.5:1` AA, `>= 7.0:1` AAA).
5. **Prueba negativa de sanidad (anti-regresión)**:
   - Cuando exista un estado/fixture inválido o modo de prueba, verificar que `axe-core` efectivamente reporta `image-alt`, `button-name` o `label`. Esto evita falsos positivos silenciosos en la configuración de `axe`.

---

## Capa 3 — E2E en navegador real (Playwright + `@axe-core/playwright` y Lighthouse CI)

`jsdom` **no** puede medir:
- Contraste real de colores sobre gradientes, imágenes o variables CSS heredadas (`color-contrast`).
- Visibilidad del foco (`:focus-visible`) y tamaño real de áreas táctiles (`getBoundingClientRect()`).
- Reflow al 200% / 400% (WCAG 1.4.4 / 1.4.10) sin scroll horizontal.

Usa [playwright-a11y.spec.ts](../examples/playwright-a11y.spec.ts) para ejecutar `AxeBuilder` en Chromium real con `wcag2a`, `wcag2aa`, `wcag21a`, `wcag21aa` y `wcag22aa` **incluyendo `color-contrast`**, y complementa con Lighthouse CI (`categories:accessibility >= 0.95`).

---

## Qué NO cubren las pruebas automatizadas (checklist manual pre-release)

Las herramientas automáticas capturan ~30–50% de las barreras WCAG. Antes de release validar manualmente:
- Recorrido completo solo con teclado (`Tab`, `Shift+Tab`, `Enter`, `Space`, flechas, `Esc`) sin trampas de foco inesperadas.
- Lectores de pantalla reales: **VoiceOver** (macOS/Safari) y **NVDA** (Windows/Chrome o Firefox).
- Zoom del navegador al **200%** y **400%** (viewport de `320px` CSS) verificando que no hay pérdida de contenido ni scroll bidireccional.
- Preferencias del SO: alto contraste (*Forced Colors*) y movimiento reducido.
