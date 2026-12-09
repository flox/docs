#!/usr/bin/env bash
# check-embeds.sh: fail when a page embeds an iframe from another site
#
# An iframe from another site loads as soon as the page opens, so that site
# receives every visitor's IP address before the visitor has chosen anything in
# the cookie banner. Embed a YouTube video with the `YouTubeVideo` component in
# snippets/youtube-video.jsx, which loads the player only once the visitor has
# agreed to it.
#
# Iframes inside fenced code blocks are examples, not embeds, and are skipped.
# Only a src written as a quoted address is matched, so a component that sets
# its iframe's src in braces (src={...}) passes.
#
# Usage:
#   ./scripts/check-embeds.sh [file.mdx ...]   # defaults to every tracked .mdx file

set -euo pipefail

docs_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [ "$#" -gt 0 ]; then
  files=("$@")
else
  files=()
  while IFS= read -r -d '' f; do files+=("$docs_root/$f"); done \
    < <(git -C "$docs_root" ls-files -z '*.mdx')
fi

status=0
for file in "${files[@]}"; do
  awk -v file="${file#"$docs_root"/}" -v q="'" '
    BEGIN { external = "[ \t]src[ \t]*=[ \t]*[\"" q "](https?:)?//" }
    /^[ \t]*(```|~~~)/ { fence = !fence; next }
    fence { next }
    { text = text $0 " " }
    END {
      found = 0
      while (match(text, /<iframe[^>]*>/)) {
        tag = substr(text, RSTART, RLENGTH)
        if (tag ~ external) {
          gsub(/[ \t]+/, " ", tag)
          print file ": iframe from another site: " tag
          found = 1
        }
        text = substr(text, RSTART + RLENGTH)
      }
      exit found
    }' "$file" || status=1
done

if [ "$status" -ne 0 ]; then
  echo "::error::Embed YouTube videos with the YouTubeVideo component in snippets/youtube-video.jsx, not a raw iframe."
fi
exit "$status"
