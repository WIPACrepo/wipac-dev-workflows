# Example setup for a Rust repo

Copy these files, then replace each `@v...` with the latest release of this repo:

| File | Copy to | Purpose |
|------|---------|---------|
| [ci.yaml](./ci.yaml) | `.github/workflows/ci.yaml` | Lint, test, release, and build |
| [audit.yaml](./audit.yaml) | `.github/workflows/audit.yaml` | Weekly check for security advisories |
| [dependabot.yml](./dependabot.yml) | `.github/dependabot.yml` | Pull requests for new crates, Rust versions, images, and actions |
| [rust-toolchain.toml](./rust-toolchain.toml) | `rust-toolchain.toml` | The Rust version, for CI and local use |

* Commit your `Cargo.lock`: the workflows build exactly the versions in it.
* If you have a Dockerfile, use the same Rust version there as in `rust-toolchain.toml`. Otherwise, `rustup` downloads the other version during the image build.
* Nothing merges automatically. A person reviews every Dependabot pull request.
