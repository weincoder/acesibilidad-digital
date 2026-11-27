export interface RgbColor {
  r: number;
  g: number;
  b: number;
}

export interface ContrastPreset {
  name: string;
  foreground: string;
  background: string;
  description: string;
}

export const CONTRAST_PRESETS: ContrastPreset[] = [
  {
    name: 'Primario Accesible (AAA)',
    foreground: '#0f2942',
    background: '#ffffff',
    description: 'Azul marino profundo sobre blanco puro',
  },
  {
    name: 'Botón Acción (AA+)',
    foreground: '#ffffff',
    background: '#155e75',
    description: 'Texto blanco sobre cian oscuro',
  },
  {
    name: 'Error Accesible (AA)',
    foreground: '#991b1b',
    background: '#fef2f2',
    description: 'Rojo oscuro sobre fondo rosado claro',
  },
  {
    name: 'Anti-patrón: Gris suave (Falla)',
    foreground: '#9ca3af',
    background: '#f3f4f6',
    description: 'Texto gris pálido sobre gris claro (< 3:1)',
  },
];

export function hexToRgb(hex: string): RgbColor {
  const normalized = hex.replace('#', '').trim();
  const full =
    normalized.length === 3
      ? normalized
          .split('')
          .map((c) => c + c)
          .join('')
      : normalized;

  const num = Number.parseInt(full, 16);
  return {
    r: (num >> 16) & 255,
    g: (num >> 8) & 255,
    b: num & 255,
  };
}

function linearize(channel255: number): number {
  const srgb = channel255 / 255;
  return srgb <= 0.04045
    ? srgb / 12.92
    : Math.pow((srgb + 0.055) / 1.055, 2.4);
}

export function relativeLuminance(hex: string): number {
  const { r, g, b } = hexToRgb(hex);
  return 0.2126 * linearize(r) + 0.7152 * linearize(g) + 0.0722 * linearize(b);
}

export function contrastRatio(foregroundHex: string, backgroundHex: string): number {
  const l1 = relativeLuminance(foregroundHex);
  const l2 = relativeLuminance(backgroundHex);
  const lighter = Math.max(l1, l2);
  const darker = Math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

export function passesAA(foregroundHex: string, backgroundHex: string): boolean {
  return contrastRatio(foregroundHex, backgroundHex) >= 4.5;
}

export function passesAALarge(foregroundHex: string, backgroundHex: string): boolean {
  return contrastRatio(foregroundHex, backgroundHex) >= 3.0;
}

export function passesAAA(foregroundHex: string, backgroundHex: string): boolean {
  return contrastRatio(foregroundHex, backgroundHex) >= 7.0;
}

export function ratingLabel(ratio: number): string {
  if (ratio >= 7.0) return 'AAA (Excelente)';
  if (ratio >= 4.5) return 'AA (Cumple texto normal)';
  if (ratio >= 3.0) return 'AA Solo texto grande';
  return 'Falla WCAG AA';
}
