# Debian official multi-architecture index, dated 2026-12-18.
FROM debian:bookworm-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c AS toolchain

# Snapshot fixes transitive packages too. APT signatures remain mandatory;
# only expiry is disabled for the immutable historical package index.
RUN rm -f /etc/apt/sources.list.d/debian.sources \
    && printf '%s\n' \
       'deb [check-valid-until=no signed-by=/usr/share/keyrings/debian-archive-keyring.gpg] http://snapshot.debian.org/archive/debian/20261218T000000Z/ bookworm main' \
       'deb [check-valid-until=no signed-by=/usr/share/keyrings/debian-archive-keyring.gpg] http://snapshot.debian.org/archive/debian/20261218T000000Z/ bookworm-updates main' \
       'deb [check-valid-until=no signed-by=/usr/share/keyrings/debian-archive-keyring.gpg] http://snapshot.debian.org/archive/debian-security/20261218T000000Z/ bookworm-security main' > /etc/apt/sources.list \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
       fp-compiler-3.2.2=3.2.2+dfsg-20 make python3 gcc libc6-dev \
       libsdl2-2.0-0 libsdl2-ttf-2.0-0 fonts-dejavu-core \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /work
ENV LANG=C.UTF-8 TERM=xterm-256color

FROM toolchain AS build
COPY Makefile chess.pas ChessCLI.pas ./
COPY src/ src/
COPY tests/ tests/
RUN make local-build local-test

FROM build AS test
CMD ["make", "local-test", "local-smoke"]

FROM debian:bookworm-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c AS game
COPY --from=build /work/build/ChessCLI /usr/local/bin/ChessCLI
USER 65532:65532
ENV LANG=C.UTF-8 TERM=xterm-256color
ENTRYPOINT ["/usr/local/bin/ChessCLI"]
