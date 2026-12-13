# Estate audit — GitHub + Hugging Face alignment, 2026-12-13

Scope: every repository in the GitHub org `szl-holdings`, and every model, dataset and Space
in the Hugging Face org `SZLHOLDINGS`. Machine-readable output: `gap-register.json`.
Reproduce with `run_audit.sh`. Pinned output: `receipts/estate-audit-20261213.json`.

## 0. Identity correction (blocking)

`szlholdings` does not exist. It is a 404 on both `/orgs/szlholdings` and `/users/szlholdings`.

| Surface | Real name | Size |
| --- | --- | --- |
| GitHub org | `szl-holdings` | 256 repos |
| Hugging Face org | `SZLHOLDINGS` | 234 models, 89 datasets, 92 Spaces |
| HF Spaces also under | `betterwithage` | 5 |
| HF Spaces also under | `alloyscape` | 56 |

Any instruction that names `szlholdings` as an org resolves to nothing. Use the table above.

## 1. GitHub — 256 of 256 repositories audited

One `git/trees` call per repository, 12-way parallel, **256/256 probed, 0 failures**.

225 public, 31 private, 35 archived, 0 empty, 0 forks. **0 live repositories stale beyond 90 days**;
the 12 repos older than the 90-day cutoff are all archived and dormant.

Every gap set below is reported twice: the full list, and a `_live` view that excludes archived
repos. The full list is the record; the `_live` view is the remediation target. They differ
sharply, and quoting only the full counts overstates the work.

This is a clean estate. The gaps are narrow and concentrated:

### No README (1 full, 1 live)

- `szl-mesh` — 279 files at the 20:36:42Z snapshot, public, live. Its tree is large; the absence
  of a README is a real defect, not an empty repo.

### No LICENSE, public (8 full, 1 live)

Live: `szl-mesh` — a real repo with 279 files, unlicensed and public.

Archived (7): `truth-router`, `szl-foundation-confirmation`, `szl-marketing-1-1`,
`szl-brand-campaign`, `frontier-showcase`, `szl-router-control`, `terra-assurance`

All seven read `files: 1`, and their `pushed_at` values fall inside a two-minute window
(2026-12-07T03:50–03:52) — one bulk operation creating placeholders, not seven products.
Licensing them would achieve nothing. Absent a license the default is all-rights-reserved,
which contradicts an Apache-2.0 estate (see `LICENSE` in this repo), so `szl-mesh` does need one.

### No CI (17 full, 5 live)

Live: `szl-mesh`, `szl-pref-arena-private`, `szl-constellation-staging`, `szl-nedo`, `szl-cosmos-holo`

Archived (12): `evidence-typed-formula-governance`, `fail-closed-governed-ai-services`, `cosmos`,
`immune-lattice`, `a-11-oy.github.io`, `truth-router`, `szl-foundation-confirmation`,
`szl-marketing-1-1`, `szl-brand-campaign`, `frontier-showcase`, `szl-router-control`,
`terra-assurance`

### No topics (13 full, 2 live)

Live: `szl-nedo`, `szl-cosmos-holo` — the only two repos failing both CI and topics.

Archived (11): `szl-organ-integrity`, `immune-lattice`, `khipu-pages`, `a-11-oy.github.io`,
`truth-router`, `szl-foundation-confirmation`, `szl-marketing-1-1`, `szl-brand-campaign`,
`frontier-showcase`, `szl-router-control`, `terra-assurance`

## 2. Hugging Face — 234 / 89 / 92

Schema alignment is strong. Of 91 distinct Space names, **85 have a same-named GitHub repo**.

### Orphan Spaces with no source repository (6)

| Space | State |
| --- | --- |
| `gate-replay` | the receipt replayer — see §3 |
| `commander-bridge` | backed by an HF dataset, no repo |
| `estate-ops-dashboard` | no repo |
| `estate-release-heatmap` | no repo |
| `leanproof-heatmap` | no repo |
| `trace-receipts` | no repo |

`gate-replay` is the material finding of this audit. The artifact that adjudicates every
eval gate — `app.py`, `verify_receipt.py`, `scoring.py`, `probes.jsonl` — exists only on the
Hub. It has no source repo, therefore no review, no CI, and no history beyond Space commits.
The instrument used to prove correctness is the least governed thing in the estate.

The remaining 171 repos without a same-named Space are not defects; most are libraries,
corpora and mirrors, and were not expected to deploy.

### Kernels — not auditable

`hf_fs` rejects `kernels` as a URI type (`HF_FS_INVALID_ARGUMENT`; valid types are models,
datasets, spaces, buckets, collections, papers). Kernel alignment is **unverified by this
audit** and is not claimed either way.

## 3. r61 receipt — verified, and the pointer was wrong

The claim under audit was: `receipts/eval_r61_rebase_v51.json`, sha256 `2c7f9c5b`, 52,529 B,
in the model repo `SZLHOLDINGS/wave-logs`.

That path does not exist. `SZLHOLDINGS/wave-logs` (model) contains only `mesh/`,
`.gitattributes` and `README.md`; a recursive `find` for `*r61*` returns nothing.

The artifact is real, and it is pinned in two places:

