#!/bin/sh
# Build <CORPUS>/vertical/source (read by the registry, not tracked by git) from the
# per-conversation files in <CORPUS>/vertical/conversations/.
#
# Usage: ./build-sources.sh [CORPUS ...]     (default: every corpus)
# Run it after every clone or pull, before compiling the corpora.
set -eu
export LC_ALL=C          # same file order on every machine
cd "$(dirname "$0")"

[ "$#" -gt 0 ] || set -- $(ls registry)

for corpus in "$@"; do
    dir="$corpus/vertical/conversations"
    set -- "$dir"/*.vert
    if [ ! -f "$1" ]; then
        echo "$corpus: no .vert files in $dir" >&2
        exit 1
    fi
    # a Git LFS pointer left in place of the content would end up inside the corpus
    if grep -q '^version https://git-lfs' "$@"; then
        echo "$corpus: Git LFS files not downloaded, run 'git lfs pull'" >&2
        exit 1
    fi
    cat "$@" > "$corpus/vertical/source.tmp"
    mv "$corpus/vertical/source.tmp" "$corpus/vertical/source"
    echo "$corpus: $# conversations -> $corpus/vertical/source"
done
