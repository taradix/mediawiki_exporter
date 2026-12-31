FROM golang:1.27-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS builder

WORKDIR /src

COPY go.* ./
RUN go mod download
COPY . ./

# Build static binary with certificates support
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build \
    -ldflags='-w -s -extldflags "-static"' \
    -a -installsuffix cgo \
    -o /bin/mediawiki_exporter

FROM alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e
# Links the ghcr package to the repository.
LABEL org.opencontainers.image.source=https://github.com/taradix/mediawiki_exporter

RUN apk upgrade --no-cache && apk --no-cache add ca-certificates

COPY --from=builder /bin/mediawiki_exporter /bin/

EXPOSE 8000

CMD ["/bin/mediawiki_exporter"]
