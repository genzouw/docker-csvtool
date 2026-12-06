FROM debian:13-slim AS builder

RUN apt-get update \
  && apt-get -y install \
    --no-install-recommends \
    csvtool \
  && apt-get clean \
  && rm -rf /var/cache/apt/archives/* /var/lib/apt/lists/*

# csvtool が動的リンクするのは libc / libm のみ。Snyk は最終ステージの FROM だけを解析するため、
# OS パッケージをほとんど持たない distroless に csvtool 本体だけを載せて検出対象を最小化する
# ダイジェスト固定は Renovate（.github/renovate.json の pinDigests）が更新 PR で追従する
FROM gcr.io/distroless/base-debian13@sha256:c2a088eab6618548f6f9077d9db72fe5a8ddc4829e20c7d4a93d1e1bd3105cec

LABEL maintainer="genzouw <genzouw@gmail.com>"

COPY --from=builder /usr/bin/csvtool /usr/bin/csvtool

ENTRYPOINT ["/usr/bin/csvtool"]
