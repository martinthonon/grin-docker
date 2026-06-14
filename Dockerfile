FROM rust:slim-bookworm AS builder

WORKDIR /build

RUN apt-get update && apt-get install -y \
    git                                  \
    libncursesw5-dev

RUN git clone https://github.com/mimblewimble/grin.git && \
    cd grin &&                                            \
    cargo build --release

FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y \
    libncursesw5-dev

COPY --from=builder /build/grin/target/release/grin /usr/local/bin/

ENTRYPOINT ["grin"]