# Remediation, 2026-12-13 — final state

Measured by cloning each repository's `main` and running the canonical checker
from `../pipeline/repo_hygiene_check.py`. Not reported by the generator.

## Result

| Set | Passing |
|---|---|
| The 90 automated targets | **90 / 90** |
| The final 20 that had been outstanding | **20 / 20** |

`final-state-90.tsv` and `final-state-the-20.tsv` are the per-repository verdicts.

## What was actually wrong with the 20

They were not a prompt-quality problem, which is what two earlier passes assumed.
They were an **unclosed code fence** problem.

Fifteen of the twenty READMEs contain an odd number of fence markers — a
` ``` ` that opens and never closes. `section_bodies()` calls `strip_fences()`
before it looks for headings, so everything after that line is treated as code.
A section appended to the end of such a file is invisible to the checker.

Five of the twenty already had a heading matching the limitations pattern. It was
inside the fence, so it did not count.

Fix: the patcher now computes a fence mask, inserts only outside fenced regions,
and prefers a position before the first fence line. It also preserves the file's
original line endings, which removes the whole-file-rewrite defect seen on
`szl-constellation` (a fourteen-line addition presented as `-171 +184`).

## The last two

`lean-rlvr-proving-ground` and `szl-humanitarian-causal-twin` carried a
pre-existing malformed `CITATION.cff`: `message`, `title` and `repository-code`
were line-wrapped with the opening and closing quotes on their own lines, which
strict YAML reads as an unterminated quoted scalar.

The values and the author are unchanged. Only the wrapping was removed.
`repository-code` fragments were joined without a space so the URL survives.
