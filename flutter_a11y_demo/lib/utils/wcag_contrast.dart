import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Utilidades oficiales para calcular contraste según WCAG 2.1 / 2.2 (SC 1.4.3 y 1.4.6).
class WcagContrast {
  const WcagContrast._();

  /// Calcula la luminancia relativa de un [Color] en el rango [0.0, 1.0].
  static double relativeLuminance(Color color) {
    final r = _linearize(color.r);
    final g = _linearize(color.g);
    final b = _linearize(color.b);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }

  static double _linearize(double channel) {
    if (channel <= 0.04045) {
      return channel / 12.92;
    }
    return math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  }

  /// Ratio de contraste WCAG entre [foreground] y [background] (1.0 a 21.0).
  static double contrastRatio(Color foreground, Color background) {
    final l1 = relativeLuminance(foreground);
    final l2 = relativeLuminance(background);
    final lighter = math.max(l1, l2);
    final darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// WCAG AA para texto normal (< 18pt / < 14pt bold): >= 4.5:1.
  static bool passesAA(Color foreground, Color background) =>
      contrastRatio(foreground, background) >= 4.5;

  /// WCAG AA para texto grande (>= 18pt o >= 14pt bold) y UI: >= 3.0:1.
  static bool passesAALarge(Color foreground, Color background) =>
      contrastRatio(foreground, background) >= 3.0;

  /// WCAG AAA para texto normal: >= 7.0:1.
  static bool passesAAA(Color foreground, Color background) =>
      contrastRatio(foreground, background) >= 7.0;

  /// Etiqueta legible del nivel WCAG alcanzado.
  static String ratingLabel(double ratio) {
    if (ratio >= 7.0) return 'AAA (Excelente)';
    if (ratio >= 4.5) return 'AA (Cumple texto normal)';
    if (ratio >= 3.0) return 'AA Solo texto grande';
    return 'Falla WCAG AA';
  }
}

class ContrastPreset {
  const ContrastPreset({
    required this.name,
    required this.foreground,
    required this.background,
    required this.description,
  });

  final String name;
  final Color foreground;
  final Color background;
  final String description;
}

const List<ContrastPreset> kContrastPresets = [
  ContrastPreset(
    name: 'Primario Accesible (AAA)',
    foreground: Color(0xFF0F2942),
    background: Color(0xFFFFFFFF),
    description: 'Azul marino profundo sobre blanco puro',
  ),
  ContrastPreset(
    name: 'Botón Acción (AA+)',
    foreground: Color(0xFFFFFFFF),
    background: Color(0xFF155E75),
    description: 'Texto blanco sobre cian oscuro',
  ),
  ContrastPreset(
    name: 'Error Accesible (AA)',
    foreground: Color(0xFF991B1B),
    background: Color(0xFFFEF2F2),
    description: 'Rojo oscuro sobre fondo rosado claro',
  ),
  ContrastPreset(
    name: 'Anti-patrón: Gris suave (Falla)',
    foreground: Color(0xFF9CA3AF),
    background: Color(0xFFF3F4F6),
    description: 'Texto gris pálido sobre gris claro (< 3:1)',
  ),
];
