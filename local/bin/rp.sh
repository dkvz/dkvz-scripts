#!/bin/bash

# Script name stands for "read page"
# Give it a URL, will use wget to download the content
# (wget follows redirections so it's cool)
# Hopefuly check that it's HTML
# Transform it into markdown
# Open the markdown in some editor

set -euo pipefail

if command -v nvim >/dev/null 2>&1; then
  DEFAULT_EDITOR="nvim"
else
  DEFAULT_EDITOR="vi"
fi

EDITOR_TO_RUN="${GUI_TEXT_EDITOR:-$DEFAULT_EDITOR}"
# The curl user agent is refused by some websites
UA="Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:155.0) Gecko/20100101 Firefox/155.0"

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <url>" >&2
  echo "Attempts to fetch given URL, convert to markdown then open in editor" >&2
  exit 1
fi

url="$1"
tmpfile=$(mktemp /tmp/rp.XXXXXX.html)
trap 'rm -f "$tmpfile"' EXIT

echo "Fetching..."
if wget -q --user-agent="$UA" -O "$tmpfile" "$url"; then
  mime=$(file --mime-type -b "$tmpfile")
  if [[ "$mime" != "text/html" && "$mime" != "application/xhtml+xml" ]]; then
    echo "Content doesn't seem to be HTML (mime type: $mime)" >&2
    exit 1
  fi

  mdfile=$(mktemp /tmp/rp.XXXXXX.md)
  trap 'rm -f "$tmpfile" "$mdfile"' EXIT

  echo "Converting..."

  # html2text "$tmpfile" >"$mdfile"
  pandoc "$tmpfile" -f html -t gfm -o "$mdfile"
  # Has better links but escapes all of the single quotes:
  # pandoc "$tmpfile" -f html -t markdown -o "$mdfile"

  # Run a whole bunch of replaces:
  perl -0777 -pi -e 's/<\/?(div|span)(\s+[^>]*)?>//gsi' "$mdfile"
  # If there's more than 3 consecutive lines, remove them:
  perl -0777 -pi -e 's/\n{3,}/\n\n/g' "$mdfile"

  $EDITOR_TO_RUN "$mdfile"
else
  echo "Failed to download URL - Check that it's correct" >&2
fi
