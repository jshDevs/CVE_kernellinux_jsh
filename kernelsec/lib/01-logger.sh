#!/usr/bin/env bash
# =============================================================================
# 01-logger.sh — Logger JSONL estructurado con SHA256 y reporte JSON
# kernelsec v0.1.0 | MIT License | Lote L2 (scaffold — pendiente generación completa)
# =============================================================================
# confidence_logic: 0.70 | side_effects: 0.85 (escribe a disco) | idempotency: 0.90
# security: 0.88 | tested:[] | untested:[emit_json_report, finalize_logger SHA256]
# assumptions: [00-globals.sh ya sourced, sha256sum disponible en PATH]
# ⚠️ Estado: SCAFFOLD — ejecutar Lote L2 para versión completa
# =============================================================================

[[ -n "${_KERNELSEC_LOGGER_LOADED:-}" ]] && return 0
readonly _KERNELSEC_LOGGER_LOADED=1

# Requerir globals
# shellcheck source=lib/00-globals.sh
[[ -z "${_KERNELSEC_GLOBALS_LOADED:-}" ]] && \
  source "$(dirname "${BASH_SOURCE[0]}")/00-globals.sh"

# ---------------------------------------------------------------------------
# §1 INIT / FINALIZE
# ---------------------------------------------------------------------------
init_logger() {
  # Crea el archivo de log y escribe cabecera de sesión
  mkdir -p "$(dirname "${KERNELSEC_LOG_FILE}")"
  printf '{"event":"session_start","version":"%s","ts":"%s","pid":%d,"dry_run":%s}\n' \
    "${KERNELSEC_VERSION}" \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    "$$" \
    "$(( DRY_RUN ))" \
    >> "${KERNELSEC_LOG_FILE}"
}

finalize_logger() {
  # Escribe evento de cierre + SHA256 del log
  local sha256="N/A"
  if command -v sha256sum &>/dev/null; then
    sha256=$(sha256sum "${KERNELSEC_LOG_FILE}" | awk '{print $1}')
  fi
  printf '{"event":"session_end","ts":"%s","log_sha256":"%s"}\n' \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    "${sha256}" \
    >> "${KERNELSEC_LOG_FILE}"
}

# ---------------------------------------------------------------------------
# §2 FUNCIONES DE LOG
# ---------------------------------------------------------------------------

# log_msg LEVEL MESSAGE
log_msg() {
  local level="${1:-INFO}" msg="${2:-}"
  local ts; ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '{"event":"msg","level":"%s","ts":"%s","msg":%s}\n' \
    "${level}" "${ts}" "$(printf '%s' "${msg}" | python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))')" \
    >> "${KERNELSEC_LOG_FILE}"
  if [[ "${JSON_ONLY}" -eq 0 ]]; then
    printf '%b[%s]%b %s\n' "${C_CYAN}" "${level}" "${C_RESET}" "${msg}" >&2
  fi
}

# log_cve CVE_ID STATUS DISTRO CURRENT_NVR PATCHED_NVR
log_cve() {
  local cve="${1}" status="${2}" distro="${3}" current="${4}" patched="${5}"
  local ts; ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '{"event":"cve_check","ts":"%s","cve":"%s","status":"%s","distro":"%s","current_nvr":"%s","patched_nvr":"%s"}\n' \
    "${ts}" "${cve}" "${status}" "${distro}" "${current}" "${patched}" \
    >> "${KERNELSEC_LOG_FILE}"
}

# log_risk CVE_ID SCORE AFFECTED_PROCS
log_risk() {
  local cve="${1}" score="${2}" procs="${3}"
  local ts; ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '{"event":"risk","ts":"%s","cve":"%s","risk_score":%s,"affected_procs":"%s"}\n' \
    "${ts}" "${cve}" "${score}" "${procs}" \
    >> "${KERNELSEC_LOG_FILE}"
}

