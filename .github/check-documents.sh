#!/usr/bin/env bash
set -euo pipefail

output_dir=${1:?Pass the directory containing the generated documents}
shopt -s nullglob
sources=(docs/*.md)

if ((${#sources[@]} == 0)); then
  echo "No Markdown sources found in docs/." >&2
  exit 1
fi

for source in "${sources[@]}"; do
  name=${source##*/}
  name=${name%.md}
  title=$(head -n 1 "$source")
  title=${title#\# }
  html="$output_dir/$name.html"
  pdf="$output_dir/$name.pdf"

  if [[ ! -s "$html" || ! -s "$pdf" ]]; then
    echo "Missing or empty output for $source." >&2
    exit 1
  fi
  if ! grep -Eiq '<!doctype html' "$html"; then
    echo "The HTML for $source is not a standalone document." >&2
    exit 1
  fi
  if ! grep -Fq "$title" "$html"; then
    echo "The HTML for $source does not contain its title." >&2
    exit 1
  fi
  text=$(pdftotext "$pdf" -)
  if ! grep -Fq "$title" <<< "$text"; then
    echo "The PDF for $source does not contain its title." >&2
    exit 1
  fi
done

echo "HTML and PDF documents are present and contain their titles."
