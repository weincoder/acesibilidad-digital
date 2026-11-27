# Configuración de CI/CD para Accesibilidad en Angular

Cómo estructurar un pipeline rápido y confiable que bloquee regresiones de accesibilidad en cada Pull Request.

---

## 1. Dependencias y scripts recomendados (`package.json`)

```json
{
  "scripts": {
    "lint": "ng lint",
    "test:ci": "ng test --watch=false",
    "audit:a11y:static": "node .agents/skills/angular-accessibility/scripts/a11y-static-check.mjs .",
    "audit:a11y": "npm run audit:a11y:static && npm run test:ci",
    "test:e2e:a11y": "playwright test tests/a11y"
  }
}
```

### Linter de accesibilidad en plantillas Angular
Instala `angular-eslint` y activa el preset `angular.configs.templateAccessibility` en `eslint.config.js`:

```js
// eslint.config.js (flat config)
const angular = require('angular-eslint');

module.exports = [
  {
    files: ['**/*.html'],
    extends: [
      ...angular.configs.templateRecommended,
      ...angular.configs.templateAccessibility,
    ],
    rules: {
      '@angular-eslint/template/click-events-have-key-events': 'error',
      '@angular-eslint/template/interactive-supports-focus': 'error',
      '@angular-eslint/template/label-has-associated-control': 'error',
      '@angular-eslint/template/alt-text': 'error',
      '@angular-eslint/template/no-positive-tabindex': 'error',
    },
  },
];
```

---

## 2. Optimización del bundle si usas `axe-core` en la app

Si incluyes una vista o herramienta in-app que llama a `axe-core` en el navegador:
1. **Nunca** hagas `import axe from 'axe-core'` de forma estática en un servicio del bundle inicial (incrementa ~650+ kB el initial chunk).
2. Usa importación dinámica bajo demanda:
   ```ts
   const axeModule = await import('axe-core');
   const axe = axeModule.default ?? axeModule;
   ```
3. Si `ng build` advierte sobre módulo CommonJS, añade en `angular.json` bajo `architect.build.options`:
   ```json
   "allowedCommonJsDependencies": ["axe-core"]
   ```

---

## 3. Quality Gates recomendados en CI

| Etapa | Herramienta | Criterio de fallo (Gate) | Velocidad |
| --- | --- | --- | --- |
| 1. Lint + estático | `angular-eslint` + `a11y-static-check.mjs` | `> 0` errores de reglas a11y | ~5–15 s |
| 2. Unit / Component | Vitest/Jest + `axe-core` (`jsdom`) | `violations.length > 0` o falla en test de foco/teclado | ~10–30 s |
| 3. Build | `ng build` | Errores de compilación o exceso de budgets | ~20–40 s |
| 4. E2E real (opcional en PR / obligatorio en `main`) | Playwright + `@axe-core/playwright` | `violations.length > 0` incluyendo `color-contrast` | ~1–2 min |
| 5. Auditoría global (opcional) | Lighthouse CI (`lhci autorun`) | `categories:accessibility < 0.95` | ~1–2 min |

---

## 4. Plantilla de GitHub Actions y adaptación a otros CI

- Plantilla completa lista para usar: [github-actions-a11y.yml](../examples/github-actions-a11y.yml).
- **Adaptación rápida a GitLab CI / Azure DevOps / Bitbucket**: ejecuta exactamente los mismos 4 comandos en una imagen `node:22` (y `mcr.microsoft.com/playwright` para la etapa E2E):
  ```bash
  npm ci
  npm run lint --if-present
  npm run audit:a11y
  npm run build
  ```
