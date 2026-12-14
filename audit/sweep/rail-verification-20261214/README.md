# Is the rail up? Measured, and it found one real defect

Date: 2026-12-14. Scope: every repository in `szl-holdings` that carries the
canonical `.github/workflows/repo-hygiene.yml` on `main` — 180 of 227 live
repositories.

This answers a specific question ("is the gate actually running?") with evidence
rather than by re-reading the file that defines it. The file being present proves
nothing on its own; a workflow can sit on `main` and never fire, or fire and skip
the step that matters.

Measured twice, on two machines, by different code paths:

- Windows host, `gh` CLI, per-repo `gh run list --workflow repo-hygiene.yml --limit 1`
- Linux sandbox, `gh` CLI, the same query written independently

Both returned **180/180 `completed` / `success`** on the latest run of each repo.

## What was verified, and what each check rules out

| Check | Result | What it rules out |
|---|---|---|
| Latest run per gated repo | 180/180 green | a gate that is present but red |
| Run timestamps | span 2026-12-12T11:17Z .. 2026-12-14T12:16Z | a workflow that never fires |
| Trigger mix | 174 push, 5 pull_request, 1 dispatch | a rail that only runs by hand |
| Blob sha of workflow + checker | 180/180 identical to canonical | a stale checker that passes because it tests less |
| Last 15 runs per repo, all 180 | 178 repos with zero non-success | an intermittently failing gate |

Content parity is the check that matters most and is the one nobody had run. Every
repo reports `RESULT PASS` against its *own* vendored copy of
`repo_hygiene_check.py`. If one of those copies were older than canonical, the pass
would be true and worthless. They are not older: every copy is
`sha256 89a7f95c…` (checker) and every workflow is `05c8a96b…`, byte-identical to
`szl-repo-template`.

## The one red run, and what it actually was

`szl-microscopy-pilot`, run `49184882592`, failed on `push` to `main` at
2026-12-14T00:25:16Z. Its content was clean — all six guards `PASS`.

The cause was a GitHub **settings flag**, not content and not a workflow bug. The
repo carried `is_template: true`. The workflow's two guard steps are complementary:

```
Repository hygiene check (fail-closed)   if: !github.event.repository.is_template
Template self-check (template only)      if:  github.event.repository.is_template
```

With the flag set, the real gate was skipped and the template self-check ran. That
step asserts the tree must fail in exactly one way, with `placeholders` as the only
failing guard — because that is how the template skeleton is supposed to behave.
A clean repository cannot satisfy it, so the run failed. It failed **correctly**: it
reported a repository that had been mislabelled as a template.

The workflow was not changed. The flag was.

- Exactly 2 repos in the org carried the flag: `szl-repo-template` (correct) and
  `szl-microscopy-pilot` (wrong). See `templates-flagged.txt`.
- Flag cleared via `PATCH /repos/szl-holdings/szl-microscopy-pilot {"is_template":
  false}`.
- Repair proved by execution, not by the API echo: re-dispatched run
  `49245030517` → `completed/success`, with
  `Repository hygiene check (fail-closed) => success` and
  `Template self-check => skipped`. Correct polarity restored.

## Correction to the earlier number

The previous report said "180 repos gated on `main`". That was a **file-presence**
count. One of those 180 had its gate skipped by the settings flag, so the count of
repos whose gate was genuinely *enforced* was **179**.

It is 180 now, and the claim is stronger than the one it replaces: it rests on an
executed, green `Repository hygiene check` step per repo, not on a file being
present.

## Flake scan: the three cancelled runs that were not failures

`szl-armor` showed 3 `cancelled` runs at 2026-12-14T06:42:05/07/08Z. Three distinct
commits (`fd60c75a`, `39f501b0`, `676c1807`) were pushed inside four seconds;
`concurrency: cancel-in-progress: true` superseded the older two. The fourth push
(`53eb6836`) succeeded, and the `pull_request` run on the same commit also
succeeded. This is the concurrency group working. It is recorded here because
"cancelled" in a tally is indistinguishable from "broken" unless someone checks.

## What this does not establish

- It does not establish that the 47 live repositories without the workflow are
  fine. They are not; 29 of them have hygiene PRs open and 5 have no fix at all.
- It does not establish anything about archived repositories. They are excluded.
- It says nothing about whether the guards are the *right* guards. Only that the
  same six run everywhere and agree.

## Reproducing

```
while read -r r; do
  gh run list -R "szl-holdings/$r" --workflow repo-hygiene.yml --limit 1 \
    --json status,conclusion,createdAt,event,databaseId \
    --jq '.[0] | [(.status//""),(.conclusion//""),(.createdAt//""),(.event//""),((.databaseId//0)|tostring)] | @tsv'
done < gated-list.txt
```

`rail-state.tsv` is that output for the 180 gated repos, captured after the fix.
