# CVE_kernellinux_jsh — kernelsec Framework

> **Autor:** jshDevs · **Versión:** 0.1.0-scaffold · **Licencia:** MIT

Framework modular en Bash para auditar y remediar CVEs críticos del kernel Linux en distribuciones RPM-based (AlmaLinux 8/9, Rocky Linux 8/9, CentOS Stream 8/9/10).

## CVEs cubiertos

| CVE | Subsistema | Tipo | CVSS | Severidad |
|-----|-----------|------|------|----------|
| CVE-2026-31431 (CopyFail) | `crypto/algif_aead` | LPE | 7.8 | CRITICAL |
| CVE-2026-31533 | `net/tls` | UAF remoto | 9.8 | CRITICAL |
| CVE-2026-31508 | `net/openvswitch` | LPE OVS | 8.8 | HIGH |
| CVE-2026-23231 | `netfilter/nf_tables` | UAF | 7.0 | HIGH |
| CVE-2026-23183 | `cgroup/dmem` | NULL deref DoS | 6.2 | MEDIUM |
| CVE-2025-71238 | `scsi/qla2xxx` | double-free | 7.0 | HIGH |

## Arquitectura

```
kernelsec/
├── kernelsec-main.sh          # Orquestador principal
├── lib/
│   ├── 00-globals.sh          # Constantes, flags, CVE DB
│   ├── 01-logger.sh           # Logger JSONL estructurado
│   ├── 02-detect.sh           # Detección solo-lectura
│   ├── 03-impact.sh           # Análisis de impacto en apps
│   └── 04-remediate.sh        # Remediación guiada
├── tests/
│   ├── test-logger.sh
│   ├── test-detect.sh
│   └── test-remediate.sh
└── reports/
```

## Flujo de ejecución

```
Auditoría (sin root) → Análisis de impacto (root+lsof) → Remediación (root+confirmación)
```

## Restricciones absolutas de seguridad

- ❌ `reboot` automático bajo ninguna circunstancia
- ❌ Modificar GRUB sin respaldo previo verificado
- ❌ Instalar paquetes sin `--assumeno` (dry-run) primero
- ❌ `eval` con input externo
- ❌ `rm -rf` sin validación previa del path no vacío

## Plan de desarrollo por lotes

Ver [BATCH_PLAN.md](./BATCH_PLAN.md) para el roadmap completo de 6 lotes.

## Uso rápido

```bash
# Auditoría (sin root)
bash kernelsec/kernelsec-main.sh --audit

# Dry-run completo
bash kernelsec/kernelsec-main.sh --dry-run --verbose

# Remediación guiada (requiere root)
sudo bash kernelsec/kernelsec-main.sh --remediate --cve CVE-2026-31431
```

## Requerimientos

- Bash 4.2+
- `shellcheck` (desarrollo)
- `rpm` / `uname` / `lsof` (runtime)
- AlmaLinux 8/9 | Rocky Linux 8/9 | CentOS Stream 8/9/10
