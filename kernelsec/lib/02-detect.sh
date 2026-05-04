#!/usr/bin/env bash
# =============================================================================
# 02-detect.sh — Detección solo-lectura de CVEs en kernel
# kernelsec v0.1.0 | MIT License | Lote L4 (scaffold — pendiente generación completa)
# =============================================================================
# confidence_logic: 0.65 | side_effects: 0.99 (read-only) | idempotency: 1.0
# security: 0.90 | tested:[] | untested:[version comparison logic, rpm queries]
# ⚠️ Estado: SCAFFOLD — ejecutar Lote L4 para versión completa
# =============================================================================

[[ -n "${_KERNELSEC_DETECT_LOADED:-}" ]] && return 0
readonly _KERNELSEC_DETECT_LOADED=1

# shellcheck source=lib/00-globals.sh
[[ -z "${_KERNELSEC_GLOBALS_LOADED:-}" ]] && \
  source "$(dirname "${BASH_SOURCE[0]}")/00-globals.sh"
[[ -z "${_KERNELSEC_LOGGER_LOADED:-}" ]] && \
  source "$(dirname "${BASH_SOURCE[0]}")/01-logger.sh"

# Resultado global de detección
declare -A VULN_STATUS  # [CVE_ID]="VULNERABLE|PATCHED|UNKNOWN"
export VULN_STATUS

# TODO (Lote L4): Implementar
# - get_current_kernel_nvr()
# - compare_nvr() usando rpm --eval o python3 rpm
# - run_detection() iterando CVE_DB
# - check_module_loaded() para subsistemas específicos
# - detect_all_cves() → llena VULN_STATUS

detect_all_cves() {
  log_msg "WARN" "02-detect.sh: scaffold — implementación pendiente (Lote L4)"
  return "${EXIT_DEPENDENCY_MISSING}"
}

export -f detect_all_cves
