#!/bin/bash
name="$1"
d="/tmp/sw/$name"
rm -rf "$d"
if ! gh repo clone "szl-holdings/$name" "$d" -- --depth 1 --quiet >/dev/null 2>&1; then
  printf '%s\tCLONE_FAIL\t\n' "$name"; rm -rf "$d"; exit 0
fi
out=$(python3 /workspace/hygt/tmpl/repo_hygiene_check.py "$d" 2>&1)
res=$(printf '%s' "$out" | tail -1 | sed 's/ (exit.*//')
fails=$(printf '%s' "$out" | grep '^FAIL' | sed 's/^FAIL  //; s/:.*//' | tr '\n' ',' | sed 's/,$//')
printf '%s\t%s\t%s\n' "$name" "${res:-NO_OUTPUT}" "${fails}"
rm -rf "$d"
