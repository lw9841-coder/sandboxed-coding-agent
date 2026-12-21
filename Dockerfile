# OpenCode in a box: it only sees the one folder `bin/oc` mounts at /work.
FROM node:22-slim
RUN apt-get update && apt-get install -y --no-install-recommends git ripgrep ca-certificates python3 python3-venv \
 && rm -rf /var/lib/apt/lists/* \
 && npm install -g opencode-ai@1.19.6
USER node
# so the oc-data volume is created owned by node, not root
RUN mkdir -p /home/node/.local/share/opencode
COPY --chown=node:node opencode.json /home/node/.config/opencode/opencode.json
WORKDIR /work
ENTRYPOINT ["opencode"]
