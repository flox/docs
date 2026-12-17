#!/usr/bin/env bash
# check-embeds.sh: fail when a page embeds an iframe from another site
#
# An iframe from another site loads as soon as the page opens, so that site
# receives every visitor's IP address before the visitor has chosen anything in
# the cookie banner. Embed a YouTube video with the `YouTubeVideo` component in
# snippets/youtube-video.jsx, which loads the player only once the visitor has
# agreed to it.
#
# The script also fails when a `YouTubeVideo` poster is an address on another
# site, such as a YouTube thumbnail, because the image would load as soon as the
# page opens.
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
    BEGIN {
      external = "[ \t]src[ \t]*=[ \t]*[\"" q "](https?:)?//"
      external_poster = "[ \t]poster[ \t]*=[ \t]*[\"" q "](https?:)?//"
    }
    /^[ \t]*(```|~~~)/ { fence = !fence; next }
    fence { next }
    { text = text $0 " " }
    END {
      found = 0
      rest = text
      while (match(rest, /<iframe[^>]*>/)) {
        tag = substr(rest, RSTART, RLENGTH)
        if (tag ~ external) {
          gsub(/[ \t]+/, " ", tag)
          print file ": iframe from another site: " tag
          found = 1
        }
        rest = substr(rest, RSTART + RLENGTH)
      }
      rest = text
      while (match(rest, /<YouTubeVideo[^>]*>/)) {
        tag = substr(rest, RSTART, RLENGTH)
        if (tag ~ external_poster) {
          gsub(/[ \t]+/, " ", tag)
          print file ": poster from another site: " tag
          found = 1
        }
        rest = substr(rest, RSTART + RLENGTH)
      }
      exit found
    }' "$file" || status=1
done

if [ "$status" -ne 0 ]; then
  echo "::error::Embed YouTube videos with the YouTubeVideo component in snippets/youtube-video.jsx, not a raw iframe, and take any poster from images/ in this repository."
fi
exit "$status"
