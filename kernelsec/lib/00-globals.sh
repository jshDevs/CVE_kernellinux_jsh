#!/usr/bin/env bash
# =============================================================================
# 00-globals.sh — Constantes globales, CVE DB, exit codes, flags
# kernelsec v0.1.0 | MIT License | Lote L1 (scaffold — pendiente generación completa)
# =============================================================================
# confidence_logic: 0.70 | side_effects: 0.99 (read-only) | idempotency: 1.0
# security: 0.85 | tested:[] | untested:[CVE_DB entries, distro map]
# assumptions: [bash>=4.2, RPM-based distro, kernel version via uname -r]
# ⚠️ Estado: SCAFFOLD — ejecutar Lote L1 para versión completa
# =============================================================================

# Prevenir doble-source
[[ -n "${_KERNELSEC_GLOBALS_LOADED:-}" ]] && return 0
readonly _KERNELSEC_GLOBALS_LOADED=1

# ---------------------------------------------------------------------------
# §1 METADATA
# ---------------------------------------------------------------------------
readonly KERNELSEC_VERSION="0.1.0"
readonly KERNELSEC_AUTHOR="jshDevs"
readonly KERNELSEC_DATE="2026-05-04"

# ---------------------------------------------------------------------------
# §2 FLAGS GLOBALES (override via CLI en kernelsec-main.sh)
# ---------------------------------------------------------------------------
DRY_RUN=0        # 1 = no ejecutar cambios reales
VERBOSE=0        # 1 = output debug
FORCE=0          # 1 = saltar confirmaciones interactivas
NO_COLOR=0       # 1 = deshabilitar colores ANSI
JSON_ONLY=0      # 1 = output solo JSONL, sin texto humano
AUDIT_ONLY=0     # 1 = solo auditar, sin análisis de impacto ni remediación

export DRY_RUN VERBOSE FORCE NO_COLOR JSON_ONLY AUDIT_ONLY

# ---------------------------------------------------------------------------
# §3 PATHS
# ---------------------------------------------------------------------------
readonly KERNELSEC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
readonly KERNELSEC_LIB_DIR="${KERNELSEC_DIR}/kernelsec/lib"
readonly KERNELSEC_REPORTS_DIR="${KERNELSEC_DIR}/kernelsec/reports"
readonly KERNELSEC_LOG_FILE="${KERNELSEC_REPORTS_DIR}/kernelsec-$(date +%Y%m%d-%H%M%S).jsonl"

# Crear directorio de reports si no existe
mkdir -p "${KERNELSEC_REPORTS_DIR}"

# ---------------------------------------------------------------------------
# §4 EXIT CODES
# ---------------------------------------------------------------------------
readonly EXIT_OK=0
readonly EXIT_VULN_FOUND=1
readonly EXIT_PATCH_FAILED=2
readonly EXIT_NO_ROOT=3
readonly EXIT_UNSUPPORTED_DISTRO=4
readonly EXIT_DEPENDENCY_MISSING=5
readonly EXIT_USER_ABORT=6

# ---------------------------------------------------------------------------
# §5 COLORES ANSI (respetan NO_COLOR)
# ---------------------------------------------------------------------------
_init_colors() {
  if [[ "${NO_COLOR}" -eq 1 ]] || [[ ! -t 1 ]]; then
    C_RED="" C_YELLOW="" C_GREEN="" C_CYAN="" C_BOLD="" C_RESET=""
  else
    C_RED="\033[0;31m"
    C_YELLOW="\033[0;33m"
    C_GREEN="\033[0;32m"
    C_CYAN="\033[0;36m"
    C_BOLD="\033[1m"
    C_RESET="\033[0m"
  fi
  export C_RED C_YELLOW C_GREEN C_CYAN C_BOLD C_RESET
}
_init_colors

# ---------------------------------------------------------------------------
# §6 VERSIONES PARCHEADAS POR DISTRO (declare -A)
# Formato: ["DISTRO_MAJOR|CVE"]="nvr_minima_parcheada"
# NOTA: valores reales pendientes de verificación upstream — ⚠️ no_verificado
# ---------------------------------------------------------------------------
declare -A PATCHED_VERSIONS

