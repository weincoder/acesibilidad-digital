#!/usr/bin/env bash
# Verificación de accesibilidad para proyectos Flutter (estático + flutter analyze + flutter test).
# Uso: bash flutter-a11y-check.sh [ruta-del-proyecto-flutter]

set -euo pipefail

TARGET_DIR="${1:-.}"

if [[ ! -f "${TARGET_DIR}/pubspec.yaml" ]]; then
  echo "[ERROR] No se encontró pubspec.yaml en: ${TARGET_DIR}" >&2
  exit 2
fi

cd "${TARGET_DIR}"

echo ""
echo "=== 1. Chequeos estáticos de accesibilidad en Dart/Flutter ($(pwd)) ==="

ERRORS=0
WARNINGS=0

# 1. Evitar API deprecada SemanticsService.announce (usar liveRegion o sendAnnouncement)
if grep -rn "SemanticsService\.announce(" lib/ 2>/dev/null; then
  echo "[WARN] Se encontró SemanticsService.announce() (deprecado). Prefiere Semantics(liveRegion: true) o SemanticsService.sendAnnouncement()."
  WARNINGS=$((WARNINGS + 1))
else
  echo "[PASS] Sin uso de SemanticsService.announce() deprecado en lib/."
fi

# 2. Verificar que no se bloquee el escalado global con TextScaler.noScaling en lib/
if grep -rn "TextScaler\.noScaling" lib/ 2>/dev/null; then
  echo "[WARN] Se detectó TextScaler.noScaling en lib/ (puede violar WCAG 1.4.4 Resize Text)."
  WARNINGS=$((WARNINGS + 1))
else
  echo "[PASS] Sin bloqueo global de escalado (TextScaler.noScaling) en lib/."
fi

# 3. Verificar que los archivos de test que usan meetsGuideline llamen ensureSemantics()
A11Y_TEST_FILES=$(grep -rl "meetsGuideline" test/ 2>/dev/null || true)
if [[ -z "${A11Y_TEST_FILES}" ]]; then
  echo "[WARN] No se encontraron tests usando meetsGuideline(...) en test/."
  WARNINGS=$((WARNINGS + 1))
else
  MISSING_ENSURE=0
  for file in ${A11Y_TEST_FILES}; do
    if ! grep -q "ensureSemantics" "${file}"; then
      echo "[ERROR] ${file} usa meetsGuideline pero no llama tester.ensureSemantics()."
      MISSING_ENSURE=1
      ERRORS=$((ERRORS + 1))
    fi
  done
  if [[ "${MISSING_ENSURE}" -eq 0 ]]; then
    echo "[PASS] Todos los tests con meetsGuideline activan tester.ensureSemantics()."
  fi
fi

if [[ "${ERRORS}" -gt 0 ]]; then
  echo ""
  echo "[FAIL] Se encontraron ${ERRORS} errores estáticos de accesibilidad."
  exit 1
fi

echo ""
echo "=== 2. Ejecutando flutter analyze ==="
flutter analyze

echo ""
echo "=== 3. Ejecutando flutter test ==="
flutter test --reporter expanded

echo ""
echo "=== OK: Verificación Flutter Accessibility completada (${WARNINGS} advertencias) ==="
