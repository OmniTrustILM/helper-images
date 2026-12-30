#!/usr/bin/env bash
# Prints the images to publish and, for a tag <image>-<version>, the version, as workflow outputs.
set -euo pipefail

registry=hub.omnitrustregistry.com/ilm

fail() {
  echo "::error::$1" >&2
  exit 1
}

if [[ "$GITHUB_REF_TYPE" != tag ]]; then
  echo 'images=["curl","kubectl","opa"]'
  echo 'version='
  exit 0
fi

image="${GITHUB_REF_NAME%%-*}"
version="${GITHUB_REF_NAME#*-}"
case "$image" in
  curl | kubectl | opa) ;;
  *) fail "Tag '$GITHUB_REF_NAME' must start with 'curl-', 'kubectl-' or 'opa-'" ;;
esac

upstream=$(sed -n 's/^ARG VERSION=//p' "$image/Dockerfile")
counter="${version#"$upstream"}"
[[ "$version" == "$upstream"* && "$counter" =~ ^(-[1-9][0-9]*)?$ ]] \
  || fail "Tag '$GITHUB_REF_NAME' must be '$image-$upstream' or '$image-$upstream-N'"

if output=$(docker buildx imagetools inspect "$registry/$image:$version" 2>&1); then
  fail "The image $registry/$image:$version exists; use the next counter"
elif [[ "$output" != *"$registry/$image:$version: not found"* ]]; then
  fail "Cannot check whether $registry/$image:$version exists: $output"
fi

echo "images=[\"$image\"]"
echo "version=$version"
