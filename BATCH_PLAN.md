# Plan de Ejecución por Lotes — kernelsec

> **Perplexity WS v3.1** | 2026-05-04 | confidence: 0.97

Objetivo: generar los 6 artefactos ejecutables en **6 lotes** manteniendo cada petición bajo ~2,000 tokens de salida y respetando el grafo de dependencias.

## Grafo de dependencias

```
00-globals.sh  ←── base de todo (sin deps)
01-logger.sh   ←── depende de 00-globals.sh
test-logger.sh ←── depende de 01-logger.sh
02-detect.sh   ←── depende de 00-globals + 01-logger
03-impact.sh   ←── depende de 02-detect (consume VULN_STATUS)
04-remediate.sh ←── depende de 02-detect + 03-impact (consume RISK_SCORE)
kernelsec-main.sh ←── orquesta todos
test-detect.sh + test-remediate.sh ←── finales
```

## Tabla de lotes

| Lote | Artefacto(s) | Fuente | Tokens est. | Estado |
|------|-------------|--------|-------------|--------|
| **L1** | `lib/00-globals.sh` | master-prompt-parte1 §Prompt-1A | ~900 | 🟡 scaffold |
| **L2** | `lib/01-logger.sh` | master-prompt-parte1 §Prompt-1B | ~1,400 | 🟡 scaffold |
| **L3** | `tests/test-logger.sh` | master-prompt-parte1 §Prompt-1C | ~700 | 🟡 scaffold |
| **L4** | `lib/02-detect.sh` + `lib/03-impact.sh` | master-prompt-parte2 completo | ~1,800 | 🟡 scaffold |
| **L5** | `lib/04-remediate.sh` | master-prompt-parte3 §remediate | ~1,200 | 🟡 scaffold |
| **L6** | `kernelsec-main.sh` + `test-detect.sh` + `test-remediate.sh` | parte2 §main + parte3 §tests | ~1,100 | 🟡 scaffold |

**Leyenda:** ✅ completo | 🟡 scaffold | ❌ pendiente

## Verificación entre lotes

```bash
# Después de cada lote:
bash -n kernelsec/lib/<archivo>.sh   # syntax check
shellcheck kernelsec/lib/<archivo>.sh # static analysis

# Después de L3:
bash kernelsec/tests/test-logger.sh

# Después de L6:
bash kernelsec/tests/test-detect.sh
bash kernelsec/tests/test-remediate.sh
```

## Contexto mínimo por lote

No reenviar los ~45,000 chars del master-prompt completo. Solo incluir:

- **Siempre:** restricciones absolutas + convenciones de código + checklist QA
- **L1:** spec de 00-globals.sh únicamente
- **L2:** spec de 01-logger.sh + vars exportadas de L1
- **L3:** spec tests + firmas de funciones de L2
- **L4:** master-prompt-parte2 completo
- **L5:** master-prompt-parte3 §remediación + RISK_SCORE de L4
- **L6:** master-prompt-parte2 §main + parte3 §tests
