# GHA Reusable Workflow: `build-rust.yml`

_Source: [WIPACrepo/wipac-dev-workflows/.github/workflows/build-rust.yml](https://github.com/WIPACrepo/wipac-dev-workflows/blob/main/.github/workflows/build-rust.yml)_

This GitHub Actions **reusable workflow** builds a Rust project's release binaries, and optionally RPMs. It:

* Builds on x86, and on ARM unless turned off.
* Builds inside AlmaLinux 9, so the binaries run on EL9 and later (and other systems with glibc 2.34 or newer).
* If given a `version`, sets it in every `Cargo.toml` for the build (nothing is committed), and attaches the files to the GitHub release `v<version>`.
* If not, only checks that everything builds. The files are kept as artifacts of the run.

For binaries that run on any Linux, see [`build-rust-static.yml`](./build-rust-static.md). For a container image, see [`build-rust-image.yml`](./build-rust-image.md).

The project must be at the root of the repo. The Rust version is chosen as in [`lint-rust.yml`](./lint-rust.md).

**Files:**

* `<repo>-<version>-<arch>.tar.gz`: all binaries
* `<package>-<version>-1.<arch>.rpm`: one per package with RPM metadata, if `build-rpm` is on. RPMs are not signed.
* `SHA256SUMS` (releases only)

If any build fails, the workflow fails and no files are attached to the release. If your project can't be built for ARM, set `build-arm: false`.

---

## Inputs

### Optional

| Name | Description |
|------|-------------|
| `version` | The version (`X.Y.Z`, no `v`) to build and attach to its GitHub release, which must already exist.<br>HINT: Use `${{ needs.tag-and-release.outputs.version }}`.<br>Default: `""` (only check the build). |
| `build-rpm` | Whether to also build RPMs, see below.<br>Default: `false`. |
| `build-arm` | Whether to also build for ARM.<br>Default: `true`. |
| `build-args` | Which packages, binaries, and features to build.<br>Default: `"--workspace --bins"`. |
| `dnf-packages` | Extra system packages needed for the build, separated by spaces.<br>Default: `""`. |

---

## Secrets

None. Releasing needs `permissions: contents: write`.

---

## RPMs

Add this to the `Cargo.toml` of each package that should become an RPM. Always write `target/release/` for binaries. The package also needs a `license` and a `description`.

```toml
[package.metadata.generate-rpm]
assets = [
    { source = "target/release/my-program", dest = "/usr/bin/my-program", mode = "755" },
    { source = "my-program.service", dest = "/usr/lib/systemd/system/my-program.service", mode = "644" },
]
```

Required system libraries are detected automatically. See [`cargo-generate-rpm`](https://github.com/cat-in-136/cargo-generate-rpm) for all options.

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
    uses: WIPACrepo/wipac-dev-workflows/.github/workflows/build-rust.yml@v...
    permissions: # for GITHUB_TOKEN
      contents: write  # to attach files to the release
    with:
      version: ${{ needs.tag-and-release.outputs.version }}
      build-rpm: true
```

See [examples/rust](../../examples/rust/) for a complete setup.

### Why build after the release?

The version is only known once `tag-and-release` has run. If the build then fails, the release has no files until you re-run the failed job. To avoid that, also call this workflow without a `version` on branches, as in the complete example.

This can't work if the repo uses GitHub's _immutable releases_, which don't accept files after publishing.
