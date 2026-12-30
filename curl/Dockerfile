ARG VERSION=8.24.0

FROM curlimages/curl:${VERSION}

LABEL org.opencontainers.image.authors="ILM <ilm@omnitrust.com>" \
      org.opencontainers.image.title="ILM curl" \
      org.opencontainers.image.description="curl image for ILM with current operating system packages" \
      org.opencontainers.image.source="https://github.com/OmniTrustILM/helper-images"

# The workflows pass a new value in every run, so the upgrade below never comes from the build cache.
ARG PACKAGES_REFRESHED

USER root
RUN apk upgrade --no-cache
USER 100
