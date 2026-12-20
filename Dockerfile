# Cube 2: Sauerbraten dedicated server, built from the official 2020-12-29 release source.
# Server-side patch: log "GW_JOIN name" / "GW_LEAVE name" (the stock server logs only IPs).
FROM debian:trixie-slim AS build
ARG SAUER_URL=https://downloads.sourceforge.net/project/sauerbraten/sauerbraten/2020_11_29/sauerbraten_2020_12_29_linux.tar.bz2
ARG SAUER_MD5=b50d018f7dd6259f1fc12b56028a51b5
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl bzip2 build-essential zlib1g-dev
RUN curl -fsSL -o /s.tar.bz2 "$SAUER_URL" && echo "$SAUER_MD5  /s.tar.bz2" | md5sum -c - && \
    tar -xjf /s.tar.bz2 -C / sauerbraten/src && rm /s.tar.bz2
WORKDIR /sauerbraten/src
RUN sed -i '/^    void connected(clientinfo \*ci)$/{n;s/{/{ logoutf("GW_JOIN %s", ci->name);/}' fpsgame/server.cpp && \
    sed -i '/^    void clientdisconnect(int n)$/,/^        if(ci->connected)$/{/if(ci->connected)/{n;s/{/{ logoutf("GW_LEAVE %s", ci->name);/}}' fpsgame/server.cpp && \
    test "$(grep -c 'GW_JOIN\|GW_LEAVE' fpsgame/server.cpp)" = 2 && \
    make -j"$(nproc)" server && strip sauer_server

FROM debian:trixie-slim
LABEL org.opencontainers.image.title="Sauerbraten dedicated server" \
      org.opencontainers.image.source="https://github.com/danpowell88/sauerbraten-server"
RUN apt-get update && apt-get install -y --no-install-recommends zlib1g && rm -rf /var/lib/apt/lists/*
COPY --from=build /sauerbraten/src/sauer_server /opt/sauer/sauer_server
COPY entrypoint.sh /opt/entrypoint.sh
RUN chmod 755 /opt/entrypoint.sh
ENV EXTRA_ARGS=""
WORKDIR /data
VOLUME ["/data"]
EXPOSE 28785/udp 28786/udp
ENTRYPOINT ["/opt/entrypoint.sh"]
