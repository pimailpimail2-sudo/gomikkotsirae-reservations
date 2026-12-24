#!/usr/bin/env bash
# data/reservations.json 등을 커밋한 뒤 실행하면 main과 gh-pages를 함께 푸시합니다.
set -e
cd "$(dirname "$0")"
git push origin main
git branch -f gh-pages main
git push -f origin gh-pages
echo "pushed: main + gh-pages"
