# syntax=docker/dockerfile:1

# A generic image for Rust projects, used by build-rust-image.yml.
# The build context is the root of the Rust project.
#
# To try it locally, from a Rust project:
#   docker build -f path/to/wipac-dev-workflows/dockerfiles/rust.Dockerfile .
#
# Base images are pinned by tag and digest. Dependabot opens PRs to update them.

# Stage name of the default runtime image, or any other image. Must have the
# glibc of the builder's Debian version, or newer.
ARG RUNTIME_IMAGE=default-runtime

# glibc, libssl, libgcc, CA certificates, and time zones, but no shell
FROM gcr.io/distroless/cc-debian13:latest@sha256:d3060f1f46d2e4b2e11b5dfc1244df4402ec9f3e3cc2ecca5eae6bd1ee76890a AS default-runtime


FROM rust:1.100.1-trixie@sha256:d8efef4176c256ac3b3a94cb964ce570e37906df5a818b4e8a0993a886b5932f AS builder
SHELL ["/bin/bash", "-euo", "pipefail", "-c"]

# cargo arguments: which packages, binaries, and features to build
ARG BUILD_ARGS="--workspace --bins"
# extra Debian packages needed for the build
ARG APT_PACKAGES=""
# if set, the version to give every package
ARG VERSION=""

RUN apt-get update; \
    apt-get install -y --no-install-recommends cmake jq $APT_PACKAGES; \
    rm -rf /var/lib/apt/lists/*

# before copying the project, so that this uses the image's Rust version
RUN if [[ -n "$VERSION" ]]; then \
        cargo install --locked cargo-edit@0.13.14 --bin cargo-set-version; \
    fi

WORKDIR /app
COPY . .

# use the project's Rust version, if it has one; else the image's
RUN if [[ -f rust-toolchain.toml || -f rust-toolchain ]]; then \
        rustup toolchain install; \
    fi; \
    rustc --version

RUN if [[ -n "$VERSION" ]]; then \
        cargo set-version --workspace "$VERSION"; \
    fi

# --locked: exactly the dependency versions in Cargo.lock.
# Copies the binaries that cargo says it built.
RUN mkdir /binaries; \
    cargo build --release --locked --message-format=json-render-diagnostics $BUILD_ARGS > /tmp/build.json; \
    jq -r 'select(.reason == "compiler-artifact" and .executable != null) | .executable' /tmp/build.json \
        | xargs -d '\n' --no-run-if-empty cp -vt /binaries; \
    if [[ -z "$(ls /binaries)" ]]; then \
        echo "ERROR: no binaries were built by: cargo build --release $BUILD_ARGS"; \
        exit 1; \
    fi


FROM ${RUNTIME_IMAGE}
COPY --from=builder /binaries/ /usr/local/bin/
# not root by default
USER 1000:1000
# No ENTRYPOINT, since a project can have several binaries:
#   docker run <image> <binary> [args...]
