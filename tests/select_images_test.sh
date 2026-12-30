#!/usr/bin/env bash
# Tests .github/scripts/select-images.sh against Dockerfiles and a registry that exist only here.
set -euo pipefail

script="$(cd "$(dirname "$0")/.." && pwd)/.github/scripts/select-images.sh"
work=$(mktemp -d)
trap 'rm -rf "${work:?}"' EXIT
cd "$work"

mkdir curl kubectl opa bin
echo 'ARG VERSION=8.24.0' > curl/Dockerfile
echo 'ARG VERSION=1.38.0' > kubectl/Dockerfile
echo 'ARG VERSION=1.23.3-static' > opa/Dockerfile
cat > bin/docker <<'EOF'
#!/usr/bin/env bash
case "${*: -1}" in
  */curl:8.24.0) echo "Name: $4" ;;
  */curl:8.24.0-9) echo "ERROR: connection refused"; exit 1 ;;
  */curl:8.24.0-8) echo "ERROR: docker-credential-helper: executable file not found"; exit 1 ;;
  *) echo "ERROR: ${*: -1}: not found"; exit 1 ;;
esac
EOF
chmod +x bin/docker
export PATH="$work/bin:$PATH"

failed=0

expect() {
  local type=$1 name=$2 want_status=$3 want_text=$4 output status=0
  output=$(GITHUB_REF_TYPE="$type" GITHUB_REF_NAME="$name" "$script" 2>&1) || status=$?
  if [[ "$status" == "$want_status" && "$output" == *"$want_text"* ]]; then
    echo "ok: $type $name"
  else
    echo "FAILED: $type $name: status $status, output: $output"
    failed=1
  fi
}

expect branch main 0 'images=["curl","kubectl","opa"]'
expect tag curl-8.24.0-1 0 $'images=["curl"]\nversion=8.24.0-1'
expect tag kubectl-1.38.0 0 $'images=["kubectl"]\nversion=1.38.0'
expect tag opa-1.23.3-static-1 0 $'images=["opa"]\nversion=1.23.3-static-1'
expect tag curl-8.24.0 1 'exists'
expect tag curl-8.24.0-9 1 'Cannot check'
expect tag curl-8.24.0-8 1 'Cannot check'
expect tag curl-8.25.0 1 'must be'
expect tag curl-8.24.01 1 'must be'
expect tag curl-8.24.0-0 1 'must be'
expect tag curl-8.24.0-develop 1 'must be'
expect tag kong-3.9.5 1 'must start with'
expect tag 8.24.0 1 'must start with'

exit "$failed"
