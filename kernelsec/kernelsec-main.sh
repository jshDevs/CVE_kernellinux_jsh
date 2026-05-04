#!/usr/bin/env bash
# =============================================================================
# kernelsec-main.sh — Orquestador principal
# kernelsec v0.1.0 | MIT License | Lote L6 (scaffold — pendiente generación completa)
# =============================================================================
# confidence_logic: 0.65 | side_effects: variable | idempotency: 0.85
# ⚠️ Estado: SCAFFOLD — ejecutar Lote L6 para versión completa
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=lib/00-globals.sh
source "${SCRIPT_DIR}/lib/00-globals.sh"
source "${SCRIPT_DIR}/lib/01-logger.sh"
source "${SCRIPT_DIR}/lib/02-detect.sh"
source "${SCRIPT_DIR}/lib/03-impact.sh"
source "${SCRIPT_DIR}/lib/04-remediate.sh"

usage() {
  cat <<EOF
Uso: $(basename "$0") [OPCIONES]

Opciones:
  --audit          Solo auditar (sin root requerido)
  --remediate      Auditar + remediar (requiere root)
  --cve CVE_ID     Limitar a un CVE específico
  --dry-run        No ejecutar cambios reales
  --verbose        Output detallado
  --force          Omitir confirmaciones interactivas
  --no-color       Sin colores ANSI
  --json-only      Output solo JSONL
  -h, --help       Mostrar esta ayuda
EOF
}

main() {
  # TODO (Lote L6): Implementar parsing de args y flujo completo
  log_msg "WARN" "kernelsec-main.sh: scaffold — implementación pendiente (Lote L6)"
  usage
}

main "$@"
