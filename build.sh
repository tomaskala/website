#!/bin/sh
set -eu

pagesdir='pages'
postsdir='posts'
staticdir='static'
includedir='include'
outdir='public'

index="$pagesdir/index.md"
posts="$pagesdir/posts.md"
about="$pagesdir/about.md"
reading="$pagesdir/reading.md"

inheader="$includedir/inheader.html"
beforebody="$includedir/beforebody.html"
afterbody="$includedir/afterbody.html"
css="$staticdir/style.css"

prepare() {
  rm --recursive --force "$outdir"
  mkdir "$outdir"
}

build() {
  infile="$1"
  outfile="${infile%.md}.html"
  pandoc "$infile" \
    --output "$outdir/$outfile" \
    --standalone \
    --css "/$css" \
    --include-in-header "$inheader" \
    --include-before-body "$beforebody" \
    --include-after-body "$afterbody"
}

finish() {
  cp --recursive "$staticdir" "$outdir"
  mv "$outdir/$pagesdir"/* "$outdir"
  rmdir "$outdir/$pagesdir"
}

prepare

for f in "$postsdir"/*.md; do
  build "$f"
done

build "$index"
build "$posts"
build "$about"
build "$reading"

finish
