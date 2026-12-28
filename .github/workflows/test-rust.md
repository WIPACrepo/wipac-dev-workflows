# GHA Reusable Workflow: `test-rust.yml`

_Source: [WIPACrepo/wipac-dev-workflows/.github/workflows/test-rust.yml](https://github.com/WIPACrepo/wipac-dev-workflows/blob/main/.github/workflows/test-rust.yml)_

This GitHub Actions **reusable workflow** tests a Rust project. It:

* Runs the tests once, with coverage, using [`cargo llvm-cov`](https://github.com/taiki-e/cargo-llvm-cov).
* Shows the coverage in the run's summary, and optionally requires a minimum.
* Runs the doctests.
* Optionally provides a MongoDB server.

The project must be at the root of the repo. The Rust version is chosen as in [`lint-rust.yml`](./lint-rust.md).

If your tests need more than this, such as other services or secrets, write your own job with the [`setup-rust`](../actions/setup-rust/README.md) action.

---

## Inputs

### Optional

| Name | Description |
|------|-------------|
| `test-args` | Which packages and features to test. Used for both the tests and the doctests, so don't select targets here (e.g. `--lib`).<br>Default: `"--workspace --all-features"`. |
| `min-coverage` | Fail if line coverage is below this percentage.<br>Default: `0` (only report it). |
| `doctests` | Whether to run doctests. They need a second build, so turn this off to save time if you have none. They don't count towards coverage.<br>Default: `true`. |
| `mongodb-image` | If set (e.g. `mongo:8.0`), run this image on `localhost:27017` during the tests.<br>Default: `""`. |
| `env` | Newline-separated `KEY=VALUE` environment variables for the tests. Values are used as written, without quotes. Not for secrets.<br>Needed because a caller's own `env` is not passed on to reusable workflows.<br>Default: `""`. |

_Note: `cargo tarpaulin` measures coverage differently. If you are moving from it, check your new percentage before setting `min-coverage`._

---

## Secrets

None.

---

## Example Usage

```yaml
jobs:

  test-rust:
    uses: WIPACrepo/wipac-dev-workflows/.github/workflows/test-rust.yml@v...
    with:
      min-coverage: 20
      mongodb-image: mongo:8.0
      env: |
        CI_TESTING=1
```

See [examples/rust](../../examples/rust/) for a complete setup.
