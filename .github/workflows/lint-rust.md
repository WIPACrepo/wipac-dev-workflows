# GHA Reusable Workflow: `lint-rust.yml`

_Source: [WIPACrepo/wipac-dev-workflows/.github/workflows/lint-rust.yml](https://github.com/WIPACrepo/wipac-dev-workflows/blob/main/.github/workflows/lint-rust.yml)_

This GitHub Actions **reusable workflow** lints a Rust project. All checks run, even if an earlier one fails:

| Check | Fails if |
|-------|----------|
| `cargo fmt` | code is not formatted (respects `rustfmt.toml`) |
| `cargo machete` | a `Cargo.toml` lists a dependency that is not used |
| `cargo clippy --locked` | there is any warning, or `Cargo.lock` is out of date |
| `cargo doc` | there is any documentation warning, such as a broken link |

The project must be at the root of the repo.

**Rust version:** taken from `rust-toolchain.toml` ([example](../../examples/rust/rust-toolchain.toml)), else the latest stable. Pinning is recommended: each Rust release adds clippy lints, which otherwise fail unrelated pull requests. Dependabot can open a PR for each new version ([example](../../examples/rust/dependabot.yml)).

---

## Inputs

### Optional

| Name | Description |
|------|-------------|
| `clippy-args` | Which packages, targets, and features clippy checks. Override if, for example, your features are mutually exclusive.<br>Default: `"--workspace --all-targets --all-features"`. |

To allow specific lints, use [`[workspace.lints]`](https://doc.rust-lang.org/cargo/reference/workspaces.html#the-lints-table) in `Cargo.toml`, so that local runs match. For false positives from `cargo machete`, use `[package.metadata.cargo-machete]`.

---

## Secrets

None.

---

## Example Usage

```yaml
jobs:

  lint-rust:
    uses: WIPACrepo/wipac-dev-workflows/.github/workflows/lint-rust.yml@v...
```

See [examples/rust](../../examples/rust/) for a complete setup.
