#!/usr/bin/env bash
#
# ビルドしたイメージで README の使用例を実行し、出力を確かめる。
# .github/workflows/docker-image.yml から実行する。
#
# 使い方:
#   bash tests/smoke.sh <イメージ名>

set -euo pipefail

IMAGE="${1:?イメージ名を指定してください}"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
# mktemp の既定は所有者しか読めない。イメージの実行ユーザーが変わっても読めるようにする。
chmod 755 "$work"

seq 1 10 | xargs -n 3 echo | sed 's/ /,/g' >"$work/test.csv"
# ファイルの権限は umask で決まるため、ディレクトリと同じく明示する。
chmod 644 "$work/test.csv"

# README の例と同じ引数で実行する。変換に通信は要らないため --network none を足す。
expected=$'1,4,7,10\n2,5,8\n3,6,9'
actual="$(docker run --rm --network none -v "$work:/workdir" --workdir /workdir "$IMAGE" transpose ./test.csv)"
if [ "$actual" != "$expected" ]; then
  printf '出力が期待値と違います\n--- 期待値\n%s\n--- 実際\n%s\n' "$expected" "$actual" >&2
  exit 1
fi
echo "ok - transpose"
