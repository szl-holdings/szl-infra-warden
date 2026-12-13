# audit/

Estate-wide audit of GitHub org `szl-holdings` and Hugging Face org `SZLHOLDINGS`.

| File | Purpose |
| --- | --- |
| `2026-12-13-estate-audit.md` | findings, with corrected claims and explicit unverified items |
| `gap-register.json` | machine-readable register: 256 repos + every gap set |
| `run_audit.sh` | regenerates `gap-register.json` from the live API |
| `receipts/estate-audit-20261213.json` | hashes of the above, plus verified Hub artifact pins |

Regenerate:

```bash
cd audit && ./run_audit.sh gap-register.json
```

This directory is additive. The repository's mirrored application files are untouched; this
repo remains a backing mirror of the HF Space `SZLHOLDINGS/szl-infra-warden`.

Read the audit before acting on the register. Three items are recorded as **unverifiable**, not
as passing: Hub kernel alignment, the `gate-replay` 13/13 replayer count, and the `_V3` verdict
suffix rule. Do not cite them as confirmed.
