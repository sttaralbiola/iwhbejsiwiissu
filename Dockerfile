# Run the official FCC release, pinned to a reviewed commit.
FROM ghcr.io/astral-sh/uv:0.13.7 AS uv

FROM python:3.14.10-slim-bookworm

COPY --from=uv /uv /uvx /bin/

ENV PYTHONUNBUFFERED=1 \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    FCC_OPEN_BROWSER=false \
    HOST=0.0.0.0 \
    PORT=10000

WORKDIR /opt/free-claude-code

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git \
    && rm -rf /var/lib/apt/lists/*

ARG FCC_REF=af6c37014a7f330319cfb4281b352e55a1ac0bfb

RUN git clone https://github.com/Alishahryar1/free-claude-code.git . \
    && git checkout --detach "${FCC_REF}" \
    && uv sync --frozen --no-dev

ENV PATH="/opt/free-claude-code/.venv/bin:${PATH}"

RUN useradd --create-home --uid 10001 fcc \
    && mkdir -p /home/fcc/.fcc \
    && chown -R fcc:fcc /home/fcc

USER fcc

EXPOSE 10000

CMD ["fcc-server"]
