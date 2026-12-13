#!/usr/bin/env bash
# Reproduce the 2026-12-13 estate audit and regenerate gap-register.json.
# Requires: gh (authenticated), jq. Read-only against the GitHub API.
#
# GitHub-derived fields are computed from the API. Hub figures (hf_*) and the two
# curated lists (orphan_spaces_no_source_repo, unverifiable) cannot be derived from
# `gh`; they are constants sourced from the HF connector during the audit and are
# reproduced verbatim here so the committed register has a single generator.
#
# Kernel coverage is absent by design: the Hub tooling cannot enumerate kernels.
set -euo pipefail

ORG="szl-holdings"
OUT="${1:-gap-register.json}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

echo "enumerating $ORG repos"
for p in 1 2 3 4 5; do
  gh api "/orgs/$ORG/repos?per_page=100&page=$p&type=all" \
    --jq '.[] | {name,visibility,archived,fork,description,license:.license.spdx_id,language,size,pushed_at,default_branch,topics}' \
    >> "$WORK/repos.jsonl"
done
jq -s '.' "$WORK/repos.jsonl" > "$WORK/repos.json"

echo "probing trees"
jq -r '.[] | "\(.name)\t\(.default_branch)"' "$WORK/repos.json" > "$WORK/pairs.tsv"
cat > "$WORK/probe.sh" <<'EOF'
#!/bin/bash
name="$1"; br="$2"
tree=$(gh api "/repos/szl-holdings/$name/git/trees/$br?recursive=1" --jq '[.tree[]|.path]' 2>/dev/null)
if [ -z "$tree" ] || [ "$tree" = "null" ]; then
  printf '%s\t0\t0\t0\t0\t0\n' "$name"; exit 0
fi
readme=$(printf '%s' "$tree" | jq -r '[.[]|select(test("^README(\\.[a-zA-Z]+)?$";"i"))]|length')
lic=$(printf '%s' "$tree" | jq -r '[.[]|select(test("^(LICENSE|LICENCE|COPYING)(\\.[a-zA-Z]+)?$";"i"))]|length')
ci=$(printf '%s' "$tree" | jq -r '[.[]|select(startswith(".github/workflows/"))]|length')
nfiles=$(printf '%s' "$tree" | jq -r 'length')
printf '%s\t%s\t%s\t%s\t%s\n' "$name" "$readme" "$lic" "$ci" "$nfiles"
EOF
chmod +x "$WORK/probe.sh"
xargs -P 12 -n 2 "$WORK/probe.sh" < "$WORK/pairs.tsv" > "$WORK/probe.tsv"

echo "building $OUT"
jq -R -s 'split("\n")|map(select(length>0)|split("\t"))|map({name:.[0],readme:(.[1]|tonumber),lic:(.[2]|tonumber),ci:(.[3]|tonumber),files:(.[4]|tonumber)})' \
  "$WORK/probe.tsv" > "$WORK/probe.json"

jq -n --slurpfile r "$WORK/repos.json" --slurpfile p "$WORK/probe.json" \
      --arg utc "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
      --arg cutoff "$(date -u -d '90 days ago' +%Y-%m-%dT%H:%M:%SZ)" '
  ($r[0]) as $repos | ($p[0]) as $probe |
  [$repos[] | . as $x | ($probe[]|select(.name==$x.name)) as $q | $x + {readme:$q.readme,lic:$q.lic,ci:$q.ci,files:$q.files}] as $m |
  {
    generated_utc: $utc,
    scope: {
      github_org: "szl-holdings",
      hf_org: "SZLHOLDINGS",
      note: "GitHub org is szl-holdings (hyphenated). szlholdings is 404 on orgs and users."
    },
    counts: {
      github_repos_total: ($m|length),
      public: ($m|map(select(.visibility=="public"))|length),
      private: ($m|map(select(.visibility=="private"))|length),
      archived: ($m|map(select(.archived))|length),
      empty: ($m|map(select(.files==0))|length),
      stale_90d: ($m|map(select((.archived|not) and .pushed_at < $cutoff))|length),
      no_readme: ($m|map(select(.readme==0))|length),
      no_license: ($m|map(select(.lic==0))|length),
      no_ci: ($m|map(select(.ci==0))|length),
      no_topics: ($m|map(select((.topics|length)==0))|length),
      hf_models: 234, hf_models_private: 94,
      hf_datasets: 89, hf_datasets_private: 6,
      hf_spaces: 92, hf_spaces_betterwithage: 5, hf_spaces_alloyscape: 56
    },
    gaps: {
      no_readme: ($m|map(select(.readme==0)|.name)),
      no_readme_live: ($m|map(select(.readme==0 and (.archived|not))|.name)),
      no_license_public: ($m|map(select(.lic==0 and .visibility=="public")|.name)),
      no_license_public_live: ($m|map(select(.lic==0 and .visibility=="public" and (.archived|not))|.name)),
      no_ci: ($m|map(select(.ci==0)|.name)),
      no_ci_live: ($m|map(select(.ci==0 and (.archived|not))|.name)),
      no_topics: ($m|map(select((.topics|length)==0)|.name)),
      no_topics_live: ($m|map(select((.topics|length)==0 and (.archived|not))|.name)),
      orphan_spaces_no_source_repo: [
        "gate-replay", "commander-bridge", "estate-ops-dashboard",
        "estate-release-heatmap", "leanproof-heatmap", "trace-receipts"
      ]
    },
    unverifiable: [
      "HF kernels: hf_fs rejects kernels as a URI type; kernel alignment not auditable with current tooling.",
      "gate-replay 13/13 replayer checks: verify_receipt.py was not executed during this audit.",
      "v5 harness _V3 verdict suffix rule: eval_gate_v5.py not present on any reachable device."
    ],
    repos: ($m|map({name,visibility,archived,license:.lic,readme,ci,topics:(.topics|length),files,pushed_at}))
  }' > "$OUT"

echo "wrote $OUT ($(jq '.counts.github_repos_total' "$OUT") repos)"
