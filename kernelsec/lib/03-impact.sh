#!/usr/bin/env bash
# =============================================================================
# 03-impact.sh — Análisis de impacto en aplicaciones (requiere root para lsof)
# kernelsec v0.1.0 | MIT License | Lote L4 (scaffold — pendiente generación completa)
# =============================================================================
# confidence_logic: 0.65 | side_effects: 0.95 (lsof read-only) | idempotency: 1.0
# security: 0.85 | tested:[] | untested:[lsof parsing, RISK_SCORE calculation]
# ⚠️ Estado: SCAFFOLD — ejecutar Lote L4 para versión completa
# =============================================================================

[[ -n "${_KERNELSEC_IMPACT_LOADED:-}" ]] && return 0
readonly _KERNELSEC_IMPACT_LOADED=1

# shellcheck source=lib/00-globals.sh
[[ -z "${_KERNELSEC_GLOBALS_LOADED:-}" ]] && \
  source "$(dirname "${BASH_SOURCE[0]}")/00-globals.sh"
[[ -z "${_KERNELSEC_LOGGER_LOADED:-}" ]] && \
  source "$(dirname "${BASH_SOURCE[0]}")/01-logger.sh"

# Score de riesgo global (0-100)
RISK_SCORE=0
export RISK_SCORE

# TODO (Lote L4): Implementar
# - check_lsof_available()
# - list_affected_processes() para cada CVE subsystem
# - calculate_risk_score() basado en CVSS + affected_procs count
# - analyze_impact() → llena RISK_SCORE y llama log_risk()

analyze_impact() {
  log_msg "WARN" "03-impact.sh: scaffold — implementación pendiente (Lote L4)"
  return "${EXIT_DEPENDENCY_MISSING}"
}

export -f analyze_impact
