import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';

/// Pestaña 2: Formulario accesible con etiquetas, validación semántica y foco en errores.
class FormTab extends StatefulWidget {
  const FormTab({super.key, required this.accessibleMode});

  final bool accessibleMode;

  @override
  State<FormTab> createState() => _FormTabState();
}

class _FormTabState extends State<FormTab> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();

  String _assistivePreference = 'Lector de pantalla';
  bool _captionsEnabled = true;
  String? _feedbackBanner;
  bool _hasErrors = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  void _submit() {
    final nameValid = _nameController.text.trim().length >= 2;
    final emailValid = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(_emailController.text.trim());

    _formKey.currentState?.validate();

    if (!nameValid || !emailValid) {
      setState(() {
        _hasErrors = true;
        _feedbackBanner = !nameValid
            ? 'Error: ingresa tu nombre completo (mínimo 2 caracteres).'
            : 'Error: ingresa un correo electrónico válido.';
      });

      if (widget.accessibleMode) {
        if (!nameValid) {
          _nameFocus.requestFocus();
        } else {
          _emailFocus.requestFocus();
        }
        SemanticsService.sendAnnouncement(
          View.of(context),
          _feedbackBanner!,
          TextDirection.ltr,
        );
      }
      return;
    }

    setState(() {
      _hasErrors = false;
      _feedbackBanner =
          'Reserva confirmada para ${_nameController.text.trim()} ($_assistivePreference).';
    });

    if (widget.accessibleMode) {
      SemanticsService.sendAnnouncement(
        View.of(context),
        _feedbackBanner!,
        TextDirection.ltr,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAccessible = widget.accessibleMode;
    final theme = Theme.of(context);

    return ListView(
      key: const Key('form_list_view'),
      padding: const EdgeInsets.all(16),
      children: [
        Semantics(
          header: isAccessible,
          child: Text(
            'Registro al Taller (Formulario)',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F2942),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isAccessible
              ? 'Usa labelText persistente, textos de ayuda, errores descriptivos, liveRegion y enfoque automático al primer campo inválido.'
              : 'Anti-patrón: solo placeholder (desaparece al escribir), sin gestión de foco en errores y botón sin etiqueta clara.',
          style: TextStyle(
            fontSize: 14,
            color: isAccessible
                ? const Color(0xFF1F2937)
                : const Color(0xFFB0B7C3),
          ),
        ),
        const SizedBox(height: 16),

        if (_feedbackBanner != null) ...[
          Semantics(
            liveRegion: isAccessible,
            container: true,
            child: Container(
              key: const Key('form_feedback_banner'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _hasErrors
                    ? const Color(0xFFFEF2F2)
                    : const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _hasErrors
                      ? const Color(0xFFB91C1C)
                      : const Color(0xFF047857),
                ),
              ),
              child: Text(
                _feedbackBanner!,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _hasErrors
                      ? (isAccessible
                            ? const Color(0xFF991B1B)
                            : const Color(0xFFFCA5A5))
                      : const Color(0xFF065F46),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('name_field'),
                controller: _nameController,
                focusNode: _nameFocus,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                decoration: InputDecoration(
                  labelText: isAccessible ? 'Nombre completo *' : null,
                  hintText: 'Ej. Sofía Martínez',
                  helperText: isAccessible
                      ? 'Requerido para emitir tu constancia de participación.'
                      : null,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 2) {
                    return 'Ingresa al menos 2 caracteres.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('email_field'),
                controller: _emailController,
                focusNode: _emailFocus,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(
                  labelText: isAccessible ? 'Correo electrónico *' : null,
                  hintText: 'sofia@ejemplo.com',
                  helperText: isAccessible
                      ? 'Enviaremos el enlace accesible a este correo.'
                      : null,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null ||
                      !RegExp(
                        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                      ).hasMatch(value.trim())) {
                    return 'Ingresa un correo electrónico válido.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              Semantics(
                header: isAccessible,
                child: Text(
                  'Tecnología de apoyo principal',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F2942),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    [
                          'Lector de pantalla',
                          'Navegación por teclado',
                          'Alto contraste / Zoom',
                        ]
                        .map(
                          (option) => ChoiceChip(
                            label: Text(
                              option,
                              style: TextStyle(
                                color: _assistivePreference == option
                                    ? const Color(0xFFFFFFFF)
                                    : const Color(0xFF0F2942),
                              ),
                            ),
                            selected: _assistivePreference == option,
                            selectedColor: const Color(0xFF155E75),
                            backgroundColor: const Color(0xFFF1F5F9),
                            onSelected: (_) {
                              setState(() => _assistivePreference = option);
                            },
                          ),
                        )
                        .toList(),
              ),
              const SizedBox(height: 12),

              // SwitchListTile fusiona etiqueta + interruptor en un solo objetivo táctil accesible
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Subtítulos en tiempo real',
                  style: TextStyle(color: Color(0xFF0F2942)),
                ),
                subtitle: const Text(
                  'Activa transcripción en vivo durante el taller.',
                  style: TextStyle(color: Color(0xFF334155)),
                ),
                value: _captionsEnabled,
                onChanged: (val) => setState(() => _captionsEnabled = val),
              ),
              const SizedBox(height: 16),

              if (isAccessible)
                FilledButton.icon(
                  key: const Key('submit_form_button'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: const Color(0xFF155E75),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _submit,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Confirmar reserva'),
                )
              else
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    key: const Key('inaccessible_submit_button'),
                    onTap: _submit,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(
                        Icons.send,
                        size: 16,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
