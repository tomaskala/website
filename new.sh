#!/bin/sh
set -eu

postsdir='posts'
lang='en'

die() {
  printf '%s\n' "$1"
  exit 1
}

if [ "$#" -ne 1 ]; then
  die 'Provide a post title'
fi

title="$1"
filename=$(printf '%s.md' "$title" |
  tr 'A-Z ' 'a-z\-' |
  tr --delete --complement 'a-z0-9\-.')

if [ -e "$postsdir/$filename" ]; then
  die 'A post with this filename already exists'
fi

date=$(date '+%Y-%m-%d')

printf -- '---\ntitle: "%s"\ndate: "%s"\nlang: "%s"\n---\n' \
  "$title" \
  "$date" \
  "$lang" \
  >>"$postsdir/$filename"
