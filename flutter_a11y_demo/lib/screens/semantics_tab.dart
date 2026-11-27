import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';

/// Pestaña 1: Semántica, lectores de pantalla, contraste y áreas táctiles.
class SemanticsTab extends StatefulWidget {
  const SemanticsTab({super.key, required this.accessibleMode});

  final bool accessibleMode;

  @override
  State<SemanticsTab> createState() => _SemanticsTabState();
}

class _SemanticsTabState extends State<SemanticsTab> {
  bool _isFavorite = false;
  String _statusMessage = 'Aún no has guardado ningún taller.';

  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
      _statusMessage = _isFavorite
          ? 'Taller "Diseño Inclusivo en Móvil" guardado en favoritos.'
          : 'Taller eliminado de favoritos.';
    });

    if (widget.accessibleMode) {
      SemanticsService.sendAnnouncement(
        View.of(context),
        _statusMessage,
        TextDirection.ltr,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAccessible = widget.accessibleMode;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Semantics(
          header: isAccessible,
          child: Text(
            'Semántica y Lectores de Pantalla',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F2942),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isAccessible
              ? 'Cada tarjeta agrupa su contenido con MergeSemantics, excluye íconos decorativos y garantiza targets >= 48x48dp y contraste >= 4.5:1.'
              : 'Este modo activa anti-patrones deliberados: contraste insuficiente, botones táctiles pequeños sin etiqueta semántica y nodos fragmentados.',
          style: TextStyle(
            fontSize: 15,
            // En modo inaccesible se fuerza contraste insuficiente (~2.1:1)
            // para que textContrastGuideline lo detecte en pruebas.
            color: isAccessible
                ? const Color(0xFF1F2937)
                : const Color(0xFFB0B7C3),
          ),
        ),
        const SizedBox(height: 16),

        // Tarjeta de ejemplo: MergeSemantics + ExcludeSemantics
        _WorkshopCard(
          accessibleMode: isAccessible,
          isFavorite: _isFavorite,
          onToggleFavorite: _toggleFavorite,
        ),

        const SizedBox(height: 16),

        // Región en vivo (liveRegion) para anuncios dinámicos
        Semantics(
          liveRegion: isAccessible,
          container: true,
          child: Card(
            color: const Color(0xFFF0F9FF),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFF0369A1)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    excluding: isAccessible,
                    child: const Icon(
                      Icons.campaign_outlined,
                      color: Color(0xFF0369A1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Anuncio en vivo (liveRegion)',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0C4A6E),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _statusMessage,
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Comparativa didáctica
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: isAccessible,
                  child: Text(
                    'Qué evalúa Flutter aquí',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F2942),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const _ChecklistItem(
                  text:
                      'MergeSemantics: lee título, horario y ponente como una sola tarjeta coherente.',
                ),
                const _ChecklistItem(
                  text:
                      'ExcludeSemantics: evita que TalkBack/VoiceOver anuncie íconos meramente decorativos.',
                ),
                const _ChecklistItem(
                  text:
                      'IconButton con tooltip + 48x48dp: cumple androidTapTargetGuideline, iOSTapTargetGuideline y labeledTapTargetGuideline.',
                ),
                const _ChecklistItem(
                  text:
                      'Contraste AA (>= 4.5:1): verificado por textContrastGuideline en flutter_test.',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WorkshopCard extends StatelessWidget {
  const _WorkshopCard({
    required this.accessibleMode,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  final bool accessibleMode;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final infoColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Taller: Diseño Inclusivo en Móvil',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF0F2942),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Jueves 10:00 AM • Sala 2 • Ponente: Dra. Elena Ruiz',
          style: TextStyle(
            fontSize: 14,
            color: accessibleMode
                ? const Color(0xFF334155)
                : const Color(0xFFB8C0CC),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE0F2FE),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF0284C7)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    excluding: accessibleMode,
                    child: const Icon(
                      Icons.accessible_forward,
                      size: 16,
                      color: Color(0xFF0F2942),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'WCAG 2.2 AA',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F2942),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF059669)),
              ),
              child: const Text(
                'Cupos disponibles: 12',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF064E3B),
                ),
              ),
            ),
          ],
        ),
      ],
    );

    final actionButton = accessibleMode
        ? Semantics(
            toggled: isFavorite,
            child: IconButton(
              key: const Key('favorite_action_button'),
              iconSize: 28,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              tooltip: isFavorite
                  ? 'Quitar taller de favoritos'
                  : 'Guardar taller en favoritos',
              onPressed: onToggleFavorite,
              icon: Icon(
                isFavorite ? Icons.bookmark : Icons.bookmark_border,
                color: const Color(0xFF155E75),
              ),
            ),
          )
        // Anti-patrón deliberado: botón táctil de 20x20 sin etiqueta semántica
        : Semantics(
            container: true,
            button: true,
            onTap: onToggleFavorite,
            child: GestureDetector(
              key: const Key('inaccessible_favorite_button'),
              onTap: onToggleFavorite,
              child: SizedBox(
                width: 20,
                height: 20,
                child: Icon(
                  isFavorite ? Icons.bookmark : Icons.bookmark_border,
                  size: 18,
                  color: const Color(0xFF94A3B8),
                ),
              ),
            ),
          );

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: accessibleMode
                  ? MergeSemantics(
                      key: const Key('merged_workshop_info'),
                      child: infoColumn,
                    )
                  : infoColumn,
            ),
            const SizedBox(width: 8),
            actionButton,
          ],
        ),
      ),
    );
  }
}

class _ChecklistItem extends StatelessWidget {
  const _ChecklistItem({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ExcludeSemantics(
            child: Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(
                Icons.check_circle_outline,
                size: 18,
                color: Color(0xFF047857),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
            ),
          ),
        ],
      ),
    );
  }
}
