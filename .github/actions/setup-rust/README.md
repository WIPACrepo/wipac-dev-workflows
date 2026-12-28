# GHA Composite Action: `setup-rust`

_Source: [WIPACrepo/wipac-dev-workflows/.github/actions/setup-rust/action.yml](https://github.com/WIPACrepo/wipac-dev-workflows/blob/main/.github/actions/setup-rust/action.yml)_

Prepares a job for Rust. Use it for jobs of your own, next to the reusable `*-rust.yml` workflows. It:

* Installs the Rust version in `rust-toolchain.toml`, else the latest stable, with clippy and rustfmt. Installs `rustup` first if needed, such as in a container (which must have `curl`).
* Caches dependencies and their build outputs, separately for each job.
* Optionally installs cargo tools, prebuilt where possible.

Run `actions/checkout` first.

## Inputs

| Name | Description |
|------|-------------|
| `tools` | Cargo tools to install, separated by commas or newlines ([list](https://github.com/taiki-e/install-action/blob/main/TOOLS.md)).<br>Default: `""`. |
| `components` | Rust components to install, separated by spaces.<br>Default: `"clippy rustfmt"`. |
| `cache-key` | Extra cache key, for jobs whose build outputs shouldn't be shared, such as in a container.<br>Default: `""`. |
| `cache` | Whether to use the cache.<br>Default: `"true"`. |

## Example Usage

```yaml
steps:
  - uses: actions/checkout@v7
  - uses: WIPACrepo/wipac-dev-workflows/.github/actions/setup-rust@v...
    with:
      tools: cargo-hack
  - run: cargo hack check --workspace --each-feature --no-dev-deps
```
