# Estate hygiene sweep — measured, not assumed

Scope: the `szl-holdings` GitHub organisation, measured one repository at a time
against the estate's own canonical hygiene checker.

The checker is `szl-repo-template/scripts/repo_hygiene_check.py`, copied verbatim
into `pipeline/` for reproducibility:

```
sha256  ec62018a744986c655e530e9c15cbed3dd64f7e389d4fbb170a62de79c63e9dd  repo_hygiene_check.py
```

It is fail-closed and exits non-zero. Six guards: `citation`, `placeholders`,
`limitations`, `boundary`, `lockfile`, `license`.

## Why this uses that checker at all

It is the only hygiene standard the estate actually has. It is referenced in six
files, all inside `szl-repo-template`, and its workflow skips the real check when
`repository.is_template` is true — so it governs repositories *created from* the
template and has never gated anything else.

An earlier plan to draft `.gitignore` and `CODEOWNERS` across the organisation was
dropped: the standard does not check either file, so producing them would have
optimised metrics the standard ignores.

## Method

Each repository is cloned `--depth 1`, checked, and the clone deleted immediately.
No repository is modified by the sweep.

```
./pipeline/sweep.sh <repo-name>     # one row: name, verdict, failing guards
```

Coverage: **200 of 256 repositories (78%)**, in five batches of forty.

## Results — live repositories only

The raw sweep is `sweep_all.tsv` (200 rows). `sweep_live.tsv` excludes the
**28 swept repositories that are archived**, listed in `archived.txt` (the
organisation has 35 archived in total).

Archived repositories are read-only: GitHub refuses pushes to them. Counting them
as failures measures something nobody can fix, so they are excluded from the
denominator and reported separately.

Live denominator: **172 repositories.**

| Guard | Failing | Rate |
|---|---|---|
| `boundary` | 170 | 98% |
| `limitations` | 153 | 88% |
| `citation` | 77 | 44% |
| `lockfile` | 65 | 37% |
| `license` | **0** | **0%** |
| `placeholders` | **0** | **0%** |

Verdict: **172 of 172 live repositories fail** the standard. Not one passes.

Failing-guard count per live repository:

| Guards failing | Repositories |
|---|---|
| 1 | 7 |
| 2 | 55 |
| 3 | 92 |
| 4 | 18 |

## The finding that matters

`boundary` fails in 170 of 172 live repositories, and the failure is almost always
the same: there is no heading containing "data boundary" anywhere in the README.
`boundary_messages.tsv` records the guard's message for the 120 repositories
sampled at that stage; the overwhelming majority read
`README.md has no 'Scope and data boundary' heading`.

This is not drift, where some repositories adopted a section and others fell
behind. A requirement failing in 98% of live repositories was never propagated
past the template.

The two live repositories that do satisfy it are `szl-evidence-mandate` and
`szl-forge`. They are the estate's reference implementations:

> This repository is not a clinical tool: its evidence engine and audits must
> never receive patient data, PHI or clinical records.

> `clinical-gateway/` is outside this statement. It is a separately bounded
> integration surface for synthetic and already-deidentified result traffic [...]
> The rest of this kit is not for clinical use.

Both are hand-written and specific to their repository. Neither is boilerplate,
which is the standard the rest of the estate should meet rather than a sentence to
paste.

## Two corrections recorded against this analysis

Both were made during the sweep and are kept here rather than quietly fixed.

1. **An earlier claim that no repository had the boundary section was wrong.** It
   was based on 120 sampled repositories and stated as an invariant. Batch four
   found the two above. The correct statement is 98%, not 100%.

2. **The denominators were wrong.** The first pass counted archived repositories
   as failures. Excluding them changes `license` from a 2% failure rate to zero —
   every `license` failure observed was an archived repository.

## Remediation

A pipeline (`pipeline/`, described below) drafts only the sections the checker
reports as missing, grounded in each repository's own README, then re-runs the
checker before committing. Nothing is committed that the checker does not pass.

Delivered on `main` directly:

`pitch-collateral`, `scientific-evidence-gate`, `szl-blocked`, `szl-formulas`,
`a11oy-factory`, `acoustic-validation`, `anatomy`, `ChaskaLLM`, `sda`.

Delivered as draft pull requests, because `main` is protected in those
repositories:

`a11oy-net` #372, `killinchu` #689, `nexus` #159, `szl-doctrine` #96.

Not deliverable: `lean-kernel`, `ouroboros`, `khipu-lab` — archived, read-only.
The pushes were refused by GitHub, correctly.

## Reproducing

Committed here:

```
pipeline/repo_hygiene_check.py   # the canonical checker, verbatim
pipeline/sweep.sh                # check one repository, print one row
```

Not committed here, and therefore not claimed: the generation harness that
drafts and commits sections (`worker.py`, `patch_readme.py`, `cff_fix.py`,
`verify_all.py`). It is a working pipeline, but a pipeline committed after the
fact without its model configuration, prompts and per-run raw replies would be
unverifiable. It belongs in this repository with those replies, as a follow-up,
rather than as source without evidence.

`repo_hygiene_check.py` is dormant inside the template. Any remediation that is
not accompanied by wiring that workflow into each repository will rot exactly
the way the last one did.

## Open decision

Whether the hygiene standard is estate-wide or new-repositories-only. The
evidence now supports either answer, but not ambiguity: at 172 of 172 live
repositories failing, the estate currently has no working standard outside the
template.
