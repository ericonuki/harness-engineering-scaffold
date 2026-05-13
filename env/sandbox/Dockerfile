# Sandbox for the harness-engineering pilot.
# Deliberately small and pinned. Bump versions in a dedicated OpenSpec change,
# not as a drive-by edit.

FROM python:3.12.7-slim-bookworm

# System deps used by graphify and the sandbox tools.
RUN apt-get update && apt-get install -y --no-install-recommends \
        git \
        ca-certificates \
        curl \
    && rm -rf /var/lib/apt/lists/*

# Pinned Python deps. Keep this list short — every line is a supply chain.
RUN pip install --no-cache-dir \
        duckdb==1.1.3 \
        pydantic==2.10.6 \
        pyyaml==6.0.2 \
        jsonschema==4.23.0

# Non-root user. Agents don't need root in the sandbox.
RUN useradd -ms /bin/bash pilot
USER pilot
WORKDIR /work

# The repo is bind-mounted at /work by docker-compose, so no COPY here.

CMD ["bash"]
