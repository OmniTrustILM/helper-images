ARG VERSION=1.38.0

FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine AS build

ARG VERSION
ARG TARGETARCH
# kubectl 1.38.0 is released with golang.org/x/net 0.63.0, which has the vulnerability CVE-2026-97044.
ARG X_NET_VERSION=0.64.0

RUN apk add --no-cache git
WORKDIR /src
RUN git clone --quiet --depth 1 --branch "v${VERSION}" https://github.com/kubernetes/kubernetes.git .
RUN go get "golang.org/x/net@v${X_NET_VERSION}" && go work vendor
RUN minor="${VERSION#*.}" && flags="-s -w" && \
    for package in k8s.io/component-base/version k8s.io/client-go/pkg/version; do \
      flags="${flags} \
        -X ${package}.gitVersion=v${VERSION} \
        -X ${package}.gitCommit=$(git rev-parse HEAD) \
        -X ${package}.gitTreeState=dirty \
        -X ${package}.gitMajor=${VERSION%%.*} \
        -X ${package}.gitMinor=${minor%%.*} \
        -X ${package}.buildDate=$(git log -1 --format=%cd --date=format:%Y-%m-%dT%H:%M:%SZ)"; \
    done && \
    CGO_ENABLED=0 GOOS=linux GOARCH="${TARGETARCH}" go build -trimpath -ldflags "${flags}" -o /kubectl ./cmd/kubectl

FROM alpine/kubectl:${VERSION}

LABEL org.opencontainers.image.authors="ILM <ilm@omnitrust.com>" \
      org.opencontainers.image.title="ILM kubectl" \
      org.opencontainers.image.description="kubectl image for ILM with bash, curl, jq and openssl" \
      org.opencontainers.image.source="https://github.com/OmniTrustILM/helper-images"

# The workflows pass a new value in every run, so the upgrade below never comes from the build cache.
ARG PACKAGES_REFRESHED

USER root
RUN apk upgrade --no-cache && apk add --no-cache bash curl jq openssl
COPY --from=build /kubectl /usr/local/bin/kubectl
ENTRYPOINT ["kubectl"]
USER 1001
