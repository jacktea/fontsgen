############################################
# Stage 1: build Rust wrapper (static musl)
############################################
FROM rust:1.75-bookworm AS rust-builder

RUN rustup target add x86_64-unknown-linux-musl

WORKDIR /build
COPY rust-wrapper/allfontsgen-wrapper.rs .

RUN rustc -O \
    --target x86_64-unknown-linux-musl \
    allfontsgen-wrapper.rs \
    -o allfontsgen-wrapper


############################################
# Stage 2: final runtime image (distroless)
############################################
FROM gcr.io/distroless/base-debian12

WORKDIR /opt/allfontsgen

COPY allfontsgen /opt/allfontsgen/allfontsgen
COPY lib /opt/allfontsgen/lib

COPY --from=rust-builder /build/allfontsgen-wrapper /allfontsgen-wrapper

ENV LD_LIBRARY_PATH=/opt/allfontsgen/lib

USER nonroot:nonroot
WORKDIR /workspace

ENTRYPOINT ["/allfontsgen-wrapper"]

