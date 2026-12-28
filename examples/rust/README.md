# Example setup for a Rust repo

Copy these files, then replace each `@v...` with the latest release of this repo:

| File | Copy to | Purpose |
|------|---------|---------|
| [ci.yaml](./ci.yaml) | `.github/workflows/ci.yaml` | Lint, test, release, and build |
| [audit.yaml](./audit.yaml) | `.github/workflows/audit.yaml` | Weekly check for security advisories |
| [dependabot.yml](./dependabot.yml) | `.github/dependabot.yml` | Pull requests for new crates, Rust versions, images, and actions |
| [rust-toolchain.toml](./rust-toolchain.toml) | `rust-toolchain.toml` | The Rust version, for CI and local use |

## Build types

Most projects need only one. The example uses the first. To use another, change `uses` in both the `build-check` and `build-release` jobs of `ci.yaml`:

| You want | Workflow | Other changes |
|----------|----------|---------------|
| Binaries for EL9 and later | [build-rust.yml](../../.github/workflows/build-rust.md) | |
| RPMs | [build-rust.yml](../../.github/workflows/build-rust.md) | In both jobs, set `build-rpm: true` |
| Binaries for any Linux | [build-rust-static.yml](../../.github/workflows/build-rust-static.md) | Remove `build-rpm`, and in `build-check` the then empty `with:` |
| A container image, without a Dockerfile | [build-rust-image.yml](../../.github/workflows/build-rust-image.md) | Remove `build-rpm`. In both jobs, set `image-namespace` and `image-name`. In `build-release`, change the permissions to `contents: read` and `packages: write` |
| A container image, from your Dockerfile | [image-publish.yml](../../.github/workflows/image-publish.md) | See its documentation. Pass the version as `extra_build_tag` and in `build_args` |

## Notes

* Commit your `Cargo.lock`: the workflows build exactly the versions in it.
* If you have a Dockerfile, use the same Rust version there as in `rust-toolchain.toml`. Otherwise, `rustup` downloads the other version during the image build.
* Nothing merges automatically. A person reviews every Dependabot pull request.
