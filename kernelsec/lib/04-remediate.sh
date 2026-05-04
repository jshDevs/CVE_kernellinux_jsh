#!/usr/bin/env bash
# =============================================================================
# 04-remediate.sh — Remediación guiada (requiere root + confirmación explícita)
# kernelsec v0.1.0 | MIT License | Lote L5 (scaffold — pendiente generación completa)
# =============================================================================
# confidence_logic: 0.65 | side_effects: 0.30 (destructivo en producción) | idempotency: 0.85
# security: 0.80 | tested:[] | untested:[dnf transactions, grub backup, service restart]
# ⚠️ Estado: SCAFFOLD — ejecutar Lote L5 para versión completa
# RESTRICCIONES ABSOLUTAS:
#   - NUNCA reboot automático
#   - NUNCA modificar GRUB sin backup verificado
#   - SIEMPRE --assumeno antes de instalar
#   - NUNCA eval con input externo
#   - NUNCA rm -rf sin validar path no vacío
# =============================================================================

[[ -n "${_KERNELSEC_REMEDIATE_LOADED:-}" ]] && return 0
readonly _KERNELSEC_REMEDIATE_LOADED=1

# shellcheck source=lib/00-globals.sh
[[ -z "${_KERNELSEC_GLOBALS_LOADED:-}" ]] && \
  source "$(dirname "${BASH_SOURCE[0]}")/00-globals.sh"
[[ -z "${_KERNELSEC_LOGGER_LOADED:-}" ]] && \
  source "$(dirname "${BASH_SOURCE[0]}")/01-logger.sh"

# TODO (Lote L5): Implementar
# - check_root()
# - backup_grub() → verifica backup antes de cualquier cambio
# - dry_run_update() → dnf --assumeno
# - apply_kernel_update() → dnf update kernel con log_warning_banner
# - disable_vulnerable_module() → modprobe -r + blacklist
# - remediate_cve() → dispatcher por CVE
# - remediate_all_vulnerable() → itera VULN_STATUS[VULNERABLE]

remediate_cve() {
  log_msg "WARN" "04-remediate.sh: scaffold — implementación pendiente (Lote L5)"
  return "${EXIT_DEPENDENCY_MISSING}"
}

export -f remediate_cve
