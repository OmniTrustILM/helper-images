# helper-images

> This repository is part of the open source project ILM. You can find more information about the project at the [ILM](https://github.com/OmniTrustILM/ilm) repository, including the contribution guide.

This repository holds the Dockerfiles of small third-party images that the ILM charts and the ILM operator use beside the images of the platform.

| Image | Upstream image | Changes | Used for |
|---|---|---|---|
| `hub.omnitrustregistry.com/ilm/curl` | [`curlimages/curl`](https://hub.docker.com/r/curlimages/curl) | operating system packages upgraded | test pods of the charts |
| `hub.omnitrustregistry.com/ilm/kubectl` | [`alpine/kubectl`](https://hub.docker.com/r/alpine/kubectl) | operating system packages upgraded; `bash`, `curl`, `jq` and `openssl` added; `kubectl` built from the Kubernetes source with a fixed Go module | jobs and init containers that call the Kubernetes API |
| `hub.omnitrustregistry.com/ilm/opa` | [`openpolicyagent/opa`](https://hub.docker.com/r/openpolicyagent/opa) | none | policy decisions of the platform |

The images are published for `linux/amd64` and `linux/arm64` and signed with cosign.

## Tags

| Image tag | Published by | Content |
|---|---|---|
| `<upstream version>` | repository tag `<image>-<upstream version>` | the first build of an upstream version |
| `<upstream version>-N` | repository tag `<image>-<upstream version>-N` | a later build of the same upstream version, for example for fixed packages |
| `X.Y`, `X` | repository tag `<image>-X.Y.Z` | the first build of the newest upstream version; a later build does not move them |
| `latest` | repository tag | the newest release |
| `develop-latest`, `develop-<commit>` | push to `main` | a development build |

## Build and test

```bash
docker build -f curl/Dockerfile .
```

The tests cover the script that reads the release tag:

```bash
tests/select_images_test.sh
```

## Release

1. Merge the change to `main`. A new upstream version is set in `ARG VERSION` of the Dockerfile.
2. Tag the merged commit with the image and the version, for example `curl-8.24.0-1`. The tag run publishes and signs only this image. It stops when the version does not match the Dockerfile, when the image tag exists, or when the image has a critical or high vulnerability that has a fix.
3. Set the new tag in the charts that use the image.

When a tag run fails after the image was published, use `Re-run failed jobs` within one day. A run of all jobs stops because the image tag exists. Later, or when a newer version of the image is already released, release the next version instead, because a re-run moves `latest` back.

## License

[Apache License 2.0](LICENSE.md)
