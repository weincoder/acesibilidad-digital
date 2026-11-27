---
name: angular-accessibility
description: >-
  Use this skill when implementing, auditing, testing, or setting up CI/CD
  pipelines for WCAG 2.2 AA digital accessibility in Angular applications
  (HTML semantics, ARIA bindings, @angular/cdk/a11y, keyboard navigation,
  accessible forms, Vitest/Jest + axe-core, Playwright + @axe-core/playwright,
  Lighthouse CI, and GitHub Actions).
---

# Angular Accessibility (WCAG 2.2 AA): Implementación, Testing y CI

Guía operativa para diseñar, auditar, probar y automatizar en CI la accesibilidad digital en proyectos Angular modernos (standalone components, Signals y `@angular/cdk/a11y`).

## Cuándo cargar cada referencia

Para mantener el contexto enfocado, lee solo el documento correspondiente a la tarea actual:

- **Implementación de componentes, ARIA, foco, formularios y CSS**: [implementation-wcag.md](./references/implementation-wcag.md)
- **Pruebas unitarias/componentes (Vitest/Jest + `axe-core`) y E2E (Playwright)**: [testing-axe-vitest.md](./references/testing-axe-vitest.md)
- **Configuración de linters, quality gates y CI/CD**: [ci-cd-setup.md](./references/ci-cd-setup.md)
- **Plantillas listas para copiar**:
  - Workflow CI: [github-actions-a11y.yml](./examples/github-actions-a11y.yml)
  - Test E2E con contraste real: [playwright-a11y.spec.ts](./examples/playwright-a11y.spec.ts)
- **Script ejecutable de auditoría estática**: [a11y-static-check.mjs](./scripts/a11y-static-check.mjs)

---

## Flujo de trabajo recomendado

### 1. Auditar estado base del proyecto
Ejecuta el script de comprobación estática apuntando a la raíz del proyecto Angular:

```bash
node .agents/skills/angular-accessibility/scripts/a11y-static-check.mjs <ruta-proyecto-angular>
```

Revisa además si el proyecto ya cuenta con `@angular/cdk`, `axe-core` y `@angular-eslint/template/accessibility`.

### 2. Implementar patrones WCAG 2.2 AA
Consulta [implementation-wcag.md](./references/implementation-wcag.md) y aplica en orden:
1. **Documento y landmarks**: `<html lang>`, `<title>`, Skip Link (`#main-content`), `<header>`, `<nav>`, `<main tabindex="-1">`, `<footer>` y jerarquía sin saltos de encabezados (`h1 -> h2 -> h3`).
2. **HTML nativo antes que ARIA**: `<button type="button">`, `<label for>`, `<fieldset>`/`<legend>`, `<dialog>` (cuando no haya conflictos con overlays externos) o `@angular/cdk/dialog` / `cdkTrapFocus`.
3. **Bindings ARIA limpios**: usar siempre `[attr.aria-*]` y `[attr.role]` devolviendo `null` cuando no apliquen (evita renderizar `"false"` o `"undefined"`).
4. **Teclado y foco**: roving `tabindex` en `tablist`/menús, foco visible (`:focus-visible`), `@media (prefers-reduced-motion: reduce)` y áreas interactivas mínimas `>= 44×44px`.
5. **Formularios compatibles con VoiceOver/NVDA**: sincronizar DOM (`ChangeDetectorRef.detectChanges()`) antes de mover el foco al resumen de errores (`role="alert" tabindex="-1"`), listar el error **primero** en `aria-describedby` y añadir `aria-invalid` + `aria-errormessage`.
6. **Anuncios dinámicos**: elegir **uno** entre región `aria-live="polite"` visible o `LiveAnnouncer` de `@angular/cdk/a11y` para el mismo mensaje (evitar lectura duplicada).

### 3. Escribir pruebas automatizadas en 3 capas
Consulta [testing-axe-vitest.md](./references/testing-axe-vitest.md) y cubre:
1. **Capa estática**: script [a11y-static-check.mjs](./scripts/a11y-static-check.mjs) + `@angular-eslint/template/accessibility`.
2. **Capa de componentes (Vitest/Jest + `jsdom` + `axe-core`)**:
   - Ejecutar `axe.run(el, { runOnly: ['wcag2a','wcag2aa','wcag21a','wcag21aa','wcag22aa'], rules: { 'color-contrast': { enabled: false } } })` sobre cada vista/estado (incluidos errores y modales abiertos).
   - **Nota crítica**: en `jsdom` deshabilitar `color-contrast` (no renderiza canvas/CSS computado) y cubrir contraste con tests unitarios matemáticos sobre tokens de color + E2E en navegador real.
   - Escribir pruebas funcionales de teclado (`ArrowRight`, `Home`, `End`, `Escape`), `document.activeElement` y `vi.spyOn(LiveAnnouncer, 'announce')`.
   - Incluir al menos una prueba negativa controlada (regresión) para confirmar que `axe-core` realmente detecta fallos.
3. **Capa E2E en navegador real (Playwright + `@axe-core/playwright`)**:
   - Usar [playwright-a11y.spec.ts](./examples/playwright-a11y.spec.ts) para validar `color-contrast` real, foco visible y reflow al 200%/400%.

### 4. Configurar CI/CD
Consulta [ci-cd-setup.md](./references/ci-cd-setup.md) y adapta [github-actions-a11y.yml](./examples/github-actions-a11y.yml) para fallar el PR ante cualquier violación WCAG AA, advertencia de linter accesible o regresión de bundle (si usas `axe-core` en runtime, impórtalo siempre con `await import('axe-core')`).

---

## Verificación final (Validation Steps)

Antes de dar la tarea por terminada, valida en la raíz del proyecto Angular:

1. **Auditoría estática**:
   ```bash
   node .agents/skills/angular-accessibility/scripts/a11y-static-check.mjs <ruta-proyecto-angular>
   ```
   Debe terminar con código `0` y `0` fallos críticos.
2. **Linting (si ESLint está configurado)**:
   ```bash
   npm run lint
   ```
3. **Tests de accesibilidad sin modo watch**:
   ```bash
   npm run test:ci   # o: npx ng test --watch=false
   ```
   Verificar que todas las suites `axe-core` y de teclado/foco pasen con `0` violaciones.
4. **Build de producción sin advertencias de bundle**:
   ```bash
   npm run build
   ```
   Confirmar que no se excedieron budgets ni hay imports estáticos de librerías de auditoría en el bundle inicial.
