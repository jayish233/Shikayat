# Supabase CLI, used to drive the stack defined in supabase/ (it is not a second stack).
FROM debian:bookworm-slim

# Same CLI version the project is developed and deployed with.
ARG SUPABASE_CLI_VERSION=3.2.0
ARG TARGETARCH

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl socat \
 && curl -fsSL "https://github.com/supabase/cli/releases/download/v${SUPABASE_CLI_VERSION}/supabase_${SUPABASE_CLI_VERSION}_linux_${TARGETARCH}.tar.gz" \
    | tar -xz -C /usr/local/bin supabase \
 && apt-get purge -y curl && apt-get autoremove -y && rm -rf /var/lib/apt/lists/*

# The CLI shells out to `docker`; only the client is needed, it talks to the host's daemon via the mounted socket.
COPY --from=docker:cli /usr/local/bin/docker /usr/local/bin/docker

COPY start.sh /usr/local/bin/start-stack
RUN chmod +x /usr/local/bin/start-stack
ENTRYPOINT ["start-stack"]
