# Guía Paso a Paso para Ejecutar la Demo (Angular y Flutter)

Esta guía te permite levantar ambas aplicaciones demo (**A11y Lab — Angular** y **A11y Lab — Flutter**), ejecutar sus suites automatizadas de medición y recorrer el guion interactivo en vivo.

---

## 0. Prerrequisitos

Verifica desde la raíz del proyecto (`acesibilidad-digital/`) que tienes instaladas las herramientas necesarias:

```bash
node -v        # Node.js >= 22 (probado con v24)
npm -v         # npm >= 10
flutter --version  # Flutter >= 3.47 (probado con 3.50)
```

---

## 1. Ejecutar la Demo en Angular (`angular-a11y-demo`)

### Paso 1: Entrar al proyecto e instalar dependencias
```bash
cd angular-a11y-demo
npm install
```

### Paso 2: Ejecutar las mediciones automatizadas (CI)
```bash
npm run audit:a11y
```
Qué verás:
- **6/6** controles estáticos aprobados (`lang`, `<title>`, Skip Link, landmarks, `:focus-visible`, `prefers-reduced-motion`, `cdkTrapFocus`).
- **12/12** pruebas de Vitest + `axe-core` aprobadas:
  - `0` violaciones WCAG 2.2 AA en las 4 pestañas en **Modo Accesible**.
  - Detección real de `image-alt`, `button-name` y `label` al activar **Modo Inaccesible**.
  - Pruebas de navegación por teclado, validación accesible, `LiveAnnouncer`, modal con `Escape` y contraste.

*(Opcional)* Verificar compilación de producción:
```bash
npm run build
```

### Paso 3: Iniciar la aplicación en el navegador
```bash
npm start
```
Abre **http://localhost:4200** en tu navegador (recomendado: Chrome o Safari).

### Paso 4: Recorrido interactivo sugerido en Angular
1. **Skip Link y Teclado**: pulsa `Tab` apenas cargue la página para ver aparecer *"Saltar al contenido principal"*.
2. **Tabs con teclado**: enfoca una pestaña y navega con `→`, `←`, `Home` y `End`.
3. **Semántica y ARIA**: pulsa el botón de favoritos (`☆`) y observa el anuncio en la región `aria-live="polite"`.
4. **Formulario**: pulsa *"Confirmar reserva"* vacío para ver el resumen `role="alert"`, `aria-invalid="true"` y el foco moviéndose al campo *Nombre completo*.
5. **Teclado y Modal**: abre el diálogo modal, pulsa `Tab` varias veces para comprobar `cdkTrapFocus` (el foco no escapa al fondo) y pulsa `Esc` para cerrar y ver cómo el foco vuelve al botón disparador.
6. **Medición en vivo (`axe-core`)**:
   - En la pestaña **Medición (axe-core)**, pulsa **"Ejecutar auditoría axe-core ahora"** → verás **`0` violaciones WCAG**.
   - Pulsa **"Cambiar a Inaccesible"** en la esquina superior derecha y vuelve a ejecutar la auditoría → verás las violaciones detectadas en tiempo real (`image-alt`, `button-name`, `color-contrast`), junto con su nivel de impacto y etiquetas WCAG.
   - Prueba los presets y selectores de color en la **Calculadora de Contraste WCAG 2.2**.

---

## 2. Ejecutar la Demo en Flutter (`flutter_a11y_demo`)

Abre una nueva terminal en la raíz del repositorio (o regresa con `cd ..`).

### Paso 1: Entrar al proyecto y descargar dependencias
```bash
cd flutter_a11y_demo
flutter pub get
```

### Paso 2: Ejecutar análisis estático y pruebas automatizadas de accesibilidad
```bash
flutter analyze
flutter test
```
Qué verás:
- `flutter analyze`: **`No issues found!`**
- `flutter test`: **`13/13` pruebas aprobadas**:
  - Las 4 pestañas en **Modo Accesible** pasan las 4 `AccessibilityGuideline` oficiales (`androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline`).
  - El **Modo Inaccesible** falla intencionalmente las 4 guías (`doesNotMeetGuideline`), comprobando que la suite atrapa regresiones reales.
  - Verificación de `MergeSemantics`, acciones `onIncrease`/`onDecrease`, validación de formulario, escalado de texto `2.0x` sin overflow y contraste WCAG.

### Paso 3: Ejecutar la aplicación
Primero consulta los dispositivos disponibles:
```bash
flutter devices
```

Luego elige cómo lanzarla:
```bash
# Opción A: En navegador web (Chrome)
flutter run -d chrome

# Opción B: App nativa de escritorio en macOS
flutter run -d macos

# Opción C: En simulador iOS o emulador Android (si está abierto)
flutter run
```

### Paso 4: Recorrido interactivo sugerido en Flutter
1. **Inspector visual del árbol semántico**: pulsa el ícono de accesibilidad en la barra superior (`AppBar`) o activa **"Activar Semantics Debugger"** en la pestaña **Medición** para ver sobre la UI los bloques, etiquetas y acciones exactas que leen TalkBack y VoiceOver.
2. **Semántica (Antes / Después)**: alterna el interruptor superior (**Modo Accesible** ↔ **Modo Inaccesible**) con el Semantics Debugger encendido para ver cómo:
   - La tarjeta pasa de estar agrupada (`MergeSemantics`) a fragmentarse.
   - El botón de favoritos pasa de un objetivo `48×48dp` con etiqueta a un botón diminuto `20×20` sin etiqueta y texto de bajo contraste.
3. **Formulario**: pulsa *"Confirmar reserva"* vacío para comprobar `errorText`, el banner `liveRegion` y el foco automático al primer campo inválido.
4. **Foco**: recorre los botones *"Paso 1 / Paso 2 / Paso 3"* con `Tab` para ver el orden impuesto por `OrderedTraversalPolicy` y prueba el diálogo accesible.
5. **Medición (Escalado 200% y Contraste)**: mueve el deslizador de **Escalado dinámico de texto** hasta **200%** (`TextScaler`) y comprueba en todas las pestañas que la interfaz responde sin desbordamientos (`overflow`).

---

## 3. Verificación rápida de ambos proyectos en un solo comando

Desde la raíz `acesibilidad-digital/`:

```bash
(cd angular-a11y-demo && npm run audit:a11y && npm run build) && (cd flutter_a11y_demo && flutter analyze && flutter test)
```

---

## Documentación complementaria

- Comparativa general: [README.md](README.md)
- Aprendizajes técnicos de Angular: [APRENDIZAJES_ANGULAR.md](APRENDIZAJES_ANGULAR.md)
- Aprendizajes técnicos de Flutter: [APRENDIZAJES_FLUTTER.md](APRENDIZAJES_FLUTTER.md)
