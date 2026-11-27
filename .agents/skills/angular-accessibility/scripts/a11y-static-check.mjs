#!/usr/bin/env node
/**
 * Auditoría estática reutilizable de accesibilidad para proyectos Angular.
 * Uso: node a11y-static-check.mjs [ruta-del-proyecto-angular]
 */
import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { extname, join, relative, resolve } from 'node:path';

const targetRoot = resolve(process.argv[2] ?? process.cwd());
const srcDir = join(targetRoot, 'src');

if (!existsSync(srcDir)) {
  console.error(`[ERROR] No se encontró el directorio "src/" en: ${targetRoot}`);
  process.exit(2);
}

function collectFiles(dir, extensions, acc = []) {
  for (const entry of readdirSync(dir)) {
    if (entry === 'node_modules' || entry === 'dist' || entry === '.angular') continue;
    const fullPath = join(dir, entry);
    const st = statSync(fullPath);
    if (st.isDirectory()) {
      collectFiles(fullPath, extensions, acc);
    } else if (extensions.includes(extname(entry))) {
      acc.push(fullPath);
    }
  }
  return acc;
}

const indexHtmlPath = join(srcDir, 'index.html');
const indexHtml = existsSync(indexHtmlPath) ? readFileSync(indexHtmlPath, 'utf8') : '';

const htmlFiles = collectFiles(srcDir, ['.html']).filter((f) => f !== indexHtmlPath);
const styleFiles = collectFiles(srcDir, ['.css', '.scss', '.sass', '.less']);

const allHtml = htmlFiles.map((f) => ({ path: f, content: readFileSync(f, 'utf8') }));
const allStyles = styleFiles.map((f) => ({ path: f, content: readFileSync(f, 'utf8') }));

const combinedHtml = allHtml.map((f) => f.content).join('\n');
const combinedStyles = allStyles.map((f) => f.content).join('\n');

const positiveTabindexFiles = allHtml
  .filter((f) => /\btabindex\s*=\s*["']?[1-9]\d*["']?/i.test(f.content))
  .map((f) => relative(targetRoot, f.path));

const outlineNoneWithoutFocusVisible = allStyles
  .filter((f) => /outline\s*:\s*(none|0)\b/i.test(f.content) && !f.content.includes(':focus-visible'))
  .map((f) => relative(targetRoot, f.path));

const checks = [
  {
    level: 'ERROR',
    name: 'src/index.html define atributo lang válido en <html> (WCAG 3.1.1)',
    pass: /<html[^>]+lang=["'][a-z]{2}(-[A-Z]{2})?["']/i.test(indexHtml),
  },
  {
    level: 'ERROR',
    name: 'src/index.html incluye <title> descriptivo no vacío (WCAG 2.4.2)',
    pass: /<title>\s*[^<\s][^<]*<\/title>/i.test(indexHtml),
  },
  {
    level: 'ERROR',
    name: 'Existe landmark <main> en las plantillas Angular',
    pass: /<main\b/i.test(combinedHtml),
  },
  {
    level: 'ERROR',
    name: 'No se usa tabindex positivo (> 0) que rompe el orden natural de foco',
    pass: positiveTabindexFiles.length === 0,
    detail: positiveTabindexFiles.length ? `Archivos: ${positiveTabindexFiles.join(', ')}` : '',
  },
  {
    level: 'ERROR',
    name: 'No se elimina outline sin definir :focus-visible en el mismo archivo',
    pass: outlineNoneWithoutFocusVisible.length === 0,
    detail: outlineNoneWithoutFocusVisible.length
      ? `Revisar: ${outlineNoneWithoutFocusVisible.join(', ')}`
      : '',
  },
  {
    level: 'WARN',
    name: 'Existe Skip Link para saltar al contenido principal (WCAG 2.4.1)',
    pass: /href=["']#main(-content)?["']/i.test(combinedHtml),
  },
  {
    level: 'WARN',
    name: 'Estilos definen foco visible (:focus-visible) (WCAG 2.4.7)',
    pass: combinedStyles.includes(':focus-visible'),
  },
  {
    level: 'WARN',
    name: 'Estilos respetan @media (prefers-reduced-motion) (WCAG 2.3.3)',
    pass: combinedStyles.includes('prefers-reduced-motion'),
  },
];

let errors = 0;
let warnings = 0;

console.log(`\n=== Angular A11y Static Check (${targetRoot}) ===`);
for (const check of checks) {
  const status = check.pass ? 'PASS' : check.level;
  console.log(`[${status}] ${check.name}`);
  if (!check.pass) {
    if (check.detail) console.log(`       -> ${check.detail}`);
    if (check.level === 'ERROR') errors++;
    else warnings++;
  }
}

console.log(
  `\nResumen: ${checks.length - errors - warnings}/${checks.length} PASS, ${warnings} WARN, ${errors} ERROR.\n`,
);

if (errors > 0) {
  process.exit(1);
}
