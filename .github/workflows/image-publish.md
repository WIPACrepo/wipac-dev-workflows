# GHA Reusable Workflow: `image-publish.yml`

_Source: [WIPACrepo/wipac-dev-workflows/.github/workflows/image-publish.yml](https://github.com/WIPACrepo/wipac-dev-workflows/blob/main/.github/workflows/image-publish.yml)_

This GitHub Actions **reusable workflow** builds and pushes Docker images to Docker Hub, GitHub Container Registry (GHCR), Harbor, or other container registries, and optionally requests Singularity image builds or removals on CVMFS.

## Inputs

### Basic Inputs

| Name              | Required (Default) | Description                                                                                                                                                                                                                                                           |
|-------------------|--------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `image_registry`  | no (`ghcr.io`)     | The target image's container registry hostname (no namespace).<br>Examples: `ghcr.io`, `docker.io`, `harbor.icecube.aq`                                                                                                                                               |
| `image_namespace` | ✅                  | The target image's namespace or project path in the registry (may include `/`).<br>Examples: `foo`, `foo/bar`, `myproject`                                                                                                                                            |
| `image_name`      | ✅                  | The target image's name (only the name – no registry, no namespace, no tag, no digest).<br>Examples: `myimage`, `scanner`                                                                                                                                             |
| `mode`            | ✅                  | What to do:<br>- `BUILD` – Build and publish Docker image on registry<br>- `CVMFS_BUILD` – `BUILD`, then request CVMFS to build/persist it<br>- `CVMFS_REMOVE` – Remove Singularity image(s) from CVMFS<br>- `CVMFS_REMOVE_THEN_BUILD` – Remove then rebuild on CVMFS |
| `tag_suffix`      | no (`""`)          | Optional tag suffix appended to all generated tags.<br>Examples: `foo` → `v1.2.3-foo`, `main-foo`, `latest-foo`. If provided, `latest` automatically becomes `latest-foo`.                                                                                            |

#### Mode Reference

| Mode                      | CVMFS Remove | Docker Build+Publish | CVMFS Build+Publish |
|---------------------------|--------------|----------------------|---------------------|
| `BUILD`                   |              | ✅                    |                     |
| `CVMFS_BUILD`             |              | ✅ (1st)              | ✅ (2nd)             |
| `CVMFS_REMOVE`            | ✅            |                      |                     |
| `CVMFS_REMOVE_THEN_BUILD` | ✅ (1st)      | ✅ (2nd)              | ✅ (3rd)             |

### Additional Inputs

> NOTE:
>
> Many input attributes only apply to certain `mode`-based use cases. However, by design, any irrelevant input attributes for a given use case will be ignored. This allows workflows to be flexible, by only including one call to the workflow, with logic around `mode`. See the workflow snippet in the [Example Usage section](#example-usage).

#### If interacting with CVMFS

| Name                | Required                          | Description                                                                                  |
|---------------------|-----------------------------------|----------------------------------------------------------------------------------------------|
| `cvmfs_dest_dir`    | ✅, if using CVMFS                 | CVMFS destination directory for Singularity images                                           |
| `cvmfs_remove_tags` | ⚠️, only if removing CVMFS images | Newline-delimited list of image **tags** to remove from CVMFS (e.g., `latest`, `main-[SHA]`) |

*All CVMFS Singularity image builds are handled by [`WIPACrepo/cvmfs-actions`](https://github.com/WIPACrepo/cvmfs-actions) and listed in its [docker_images.txt](https://github.com/WIPACrepo/cvmfs-actions/blob/main/docker_images.txt).*

#### Miscellaneous Build Configuration

| Name                  | Required | Description                                                                                                                                                                                                                                                |
|-----------------------|----------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `free_disk_space`     | no       | `true` to make space on GitHub runner before building image                                                                                                                                                                                                |
| `build_platforms_csv` | no       | Target build platforms. Default: `linux/amd64,linux/arm64`<br>Example: `linux/arm64`                                                                                                                                                                       |
| `extra_build_tag`     | no       | Use this custom tag **in addition** to auto-generated tags.<br>Useful with `workflow_dispatch` to override static tags like `dev`, `test`, or `unstable`. Example: `${{ github.event_name == 'workflow_dispatch' && github.event.inputs.my_tag \|\| '' }}` |
| `build_args`          | no       | Multiline list of build arguments to pass to Docker build (`ARG`). Format: `KEY=value` per line. Example:<br>`build_args: \|`<br>&nbsp;&nbsp;&nbsp;&nbsp;`FOO=bar`<br>&nbsp;&nbsp;&nbsp;&nbsp;`BAZ=zoo`                                                    |
| `context`             | no       | Use the supplied `context` to the docker build command; defaults to `.` i.e. root directory of the repository.<br>Read more on it here [Docker build context](https://docs.docker.com/build/concepts/context) |
| `shared_dockerfile`   | no       | Use `<shared_dockerfile>.Dockerfile` from this repo's [dockerfiles](../../dockerfiles/) instead of a Dockerfile in the `context`. For Rust, see [build-rust-image.md](./build-rust-image.md). |

## Secrets

Depending on the `mode`, secret(s) may be required:

### Container Registry Authentication

| Name                | Required                                        | Description                                | Notes                                                                                                                |
|---------------------|-------------------------------------------------|--------------------------------------------|----------------------------------------------------------------------------------------------------------------------|
| `registry_username` | ✅, if registry requires authentication username | Username for the container registry.       | Ignored for `ghcr.io` (uses `${{ github.actor }}`).                                                                  |
| `registry_token`    | ✅, if registry requires authentication          | Token/password for the container registry. | Not needed for `ghcr.io` (defaults to `${{ secrets.GITHUB_TOKEN }}`), unless publishing to a third-party repository. |

#### If interacting with CVMFS

| Name                 | Required          | Description                                                                                                                                 |
|----------------------|-------------------|---------------------------------------------------------------------------------------------------------------------------------------------|
| `cvmfs_github_token` | ✅, if using CVMFS | GitHub PAT used to interact with [`WIPACrepo/build-singularity-cvmfs-action`](https://github.com/WIPACrepo/build-singularity-cvmfs-action/) |

#### If building with Dockerfile secrets (`--mount=type=secret`)

| Name                        | Required                                       | Description                                                                                             |
|-----------------------------|------------------------------------------------|---------------------------------------------------------------------------------------------------------|
| `dockerfile_secret_name_0`  | ⚠️, only if `dockerfile_secret_value_0` is set | The secret ID matching the Dockerfile's `--mount=type=secret,id=<name>` for secret 0.                   |
| `dockerfile_secret_value_0` | ⚠️, only if `dockerfile_secret_name_0` is set  | The secret value for `dockerfile_secret_name_0`. Passed securely to BuildKit via `--mount=type=secret`. |

> NOTE: Both are declared as `secrets:` (not `inputs:`) so their values are never exposed in the GitHub UI or workflow run logs. Additional pairs (`_1`, `_2`, ...) can be added in future versions.

## Tag Suffix and "latest" Behavior

When `tag_suffix` is provided (e.g., `tag_suffix: appt`):

* All tags generated by [`docker/metadata-action`](https://github.com/docker/metadata-action) will include the suffix, e.g.,
  `v1.2.3-appt`, `v1.2-appt`, `v1-appt`, `main-appt`, and `latest-appt`.
* The plain `latest` tag will **not** be generated.

This makes it easy to publish and track per-flavor builds (e.g., `-appt`, `-gpu`, `-dev`) without changing the base versioning scheme.

## Example Usage

Here are a few examples, out of many possible configurations.

### Single-Action / Simple Workflows

Build for `ghcr.io` only:

```yaml
jobs:
  image-publish:
    uses: WIPACrepo/wipac-dev-workflows/.github/workflows/image-publish.yml@v...
    permissions: # for GITHUB_TOKEN
      packages: write
    with:
      image_namespace: myorg
      image_name: myrepo
      mode: BUILD
```

Build for Docker Hub only:

```yaml
jobs:
  image-publish:
    uses: WIPACrepo/wipac-dev-workflows/.github/workflows/image-publish.yml@v...
    with:
      image_registry: docker.io
      image_namespace: myorg
      image_name: myimage
      mode: BUILD
    secrets:
      registry_username: ${{ secrets.DOCKERHUB_USERNAME }}
      registry_token: ${{ secrets.DOCKERHUB_TOKEN }}
```

Build for `ghcr.io` + CVMFS:

```yaml
jobs:
  image-publish:
    uses: WIPACrepo/wipac-dev-workflows/.github/workflows/image-publish.yml@v...
    permissions: # for GITHUB_TOKEN
      packages: write
    with:
      image_registry: ghcr.io
      image_namespace: myorg
      image_name: myrepo
      mode: CVMFS_BUILD
      cvmfs_dest_dir: myorg
    secrets:
      cvmfs_github_token: ${{ secrets.CVMFS_PAT }}
```

Build for Harbor registry:

```yaml
jobs:
  image-publish:
    uses: WIPACrepo/wipac-dev-workflows/.github/workflows/image-publish.yml@v...
    with:
      image_registry: harbor.icecube.aq
      image_namespace: icecube-project
      image_name: scanner
      mode: BUILD
    secrets:
      registry_username: ${{ secrets.HARBOR_USERNAME }}
      registry_token: ${{ secrets.HARBOR_TOKEN }}
```

### Multi-Action / Dynamic Workflows

Build and/or remove for GHCR + CVMFS:

```yaml
jobs:
  image-publish:
    uses: WIPACrepo/wipac-dev-workflows/.github/workflows/image-publish.yml@v...
    permissions: # for GITHUB_TOKEN
      packages: write
    with:
      image_registry: ghcr.io
      image_namespace: myorg
      image_name: myrepo
      mode: ${{ github.event_name == 'delete' && 'CVMFS_REMOVE' || 'CVMFS_BUILD' }}
      cvmfs_dest_dir: myorg/myrepo
      # only used if mode is CVMFS_REMOVE:
      cvmfs_remove_tags: '${{ github.event.ref }}-[SHA]'
    secrets:
      cvmfs_github_token: ${{ secrets.PERSONAL_ACCESS_TOKEN }}
```

Build multiple flavors:

```yaml
jobs:
  image-publish:
    uses: WIPACrepo/wipac-dev-workflows/.github/workflows/image-publish.yml@v...
    strategy:
      matrix:
        flavor: [ "", gpu ]
    permissions: # for GITHUB_TOKEN
      packages: write
    with:
      image_namespace: myorg
      image_name: myrepo
      mode: BUILD
      tag_suffix: ${{ matrix.flavor }}
      build_args: |
        THE_BUILD_FLAVOR=${{ matrix.flavor }}
```
