# Official FCC backend plus the official OpenCode browser UI.
FROM ghcr.io/astral-sh/uv:0.13.7 AS uv

FROM python:3.14.10-slim-bookworm

COPY --from=uv /uv /uvx /bin/

ENV PYTHONUNBUFFERED=1 \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    FCC_OPEN_BROWSER=false \
    HOST=0.0.0.0 \
    PORT=10000 \
    HOME=/home/fcc \
    XDG_CONFIG_HOME=/home/fcc/.config \
    PATH=/home/fcc/.opencode/bin:/opt/free-claude-code/.venv/bin:$PATH

WORKDIR /opt/free-claude-code

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git curl bash tar \
    && rm -rf /var/lib/apt/lists/*

ARG FCC_REF=af6c37014a7f330319cfb4281b352e55a1ac0bfb

RUN git clone https://github.com/Alishahryar1/free-claude-code.git . \
    && git checkout --detach "${FCC_REF}" \
    && uv sync --frozen --no-dev

RUN useradd --create-home --uid 10001 fcc \
    && mkdir -p /home/fcc/.fcc /home/fcc/.config/opencode /home/fcc/.local/share/opencode /workspace \
    && chown -R fcc:fcc /home/fcc /workspace

USER fcc

# Install the official OpenCode v2 CLI, which serves its browser UI with "opencode serve".
RUN curl -fsSL https://opencode.ai/v2/install | bash -s -- --no-modify-path \
    && opencode --version

COPY --chown=fcc:fcc opencode.web.json /home/fcc/.config/opencode/opencode.json
COPY --chmod=755 start-web.sh /usr/local/bin/start-web

EXPOSE 10000

ENTRYPOINT ["/usr/local/bin/start-web"]
