# Shikayat web build, served on port 3000. Build context: repo root (see .dockerignore).

FROM debian:bookworm-slim AS build
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git unzip xz-utils \
 && rm -rf /var/lib/apt/lists/*
# Same Flutter as development (pubspec.lock needs >= 3.44 / Dart 3.13.5). A git checkout works on
# amd64 and arm64: the tool downloads the matching Dart SDK on first run.
ARG FLUTTER_VERSION=3.47.6
RUN git clone --depth 1 --branch "${FLUTTER_VERSION}" https://github.com/flutter/flutter.git /opt/flutter
ENV PATH="/opt/flutter/bin:${PATH}" \
    PUB_CACHE=/opt/pub-cache
RUN git config --global --add safe.directory /opt/flutter \
 && flutter config --no-analytics --enable-web >/dev/null \
 && flutter precache --web

WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .
# Optional, from the root .env. Empty = offline demo mode (on-device speech + local extractor).
ARG SUPABASE_URL=""
ARG SUPABASE_ANON_KEY=""
RUN flutter build web --release --no-web-resources-cdn \
      --dart-define=SUPABASE_URL="${SUPABASE_URL}" \
      --dart-define=SUPABASE_ANON_KEY="${SUPABASE_ANON_KEY}"

FROM nginx:1.29-alpine
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html
RUN printf '#!/bin/sh\necho "Shikayat app is running: open http://localhost:3000"\n' \
      > /docker-entrypoint.d/99-shikayat-url.sh \
 && chmod +x /docker-entrypoint.d/99-shikayat-url.sh
EXPOSE 3000
