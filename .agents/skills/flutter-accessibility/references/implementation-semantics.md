# Implementación de Accesibilidad en Flutter (Semantics Tree y WCAG 2.2 AA)

En Flutter, la interfaz se renderiza en un lienzo (Impeller/Skia). TalkBack (Android), VoiceOver (iOS/macOS) y los lectores web leen el **Semantics Tree** paralelo al árbol de widgets.

---

## 1. Patrones clave del Semantics Tree

### Encabezados (`header: true`)
Marca títulos de sección para permitir navegación rápida por encabezados en lectores de pantalla:
```dart
Semantics(
  header: true,
  child: Text('Resumen de reserva', style: Theme.of(context).textTheme.titleLarge),
)
```

### Agrupación coherente (`MergeSemantics`)
Agrupa múltiples textos de una tarjeta en una sola parada del lector de pantalla:
```dart
MergeSemantics(
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Taller: Diseño Inclusivo en Móvil'),
      Text('Jueves 10:00 AM • Sala 2'),
    ],
  ),
)
```
> **Trampa común:** los `Chip` de Material definen su propio `Semantics(container: true)`, por lo que `MergeSemantics` **no** fusiona su texto en el nodo padre. Si una insignia es puramente informativa (no clicable), usa un `Container` decorado para lograr una sola lectura fluida.

### Exclusión de elementos decorativos (`ExcludeSemantics`)
```dart
const ExcludeSemantics(
  child: Icon(Icons.verified_outlined, size: 20),
)
```

### Botones de ícono y estados binarios (sin lectura duplicada)
- `IconButton(tooltip: 'Guardar en favoritos')` ya expone su `tooltip` como nombre accesible y cumple `labeledTapTargetGuideline`.
- **No** lo envuelvas con `Semantics(label: 'Guardar en favoritos')` o el lector anunciará el texto **dos veces**.
- Si tiene estado binario, complementa solo con `toggled`:
```dart
Semantics(
  toggled: isFavorite,
  child: IconButton(
    tooltip: isFavorite ? 'Quitar taller de favoritos' : 'Guardar taller en favoritos',
    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    onPressed: onToggleFavorite,
    icon: Icon(isFavorite ? Icons.star : Icons.star_border),
  ),
)
```

### `Switch` accesible
Un `Switch` envuelto en `Semantics(label: ...)` sin fusionar deja el nodo táctil interno sin etiqueta y falla `labeledTapTargetGuideline`. Usa siempre:
- **`SwitchListTile`** (opción recomendada), o
- **`MergeSemantics`** envolviendo el `Text` descriptivo y el `Switch` juntos.

---

## 2. Anuncios dinámicos y APIs de Flutter moderno

- **Preferido (`liveRegion: true`)**: para banners de estado o mensajes de validación visibles en pantalla:
  ```dart
  Semantics(
    liveRegion: true,
    child: Text(statusMessage),
  )
  ```
- **Anuncio explícito imperativo**:
  - `SemanticsService.announce(...)` está **deprecado** en versiones recientes de Flutter (incompatible con multi-ventana).
  - Usa en su lugar:
    ```dart
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      TextDirection.ltr,
    );
    ```
- **Import de Material (Flutter 3.47+ / 3.50)**: si el proyecto usa `material_ui`, preferir `package:material_ui/material_ui.dart` cuando `package:flutter/material.dart` emita advertencias `deprecated_member_use` en `flutter analyze`.

---

## 3. Foco, teclado, controles ajustables y formularios

### Orden lógico de teclado (`FocusTraversalGroup`)
```dart
FocusTraversalGroup(
  policy: OrderedTraversalPolicy(),
  child: Wrap(
    spacing: 8,
    children: [
      FocusTraversalOrder(order: const NumericFocusOrder(1), child: firstButton),
      FocusTraversalOrder(order: const NumericFocusOrder(2), child: secondButton),
    ],
  ),
)
```

### Controles ajustables y acciones personalizadas
Permite ajustar valores con gestos nativos (deslizar arriba/abajo en TalkBack/VoiceOver) y exponer acciones en el menú contextual:
```dart
Semantics(
  label: 'Cantidad de entradas',
  value: '$tickets ${tickets == 1 ? 'entrada' : 'entradas'}',
  increasedValue: '${tickets + 1} entradas',
  decreasedValue: '${tickets - 1} entradas',
  onIncrease: tickets < 5 ? onIncrement : null,
  onDecrease: tickets > 1 ? onDecrement : null,
  customSemanticsActions: {
    const CustomSemanticsAction(label: 'Restablecer a 1 entrada'): onReset,
  },
  child: stepperRow,
)
```

### Formularios y diálogos
- Usar `TextFormField` con `labelText` siempre visible (nunca depender solo de `hintText`), `helperText`, `errorText` y `autofillHints`.
- Al fallar validación: mover el foco al primer campo inválido con `FocusNode.requestFocus()` y mostrar feedback dentro de `Semantics(liveRegion: true)`.
- En `showDialog` / `AlertDialog`: Flutter gestiona automáticamente la barrera modal y el retorno de foco; añadir `Semantics(header: true)` al título mejora la orientación inicial.

---

## 4. Contraste, áreas táctiles y escalado 200%

- **Áreas táctiles**: garantizar al menos `48 × 48 dp` (`BoxConstraints(minWidth: 48, minHeight: 48)` o `minimumSize: Size(48, 48)`), cumpliendo simultáneamente Android (`48 dp`) e iOS (`44 pt`).
- **Contraste WCAG 2.2**: `>= 4.5:1` texto normal (AA), `>= 3.0:1` texto grande/UI, `>= 7.0:1` AAA. En Dart moderno `color.r`, `color.g` y `color.b` vienen normalizados en `[0.0, 1.0]`.
- **Escalado de texto 200% (WCAG 1.4.4)**:
  - No bloquear `MediaQuery.textScaler` a `1.0`.
  - No encerrar texto en contenedores de `height` fija; usar `Wrap`, `Flexible`, `Expanded` y `ListView` / `SingleChildScrollView`.