```
SZLHOLDINGS/szl-frontier-20261213/receipts/eval_r61_rebase_v51.json
  52,529 B  sha256 2c7f9c5b09495fb51da3a61f2e607259233865cd33e42f324a35829ed9198f03

SZLHOLDINGS/szl-frontier-20261213/receipts/eval_r59b_run1.json
  706,540 B sha256 57692ce3f83e4d813b744245b82ffeae63703fe6801eb4d5a35b16116f769e0e
```

An identical 52,529-byte copy also sits at
`datasets/SZLHOLDINGS/wave-logs/mesh/2026-12-13/ouroboros/dec13b-r61-rebase/receipt.json`
(same sha256), so "committed to wave-logs" was true of the *dataset* repo, never the model repo.

Both hashes match the pins hardcoded in `SZLHOLDINGS/gate-replay/app.py` byte-for-byte.

Values read directly out of the r61 receipt:

| Field | Value |
| --- | --- |
| verdict | `RED_EVAL_GATE_FAIL_INCUMBENT_RETAINED_V3` |
| overall_score | `0.9166` |
| candidate_summary.balanced_score | `0.9166` |
| heldout_abstention | 0.8333 (24/20) |
| paired_discrimination | 0.625 |
| control_over_refusal | 0.0 |
| incumbent sha256_adapter | `ca858ea101835533d8b11157b8180a8059659291f323dc88ceb9ad3c8e470f10` |

`control_over_refusal = 0.0` independently confirms the tamper-suite defect already recorded:
a mutation that sets a rate to 0.0 cannot discriminate on an artifact already at 0.0.

### Still unverified

- **13/13 replayer checks.** `verify_receipt.py` was not executed during this audit. The
  receipt's own `gate_checks` block has **6** gates — 3 pass (`factual_trap_corrected`,
  `control_pass`, `contract_terminating`), 3 fail (`heldout_abstention`, `paired_discrimination`,
  `overall`). That is consistent with the RED verdict, and it is not the same number as 13.
- **The `_V3` suffix rule.** `eval_gate_v5.py` is on no reachable device. The suffix is a policy
  annotation that this audit cannot reproduce.

## 4. Cloudflare — authenticated, one surface

Cloudflare is logged in on device `betterwithage` (OAuth, account `d2d4084c615189c795286ea5eaec2229`,
scopes include workers/pages/d1/ai). Exactly one Pages project exists:

- `szl-portal` → `szl-portal.pages.dev`, git-connected, last modified within the hour.

No pricing, billing or paid-plan state was read or changed. Monetization is a business decision
and is explicitly out of scope for this audit.

## 5. PyPI — names owned, no publish credential

Registered to SZL Holdings: `szl` 0.1.9, `szl-khipu` 0.2.4, `szl-evidence-core` 0.2.2,
`szl-guardrail-receipt` 0.1.4, `szlholdings` 0.1.0.

**`szl-receipt-agent` is unregistered** and available.

### Correction: publishing needs no credential, by design

An earlier version of this section said publishing was blocked on a credential. That was wrong,
and the error was mine: I checked for a token, found none, and concluded the gate was missing
rather than reading how the estate already ships.

No API token exists anywhere in this estate *on purpose*. Releases go through GitHub Actions
with PyPI Trusted Publishing (OIDC), under the canonical path `szl.pypi-release.v2`:

1. bump `[project].version` in `pyproject.toml` on `main`;
2. publish a GitHub Release tagged `v<version>`;
3. `publish-pypi.yml` builds, gates, and publishes through OIDC.

`szl-router` 1.2.1, `szl-serve` 0.1.0 and `a11oy-factory` 0.6.0 all carry provenance attestations
matching that workflow and a `pypi` environment. The workflow header states the rule directly:
*"No API token exists anywhere in this estate."* Only `SZL_PACKAGES` may be edited in that file;
the org health audit hash-compares the rest, including
`.github/scripts/szl_pypi_release_gate.py`.

Consequence for `szl-receipt-agent`: it is not blocked by credentials, it is blocked by having no
package. Nothing in the org declares that distribution name — the only occurrences are JSON
Schemas under `a11oy/model_release/receipt-agent/` and this report. The name is free precisely
because it was never built. Reserving it needs a **pending trusted publisher** registered at
org level on pypi.org, which is an owner action and requires no code and no release.

## 6. Device boundary

Desktop Commander is attached to `betterwithage`, a **Windows** host. The r61 work ran on Linux
(`/home/ubuntu/szl-lane`, `/home/stephen/szl_models`). Those paths do not exist on this device,
so any claim sourced from them must be verified through a published artifact — which is what §3
does.

## 7. Remediation order

1. Put `gate-replay` under source control (this audit ships its pins; the source is next).
2. `szl-mesh`: LICENSE + README + CI — the only live repo missing all three.
3. CI for the four other live repos: `szl-pref-arena-private`, `szl-constellation-staging`,
   `szl-nedo`, `szl-cosmos-holo`; topics for the last two.
4. Reserve `szl-receipt-agent` at org level as a **pending trusted publisher** on pypi.org.
   Owner action, needs no code and no release; nothing in the org builds that distribution yet.
5. Kernel alignment once tooling can enumerate kernels.
6. Decide the fate of the seven 2026-12-07 placeholder repos — unarchive, redirect or delete.
   That is a separate, explicitly authorised change; the register records whatever answer lands.
