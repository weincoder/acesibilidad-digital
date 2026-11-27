import 'package:material_ui/material_ui.dart';

/// Banner persistente que permite alternar entre Modo Accesible y Modo Inaccesible
/// para comparar implementación y resultados de auditoría en vivo.
class ModeBanner extends StatelessWidget {
  const ModeBanner({
    super.key,
    required this.accessibleMode,
    required this.onModeChanged,
  });

  final bool accessibleMode;
  final ValueChanged<bool> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final background = accessibleMode
        ? const Color(0xFFECFDF5)
        : const Color(0xFFFEF2F2);
    final border = accessibleMode
        ? const Color(0xFF047857)
        : const Color(0xFFB91C1C);
    final textColor = accessibleMode
        ? const Color(0xFF064E3B)
        : const Color(0xFF7F1D1D);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        border: Border(bottom: BorderSide(color: border, width: 1.5)),
      ),
      child: MergeSemantics(
        child: Row(
          children: [
            ExcludeSemantics(
              child: Icon(
                accessibleMode
                    ? Icons.verified_user_outlined
                    : Icons.warning_amber_rounded,
                color: border,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                accessibleMode
                    ? 'Modo Accesible (WCAG 2.2 AA)'
                    : 'Modo Inaccesible (Anti-patrones activos)',
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
            Switch(
              key: const Key('mode_toggle_switch'),
              value: accessibleMode,
              onChanged: onModeChanged,
            ),
          ],
        ),
      ),
    );
  }
}
