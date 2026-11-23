# Codcel CLI image: ghcr.io/codcel-io/codcel
#
# Built from the published, checksummed release binaries:
#   docker buildx build --platform linux/amd64,linux/arm64 \
#     --build-arg VERSION=0.2.0 \
#     -t ghcr.io/codcel-io/codcel:0.2.0 -t ghcr.io/codcel-io/codcel:latest --push .
#
# Usage:
#   docker run --rm -u "$(id -u):$(id -g)" -v "$PWD:/work" -e CODCEL_TOKEN \
#     ghcr.io/codcel-io/codcel generate model.xlsx --targets python
FROM debian:bookworm-slim AS download
ARG VERSION
ARG TARGETARCH
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl \
 && rm -rf /var/lib/apt/lists/*
RUN set -eu; \
    test -n "${VERSION}" || { echo "--build-arg VERSION is required" >&2; exit 1; }; \
    case "${TARGETARCH}" in \
      amd64) target=x86_64-unknown-linux-musl ;; \
      arm64) target=aarch64-unknown-linux-musl ;; \
      *) echo "unsupported architecture ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    base="https://github.com/codcel-io/codcel-cli/releases/download/v${VERSION}"; \
    archive="codcel-${VERSION}-${target}.tar.gz"; \
    cd /tmp; \
    curl -fsSLO "${base}/${archive}"; \
    curl -fsSLO "${base}/SHA256SUMS"; \
    grep " ${archive}\$" SHA256SUMS | sha256sum -c -; \
    tar -xzf "${archive}"; \
    install -m 0755 codcel /usr/local/bin/codcel

FROM debian:bookworm-slim
ARG VERSION
LABEL org.opencontainers.image.title="codcel" \
      org.opencontainers.image.description="Transpile Excel workbooks into production-ready source code" \
      org.opencontainers.image.url="https://codcel.io" \
      org.opencontainers.image.documentation="https://docs.codcel.io/cli/" \
      org.opencontainers.image.source="https://github.com/codcel-io/codcel-cli" \
      org.opencontainers.image.version="${VERSION}"
# ca-certificates: HTTPS to the Codcel API is verified against the system trust store.
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates \
 && rm -rf /var/lib/apt/lists/*
COPY --from=download /usr/local/bin/codcel /usr/local/bin/codcel
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
# CI systems commonly run jobs as an arbitrary user; give it a writable HOME.
ENV HOME=/tmp
WORKDIR /work
ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["--help"]