# log_action ACTION CVE_ID DRY_RUN_BOOL RESULT
log_action() {
  local action="${1}" cve="${2}" dry="${3}" result="${4}"
  local ts; ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '{"event":"action","ts":"%s","action":"%s","cve":"%s","dry_run":%s,"result":"%s"}\n' \
    "${ts}" "${action}" "${cve}" "${dry}" "${result}" \
    >> "${KERNELSEC_LOG_FILE}"
}

# ---------------------------------------------------------------------------
# §3 REPORTE JSON FINAL
# ---------------------------------------------------------------------------
emit_json_report() {
  # Lee el JSONL y genera un resumen JSON estructurado en reports/
  local report_file="${KERNELSEC_REPORTS_DIR}/report-$(date +%Y%m%d-%H%M%S).json"
  python3 - <<PYEOF
import json, sys
entries = []
with open('${KERNELSEC_LOG_FILE}') as f:
    for line in f:
        line = line.strip()
        if line:
            try:
                entries.append(json.loads(line))
            except json.JSONDecodeError:
                pass

cve_checks = [e for e in entries if e.get('event') == 'cve_check']
actions = [e for e in entries if e.get('event') == 'action']
risks = [e for e in entries if e.get('event') == 'risk']

report = {
    'kernelsec_version': '${KERNELSEC_VERSION}',
    'generated_at': '$(date -u +%Y-%m-%dT%H:%M:%SZ)',
    'summary': {
        'total_cves_checked': len(cve_checks),
        'vulnerable': sum(1 for e in cve_checks if e.get('status') == 'VULNERABLE'),
        'patched': sum(1 for e in cve_checks if e.get('status') == 'PATCHED'),
        'actions_taken': len(actions),
    },
    'cve_results': cve_checks,
    'risk_assessments': risks,
    'actions': actions,
}

with open('${report_file}', 'w') as f:
    json.dump(report, f, indent=2)
print(f'Report written to ${report_file}')
PYEOF
}

# ---------------------------------------------------------------------------
# §4 WARNING BANNER INTERACTIVO
# ---------------------------------------------------------------------------
log_warning_banner() {
  local action_desc="${1:-operación destructiva}"
  if [[ "${FORCE}" -eq 1 ]] || [[ "${DRY_RUN}" -eq 1 ]]; then
    log_msg "WARN" "Banner omitido (FORCE=${FORCE} DRY_RUN=${DRY_RUN})"
    return 0
  fi
  printf '%b\n' "${C_RED}"
  cat <<'BANNER'
 ██╗    ██╗ █████╗ ██████╗ ███╗   ██╗██╗███╗   ██╗ ██████╗
 ██║    ██║██╔══██╗██╔══██╗████╗  ██║██║████╗  ██║██╔════╝
 ██║ █╗ ██║███████║██████╔╝██╔██╗ ██║██║██╔██╗ ██║██║  ███╗
 ██║███╗██║██╔══██║██╔══██╗██║╚██╗██║██║██║╚██╗██║██║   ██║
 ╚███╔███╔╝██║  ██║██║  ██║██║ ╚████║██║██║ ╚████║╚██████╔╝
  ╚══╝╚══╝ ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═══╝╚═╝╚═╝  ╚═══╝ ╚═════╝
BANNER
  printf '%b\n' "${C_RESET}"
  printf '%bACCIÓN: %s%b\n' "${C_BOLD}" "${action_desc}" "${C_RESET}"
  printf 'Esta operación modificará el sistema. Escribe %bSI CONFIRMO%b para continuar: ' \
    "${C_BOLD}" "${C_RESET}"
  local reply
  read -r reply
  if [[ "${reply}" != "SI CONFIRMO" ]]; then
    log_msg "INFO" "Operación abortada por el usuario"
    exit "${EXIT_USER_ABORT}"
  fi
  log_msg "INFO" "Usuario confirmó: ${action_desc}"
}

export -f init_logger finalize_logger log_msg log_cve log_risk log_action emit_json_report log_warning_banner
