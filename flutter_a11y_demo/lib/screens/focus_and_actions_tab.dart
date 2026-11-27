import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';

/// Pestaña 3: Orden de foco (FocusTraversalGroup), acciones semánticas personalizadas y diálogos.
class FocusAndActionsTab extends StatefulWidget {
  const FocusAndActionsTab({super.key, required this.accessibleMode});

  final bool accessibleMode;

  @override
  State<FocusAndActionsTab> createState() => _FocusAndActionsTabState();
}

class _FocusAndActionsTabState extends State<FocusAndActionsTab> {
  int _tickets = 1;
  String _lastOrderClick = 'Pulsa los botones con Tab o clic para probar el orden de foco.';

  void _increment() {
    if (_tickets < 5) {
      setState(() => _tickets++);
    }
  }

  void _decrement() {
    if (_tickets > 1) {
      setState(() => _tickets--);
    }
  }

  void _reset() {
    setState(() => _tickets = 1);
  }

  Future<void> _openAccessibleDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          title: Semantics(
            header: true,
            child: const Text('Resumen de tu reserva'),
          ),
          content: Text(
            'Has seleccionado $_tickets ${_tickets == 1 ? 'entrada' : 'entradas'} para el taller de accesibilidad. '
            'Flutter gestiona automáticamente la barrera semántica y restaura el foco al cerrar este diálogo.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cerrar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF155E75),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Entendido'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAccessible = widget.accessibleMode;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Semantics(
          header: isAccessible,
          child: Text(
            'Foco, Teclado y Acciones Semánticas',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F2942),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Controla el orden lógico con FocusTraversalGroup y expón gestos ajustables para TalkBack/VoiceOver con onIncrease, onDecrease y CustomSemanticsAction.',
          style: TextStyle(fontSize: 14, color: Color(0xFF1F2937)),
        ),
        const SizedBox(height: 16),

        // 1. Selector de entradas con acciones semánticas personalizadas
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: isAccessible,
                  child: Text(
                    'Control ajustable con gestos de lector de pantalla',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F2942),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Semantics(
                  key: const Key('accessible_ticket_stepper'),
                  label: 'Cantidad de entradas',
                  value: '$_tickets ${_tickets == 1 ? 'entrada' : 'entradas'}',
                  increasedValue: _tickets < 5 ? '${_tickets + 1} entradas' : null,
                  decreasedValue: _tickets > 1 ? '${_tickets - 1} entradas' : null,
                  onIncrease: isAccessible && _tickets < 5 ? _increment : null,
                  onDecrease: isAccessible && _tickets > 1 ? _decrement : null,
                  customSemanticsActions: isAccessible
                      ? {
                          const CustomSemanticsAction(
                            label: 'Restablecer a 1 entrada',
                          ): _reset,
                        }
                      : null,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Entradas (1 a 5):',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F2942),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton.outlined(
                            key: const Key('decrease_tickets_button'),
                            tooltip: 'Reducir cantidad de entradas',
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            onPressed: _tickets > 1 ? _decrement : null,
                            icon: const Icon(Icons.remove),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              '$_tickets',
                              key: const Key('ticket_count_text'),
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF0F2942),
                              ),
                            ),
                          ),
                          IconButton.outlined(
                            key: const Key('increase_tickets_button'),
                            tooltip: 'Aumentar cantidad de entradas',
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            onPressed: _tickets < 5 ? _increment : null,
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const Key('open_dialog_button'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: const Color(0xFF155E75),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _openAccessibleDialog,
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Abrir diálogo accesible'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 2. Orden de foco explícito con OrderedTraversalPolicy
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: isAccessible,
                  child: Text(
                    'Orden de foco explícito (OrderedTraversalPolicy)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F2942),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Aunque los botones se presenten en una cuadrícula, NumericFocusOrder garantiza el recorrido 1 -> 2 -> 3 al navegar con Tab.',
                  style: TextStyle(fontSize: 14, color: Color(0xFF334155)),
                ),
                const SizedBox(height: 12),
                FocusTraversalGroup(
                  policy: OrderedTraversalPolicy(),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FocusTraversalOrder(
                        order: const NumericFocusOrder(3),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(120, 48),
                            foregroundColor: const Color(0xFF0F2942),
                          ),
                          onPressed: () => setState(
                            () => _lastOrderClick = 'Activaste: Paso 3 (orden de foco 3)',
                          ),
                          child: const Text('Paso 3 (Tab #3)'),
                        ),
                      ),
                      FocusTraversalOrder(
                        order: const NumericFocusOrder(1),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(120, 48),
                            foregroundColor: const Color(0xFF0F2942),
                          ),
                          onPressed: () => setState(
                            () => _lastOrderClick = 'Activaste: Paso 1 (orden de foco 1)',
                          ),
                          child: const Text('Paso 1 (Tab #1)'),
                        ),
                      ),
                      FocusTraversalOrder(
                        order: const NumericFocusOrder(2),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(120, 48),
                            foregroundColor: const Color(0xFF0F2942),
                          ),
                          onPressed: () => setState(
                            () => _lastOrderClick = 'Activaste: Paso 2 (orden de foco 2)',
                          ),
                          child: const Text('Paso 2 (Tab #2)'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Semantics(
                  liveRegion: isAccessible,
                  child: Text(
                    _lastOrderClick,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F2942),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
