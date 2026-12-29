FROM ghcr.io/zeroclaw-labs/zeroclaw:debian

RUN mkdir -p /zeroclaw-data/.zeroclaw /zeroclaw-data/workspace
COPY config.toml /zeroclaw-data/.zeroclaw/config.toml
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh && chown -R 65534:65534 /zeroclaw-data

ENV ZEROCLAW_CONFIG_PATH=/zeroclaw-data/.zeroclaw/config.toml
ENV HOME=/zeroclaw-data
EXPOSE 3000

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
