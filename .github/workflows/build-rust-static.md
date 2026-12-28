# GHA Reusable Workflow: `build-rust-static.yml`

_Source: [WIPACrepo/wipac-dev-workflows/.github/workflows/build-rust-static.yml](https://github.com/WIPACrepo/wipac-dev-workflows/blob/main/.github/workflows/build-rust-static.yml)_

This GitHub Actions **reusable workflow** builds static binaries, using [musl](https://musl.libc.org/) instead of glibc. They run on any Linux system of the same architecture, whatever its age or distribution. It:

* Builds on x86, and on ARM unless turned off.
* Fails if a binary turns out not to be static.
* If given a `version`, sets it in every `Cargo.toml` for the build (nothing is committed), and attaches the files to the GitHub release `v<version>`.
* If not, only checks that everything builds. The files are kept as artifacts of the run.

The project must be at the root of the repo. The Rust version is chosen as in [`lint-rust.yml`](./lint-rust.md).

**Files:** `<repo>-<version>-<arch>-static.tar.gz` with all binaries, and `SHA256SUMS-static` (releases only).

## Will it work for my project?

* **C libraries** from system packages can't be linked. Most often this is OpenSSL: use `rustls`, or turn on the `vendored` feature of the `openssl` crate. Crates that include their own C code usually work. C++ code doesn't.
* **Memory allocation** is slower in musl, most of all with many threads. If that matters, set another global allocator, such as `mimalloc`.

Otherwise, see [`build-rust.yml`](./build-rust.md).

---

## Inputs

### Optional

| Name | Description |
|------|-------------|
| `version` | The version (`X.Y.Z`, no `v`) to build and attach to its GitHub release, which must already exist.<br>HINT: Use `${{ needs.tag-and-release.outputs.version }}`.<br>Default: `""` (only check the build). |
| `build-arm` | Whether to also build for ARM.<br>Default: `true`. |
| `build-args` | Which packages, binaries, and features to build.<br>Default: `"--workspace --bins"`. |
| `apt-packages` | Extra build tools to install, separated by spaces (e.g. `protobuf-compiler`).<br>Default: `""`. |

---

## Secrets

None. Releasing needs `permissions: contents: write`.

---

## Example Usage

```yaml
jobs:

  ...

  tag-and-release: # see tag-and-release.md
    ...

  build-release:
    needs: [ tag-and-release ]
    if: needs.tag-and-release.outputs.version != ''
    uses: WIPACrepo/wipac-dev-workflows/.github/workflows/build-rust-static.yml@v...
    permissions: # for GITHUB_TOKEN
      contents: write  # to attach files to the release
    with:
      version: ${{ needs.tag-and-release.outputs.version }}
```

See [examples/rust](../../examples/rust/) for a complete setup, and [build-rust.md](./build-rust.md#why-build-after-the-release) for why the build comes after the release.
