# wipac-dev-workflows
Common Reusable GitHub Actions Workflows

## Available workflows

All workflows exist in [.github/workflows](.github/workflows/)

* `lint-python.yml`: Somewhat opinionated python linting, though you're able to customize it in your `pyproject.toml`.
* `tag-and-release.yml`: Use for creating releases on commits to your main branch.
* `image-publish.yml`: Use for publishing containers. Automatically builds x86 and arm variants, and can push to CVMFS.

For Rust (see [examples/rust](examples/rust/) for a complete setup):

* `lint-rust.yml`: Formatting, clippy, unused dependencies, and documentation warnings.
* `test-rust.yml`: Tests with coverage, optionally with a MongoDB server.
* `build-rust.yml`: Release binaries and optional RPMs for EL9 and later, on x86 and ARM.
* `build-rust-static.yml`: Static release binaries, which run on any Linux.
* `build-rust-image.yml`: Container image, for projects without their own Dockerfile.
* `audit-rust.yml`: Check dependencies for security advisories.
* [`setup-rust`](.github/actions/setup-rust/): An action, not a workflow. Sets up Rust and caching for jobs of your own.

See markdown files next to the yaml for examples and full details.

## Background details.

See https://docs.github.com/en/actions/sharing-automations/reusing-workflows#calling-a-reusable-workflow