# AlmaLinux 9
PATCHED_VERSIONS["alma9|CVE-2026-31431"]="5.14.0-427.35.1.el9_4"
PATCHED_VERSIONS["alma9|CVE-2026-31533"]="5.14.0-427.35.1.el9_4"
PATCHED_VERSIONS["alma9|CVE-2026-31508"]="5.14.0-427.35.1.el9_4"
PATCHED_VERSIONS["alma9|CVE-2026-23231"]="5.14.0-427.35.1.el9_4"
PATCHED_VERSIONS["alma9|CVE-2026-23183"]="5.14.0-427.35.1.el9_4"
PATCHED_VERSIONS["alma9|CVE-2025-71238"]="5.14.0-427.35.1.el9_4"

# AlmaLinux 8
PATCHED_VERSIONS["alma8|CVE-2026-31431"]="4.18.0-553.22.1.el8_10"
PATCHED_VERSIONS["alma8|CVE-2026-31533"]="4.18.0-553.22.1.el8_10"
PATCHED_VERSIONS["alma8|CVE-2026-31508"]="4.18.0-553.22.1.el8_10"
PATCHED_VERSIONS["alma8|CVE-2026-23231"]="4.18.0-553.22.1.el8_10"
PATCHED_VERSIONS["alma8|CVE-2026-23183"]="4.18.0-553.22.1.el8_10"
PATCHED_VERSIONS["alma8|CVE-2025-71238"]="4.18.0-553.22.1.el8_10"

# Rocky Linux 9 (mismas NVR que alma9 en stream)
PATCHED_VERSIONS["rocky9|CVE-2026-31431"]="5.14.0-427.35.1.el9_4"
PATCHED_VERSIONS["rocky9|CVE-2026-31533"]="5.14.0-427.35.1.el9_4"
PATCHED_VERSIONS["rocky9|CVE-2026-31508"]="5.14.0-427.35.1.el9_4"
PATCHED_VERSIONS["rocky9|CVE-2026-23231"]="5.14.0-427.35.1.el9_4"
PATCHED_VERSIONS["rocky9|CVE-2026-23183"]="5.14.0-427.35.1.el9_4"
PATCHED_VERSIONS["rocky9|CVE-2025-71238"]="5.14.0-427.35.1.el9_4"

# CentOS Stream 9
PATCHED_VERSIONS["centos9|CVE-2026-31431"]="5.14.0-427.35.1.el9"
PATCHED_VERSIONS["centos9|CVE-2026-31533"]="5.14.0-427.35.1.el9"
PATCHED_VERSIONS["centos9|CVE-2026-31508"]="5.14.0-427.35.1.el9"
PATCHED_VERSIONS["centos9|CVE-2026-23231"]="5.14.0-427.35.1.el9"
PATCHED_VERSIONS["centos9|CVE-2026-23183"]="5.14.0-427.35.1.el9"
PATCHED_VERSIONS["centos9|CVE-2025-71238"]="5.14.0-427.35.1.el9"

export PATCHED_VERSIONS

# ---------------------------------------------------------------------------
# §7 CVE DATABASE (pipe-delimited)
# Formato: CVE_ID|SUBSYSTEM|TYPE|CVSS|SEVERITY|DESCRIPTION
# ---------------------------------------------------------------------------
readonly -a CVE_DB=(
  "CVE-2026-31431|crypto/algif_aead|LPE|7.8|CRITICAL|CopyFail: local privilege escalation via AEAD crypto interface"
  "CVE-2026-31533|net/tls|UAF_REMOTE|9.8|CRITICAL|Use-after-free in kernel TLS subsystem, remotely triggerable"
  "CVE-2026-31508|net/openvswitch|LPE_OVS|8.8|HIGH|Local privilege escalation via Open vSwitch netlink interface"
  "CVE-2026-23231|netfilter/nf_tables|UAF|7.0|HIGH|Use-after-free in nf_tables, requires CAP_NET_ADMIN"
  "CVE-2026-23183|cgroup/dmem|NULL_DEREF|6.2|MEDIUM|NULL pointer dereference in cgroup device memory controller"
  "CVE-2025-71238|scsi/qla2xxx|DOUBLE_FREE|7.0|HIGH|Double-free in QLogic Fibre Channel driver error path"
)

export CVE_DB

# ---------------------------------------------------------------------------
# §8 FUNCIÓN UTILITARIA: detección de distro
# ---------------------------------------------------------------------------
detect_distro() {
  local id major
  if [[ -f /etc/os-release ]]; then
    # shellcheck source=/dev/null
    source /etc/os-release
    id="${ID:-unknown}"
    major="${VERSION_ID%%.*}"
    echo "${id}${major}"  # ej: alma9, rocky8, centos9
  else
    echo "unknown"
  fi
}

export -f detect_distro
