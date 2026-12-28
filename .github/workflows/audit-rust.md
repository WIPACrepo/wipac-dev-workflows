# GHA Reusable Workflow: `audit-rust.yml`

_Source: [WIPACrepo/wipac-dev-workflows/.github/workflows/audit-rust.yml](https://github.com/WIPACrepo/wipac-dev-workflows/blob/main/.github/workflows/audit-rust.yml)_

This GitHub Actions **reusable workflow** checks `Cargo.lock` against the [RustSec advisory database](https://rustsec.org/), using [`cargo deny`](https://embarkstudios.github.io/cargo-deny/). It fails on dependencies that have a known vulnerability or are unmaintained, and warns about yanked versions.

Run it on a schedule and when `Cargo.lock` changes, not on every push. Its result can change without a new commit, so it would block unrelated pull requests.

---

## Inputs and Secrets

None. To accept an advisory, add it to a `deny.toml` in the root of your repo, with the reason:

```toml
[advisories]
ignore = [
    { id = "RUSTSEC-0000-0000", reason = "we don't use the affected function" },
]
```

---

## Example Usage

See [examples/rust/audit.yaml](../../examples/rust/audit.yaml).
