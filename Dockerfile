FROM ghcr.io/zeroclaw-labs/zeroclaw:debian

RUN mkdir -p /zeroclaw-data/.zeroclaw /zeroclaw-data/workspace
COPY config.toml /zeroclaw-data/.zeroclaw/config.toml

ENV ZEROCLAW_CONFIG_PATH=/zeroclaw-data/.zeroclaw/config.toml
ENV PORT=3000
EXPOSE 3000

CMD ["zeroclaw", "daemon"]
