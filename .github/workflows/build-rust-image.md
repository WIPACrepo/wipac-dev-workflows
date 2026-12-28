# GHA Reusable Workflow: `build-rust-image.yml`

_Source: [WIPACrepo/wipac-dev-workflows/.github/workflows/build-rust-image.yml](https://github.com/WIPACrepo/wipac-dev-workflows/blob/main/.github/workflows/build-rust-image.yml)_

This GitHub Actions **reusable workflow** builds a container image for a Rust project that has no Dockerfile. It:

* Builds all binaries with the shared [rust.Dockerfile](../../dockerfiles/rust.Dockerfile), for x86, and for ARM unless turned off.
* If given a `version`, sets it in every `Cargo.toml` for the build, and publishes the image using [`image-publish.yml`](./image-publish.md), with the version as an extra tag.
* If not, only checks that the image builds.

The project must be at the root of the repo. The Rust version is taken from `rust-toolchain.toml`, else it is the one in the shared Dockerfile.

**The image:**

* contains the binaries in `/usr/local/bin`, on a [distroless](https://github.com/GoogleContainerTools/distroless) base: glibc, OpenSSL, CA certificates, and time zones, but no shell.
* runs as user 1000, not root.
* has no entrypoint, since a project can have several binaries. Name the one to run: `docker run <image> my-program --help`.

**If you need more**, such as extra files or setuid binaries, write your own Dockerfile and use [`image-publish.yml`](./image-publish.md) directly. The shared one is a good starting point. If you want the image on CVMFS, also use `image-publish.yml` directly, with `shared_dockerfile: rust`.

---

## Inputs

### Required

| Name | Description |
|------|-------------|
| `image-namespace` | The image's namespace or project path in the registry, e.g. `wipacrepo`. |
| `image-name` | The image's name (only the name: no registry, namespace, or tag). |

### Optional

| Name | Description |
|------|-------------|
| `image-registry` | The image's registry hostname.<br>Default: `ghcr.io`. |
| `version` | The version (`X.Y.Z`, no `v`) to build and publish.<br>HINT: Use `${{ needs.tag-and-release.outputs.version }}`.<br>Default: `""` (only check the build). |
| `build-arm` | Whether to also build for ARM.<br>Default: `true`. |
| `build-args` | Which packages, binaries, and features to build. These are arguments for cargo, not for docker.<br>Default: `"--workspace --bins"`. |
| `apt-packages` | Extra Debian packages needed for the build, separated by spaces. They are not in the final image.<br>Default: `""`. |
| `runtime-image` | The base of the final image. Must have the glibc of Debian 13 or newer, e.g. `debian:trixie-slim` to have a shell.<br>Default: distroless. |

---

## Secrets

| Name | When to Use |
|------|-------------|
| `registry_username` | if the registry is not `ghcr.io` |
| `registry_token` | if the registry is not `ghcr.io` |

Publishing to `ghcr.io` needs `permissions: packages: write`.

---

## Example Usage

```yaml
jobs:

  ...

  tag-and-release: # see tag-and-release.md
    ...

  image-publish:
    needs: [ tag-and-release ]
    if: needs.tag-and-release.outputs.version != ''
    uses: WIPACrepo/wipac-dev-workflows/.github/workflows/build-rust-image.yml@v...
    permissions: # for GITHUB_TOKEN
      packages: write
      contents: read
    with:
      image-namespace: wipacrepo
      image-name: my-image
      version: ${{ needs.tag-and-release.outputs.version }}
```

See [examples/rust](../../examples/rust/) for a complete setup.
