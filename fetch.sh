#!/usr/bin/env bash
# fetch.sh <repository> <commit> <directory>
set -euo pipefail

git init -q "$3"
cd "$3"
git fetch -q --depth 1 "$1" "$2"
git -c advice.detachedHead=false checkout -q FETCH_HEAD
[[ $(git rev-parse HEAD) == "$2" ]]
