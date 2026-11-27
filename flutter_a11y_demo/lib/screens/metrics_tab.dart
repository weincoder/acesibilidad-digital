import 'package:material_ui/material_ui.dart';
import '../utils/wcag_contrast.dart';

/// Pestaña 4: Herramientas de medición de accesibilidad en tiempo real para Flutter.
class MetricsTab extends StatefulWidget {
  const MetricsTab({
    super.key,
    required this.accessibleMode,
    required this.showSemanticsDebugger,
    required this.onToggleSemanticsDebugger,
    required this.simulatedTextScale,
    required this.onTextScaleChanged,
  });

  final bool accessibleMode;
  final bool showSemanticsDebugger;
  final ValueChanged<bool> onToggleSemanticsDebugger;
  final double simulatedTextScale;
  final ValueChanged<double> onTextScaleChanged;

  @override
  State<MetricsTab> createState() => _MetricsTabState();
}

class _MetricsTabState extends State<MetricsTab> {
  int _selectedPresetIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preset = kContrastPresets[_selectedPresetIndex];
    final ratio = WcagContrast.contrastRatio(
      preset.foreground,
      preset.background,
    );
    final passesAA = WcagContrast.passesAA(
      preset.foreground,
      preset.background,
    );
    final passesAAA = WcagContrast.passesAAA(
      preset.foreground,
      preset.background,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Semantics(
          header: true,
          child: Text(
            'Medición y Auditoría en Flutter',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F2942),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Inspecciona en vivo el árbol semántico, simula escalado de texto hasta 200% (WCAG 1.4.4) y verifica contraste WCAG 2.2.',
          style: TextStyle(fontSize: 14, color: Color(0xFF1F2937)),
        ),
        const SizedBox(height: 16),

        // 1. Inspector Visual de Semántica (showSemanticsDebugger)
        Card(
          child: SwitchListTile(
            key: const Key('semantics_debugger_switch'),
            title: const Text(
              'Activar Semantics Debugger',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F2942),
              ),
            ),
            subtitle: const Text(
              'Superpone los nodos, etiquetas y acciones exactas que leen TalkBack y VoiceOver.',
              style: TextStyle(color: Color(0xFF334155)),
            ),
            value: widget.showSemanticsDebugger,
            onChanged: widget.onToggleSemanticsDebugger,
          ),
        ),
        const SizedBox(height: 16),

        // 2. Simulador de TextScaler (1.0x a 2.0x)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Escalado dinámico de texto (${(widget.simulatedTextScale * 100).round()}%)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F2942),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'WCAG 1.4.4 exige que el texto escale hasta 200% sin pérdida de contenido ni overflow.',
                  style: TextStyle(fontSize: 14, color: Color(0xFF334155)),
                ),
                Slider(
                  key: const Key('text_scale_slider'),
                  value: widget.simulatedTextScale,
                  min: 1.0,
                  max: 2.0,
                  divisions: 4,
                  label: '${(widget.simulatedTextScale * 100).round()}%',
                  semanticFormatterCallback: (val) =>
                      'Escala de texto ${(val * 100).round()} por ciento',
                  onChanged: widget.onTextScaleChanged,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 3. Medidor de Contraste WCAG en vivo
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Medidor de Contraste WCAG 2.2',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F2942),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(kContrastPresets.length, (index) {
                    final item = kContrastPresets[index];
                    final selected = _selectedPresetIndex == index;
                    return ChoiceChip(
                      label: Text(
                        item.name,
                        style: TextStyle(
                          color: selected
                              ? Colors.white
                              : const Color(0xFF0F2942),
                        ),
                      ),
                      selected: selected,
                      selectedColor: const Color(0xFF155E75),
                      backgroundColor: const Color(0xFFF1F5F9),
                      onSelected: (_) =>
                          setState(() => _selectedPresetIndex = index),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: preset.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Muestra de texto legible (${ratio.toStringAsFixed(2)}:1)',
                        style: TextStyle(
                          color: preset.foreground,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        preset.description,
                        style: TextStyle(
                          color: preset.foreground,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _StatusBadge(
                      label: 'Ratio ${ratio.toStringAsFixed(2)}:1',
                      ok: passesAA,
                    ),
                    _StatusBadge(
                      label: passesAA ? 'WCAG AA: PASA' : 'WCAG AA: FALLA',
                      ok: passesAA,
                    ),
                    _StatusBadge(
                      label: passesAAA ? 'WCAG AAA: PASA' : 'WCAG AAA: NO',
                      ok: passesAAA,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 4. Resumen de métricas automatizadas en CI
        Card(
          color: const Color(0xFFF8FAFC),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Medición Automatizada en CI (flutter test)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F2942),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Ejecuta `flutter test` para validar automáticamente las 4 AccessibilityGuidelines oficiales:',
                  style: TextStyle(fontSize: 14, color: Color(0xFF1F2937)),
                ),
                const SizedBox(height: 8),
                const _MetricRow(
                  name: 'androidTapTargetGuideline',
                  threshold: '>= 48x48 dp',
                ),
                const _MetricRow(
                  name: 'iOSTapTargetGuideline',
                  threshold: '>= 44x44 pt',
                ),
                const _MetricRow(
                  name: 'labeledTapTargetGuideline',
                  threshold: '100% targets con etiqueta',
                ),
                const _MetricRow(
                  name: 'textContrastGuideline',
                  threshold: 'WCAG AA (>= 4.5:1 / 3:1)',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.ok});

  final String label;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ok ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ok ? const Color(0xFF047857) : const Color(0xFFB91C1C),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: ok ? const Color(0xFF064E3B) : const Color(0xFF7F1D1D),
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.name, required this.threshold});

  final String name;
  final String threshold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                color: Color(0xFF0F2942),
              ),
            ),
          ),
          Text(
            threshold,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF155E75),
            ),
          ),
        ],
      ),
    );
  }
}
