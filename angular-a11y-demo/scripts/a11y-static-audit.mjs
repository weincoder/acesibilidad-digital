import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

const root = resolve(import.meta.dirname, '..');
const indexHtml = readFileSync(resolve(root, 'src/index.html'), 'utf8');
const stylesCss = readFileSync(resolve(root, 'src/styles.css'), 'utf8');
const appHtml = readFileSync(resolve(root, 'src/app/app.html'), 'utf8');

const checks = [
  {
    name: 'Documento HTML define atributo lang válido (WCAG 3.1.1)',
    pass: /<html[^>]+lang="[a-z]{2}(-[A-Z]{2})?"/i.test(indexHtml),
  },
  {
    name: 'Documento HTML incluye <title> descriptivo (WCAG 2.4.2)',
    pass: /<title>[^<]+<\/title>/i.test(indexHtml),
  },
  {
    name: 'Existe Skip Link para saltar al contenido principal (WCAG 2.4.1)',
    pass: appHtml.includes('class="skip-link"') && appHtml.includes('href="#main-content"'),
  },
  {
    name: 'Existen landmarks semánticos <header>, <nav>, <main>, <footer>',
    pass:
      appHtml.includes('<header') &&
      appHtml.includes('<nav') &&
      appHtml.includes('<main') &&
      appHtml.includes('<footer'),
  },
  {
    name: 'Estilos definen foco visible (:focus-visible) y prefers-reduced-motion',
    pass:
      stylesCss.includes(':focus-visible') &&
      stylesCss.includes('prefers-reduced-motion'),
  },
  {
    name: 'Modal utiliza cdkTrapFocus de @angular/cdk/a11y',
    pass: appHtml.includes('[cdkTrapFocus]'),
  },
];

let failed = 0;
console.log('\n=== Auditoría Estática de Accesibilidad (Angular) ===');
for (const check of checks) {
  const icon = check.pass ? 'PASS' : 'FAIL';
  console.log(`[${icon}] ${check.name}`);
  if (!check.pass) failed++;
}

console.log(`\nResultado estático: ${checks.length - failed}/${checks.length} controles aprobados.\n`);
if (failed > 0) {
  process.exit(1);
}
