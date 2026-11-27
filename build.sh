#!/bin/sh
set -eu

pagesdir='pages'
postsdir='posts'
staticdir='static'
includedir='include'
outdir='public'

govanity='govanity.json'
redirects='_redirects'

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
  outfile="$outdir/${infile%.md}.html"
  pandoc "$infile" \
    --output "$outfile" \
    --standalone \
    --css "/$css" \
    --include-in-header "$inheader" \
    --include-before-body "$beforebody" \
    --include-after-body "$afterbody"
}

gomodules() {
  jq --raw-output '.[] | "\(.module) \(.vcs) \(.repository) \(.dirpath) \(.filepath)"' <"$govanity" |
    while read -r module vcs repository dirpath filepath; do
      modulename="${repository##*/}"
      outfile="$outdir/$modulename.html"
      cat >"$outfile" <<EOF
<!doctype html>
<html>
  <head>
    <meta name="go-import" content="$module $vcs $repository" />
    <meta name="go-source" content="$module $repository $repository$dirpath{/dir} $repository$filepath{/dir}/{file}#L{line}" />

    <meta http-equiv="content-type" content="text/html; charset=utf-8" />
    <meta http-equiv="refresh" content="0; url=$repository" />
  </head>
</html>
EOF

      printf '/%s/* /%s 200\n' "$modulename" "$modulename" >>"$outdir/$redirects"
    done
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

gomodules

finish
