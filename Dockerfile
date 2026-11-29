FROM alpine:3.24 AS builder

RUN apk add --no-cache curl jq

RUN curl -fL "https://github.com/google/osv-scanner/releases/latest/download/osv-scanner_linux_amd64" -o /osv-scanner && \
    chmod +x /osv-scanner

RUN DB_DIR="/osv-db/osv-scanner" && \
    for eco in "PyPI" "Maven" "Go" "npm" "Debian" "Alpine" "Red Hat"; do \
        ENCODED_ECO=$(printf '%s' "$eco" | sed 's/ /%20/g'); \
        mkdir -p "${DB_DIR}/${eco}"; \
        curl -fL "https://osv-vulnerabilities.storage.googleapis.com/${ENCODED_ECO}/all.zip" -o "${DB_DIR}/${eco}/all.zip"; \
    done

FROM cgr.dev/chainguard/static:latest

COPY --from=builder /osv-scanner /usr/local/bin/osv-scanner
COPY --from=builder /osv-db /var/cache/osv-db

ENV OSV_SCANNER_LOCAL_DB_CACHE_DIRECTORY=/var/cache/osv-db

WORKDIR /src

ENTRYPOINT ["/usr/local/bin/osv-scanner"]
CMD ["--help"]
