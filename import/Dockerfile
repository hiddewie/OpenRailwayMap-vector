FROM node:24-alpine@sha256:a34ab6d7f6f4813f4d0c5469d74685604b962fbdbf5793a7bc7b4998ecb867c8 AS build-lua

WORKDIR /build

RUN npm install yaml

RUN --mount=type=bind,source=import/tags.lua.mjs,target=tags.lua.mjs \
  --mount=type=bind,source=features/train_protection.yaml,target=train_protection.yaml \
  --mount=type=bind,source=features/signals_railway_signals.yaml,target=signals_railway_signals.yaml \
  --mount=type=bind,source=features/poi.yaml,target=poi.yaml \
  --mount=type=bind,source=features/stations.yaml,target=stations.yaml \
  --mount=type=bind,source=features/track_class.yaml,target=track_class.yaml \
  node tags.lua.mjs \
    > /build/tags.lua

FROM node:24-alpine@sha256:a34ab6d7f6f4813f4d0c5469d74685604b962fbdbf5793a7bc7b4998ecb867c8 AS build-signals

WORKDIR /build

RUN npm install yaml

RUN --mount=type=bind,source=import/sql/signal_features.sql.mjs,target=signal_features.sql.mjs \
  --mount=type=bind,source=features/signals_railway_signals.yaml,target=signals_railway_signals.yaml \
  --mount=type=bind,source=symbols,target=symbols \
  node signal_features.sql.mjs \
    > /build/signal_features.sql

FROM node:24-alpine@sha256:a34ab6d7f6f4813f4d0c5469d74685604b962fbdbf5793a7bc7b4998ecb867c8 AS build-operators

WORKDIR /build

RUN npm install yaml

RUN --mount=type=bind,source=import/sql/operators.sql.mjs,target=operators.sql.mjs \
  --mount=type=bind,source=features/operators.yaml,target=operators.yaml \
  node operators.sql.mjs \
    > /build/operators.sql

FROM node:24-alpine@sha256:a34ab6d7f6f4813f4d0c5469d74685604b962fbdbf5793a7bc7b4998ecb867c8 AS build-diagnostics

WORKDIR /build

RUN npm install yaml

RUN --mount=type=bind,source=import/sql/diagnostics.sql.mjs,target=diagnostics.sql.mjs \
  --mount=type=bind,source=features/diagnostics.yaml,target=diagnostics.yaml \
  node diagnostics.sql.mjs \
    > /build/diagnostics.sql

FROM debian:trixie-slim@sha256:cedb1ef40439206b673ee8b33a46a03a0c9fa90bf3732f54704f99cb061d2c5a AS test

# https://serverfault.com/questions/949991/how-to-install-tzdata-on-a-ubuntu-docker-image
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    lua5.4 \
  && rm -rf /var/lib/apt/lists/* \
  && apt-get clean

COPY --from=build-lua \
  /build/tags.lua tags.lua

COPY import/openrailwaymap.lua import/osm2pgsql-openrailwaymap.lua import/debug_tools.lua ./
COPY import/test test

CMD ["lua", "test/test_all.lua"]

FROM debian:trixie-slim@sha256:cedb1ef40439206b673ee8b33a46a03a0c9fa90bf3732f54704f99cb061d2c5a

# https://serverfault.com/questions/949991/how-to-install-tzdata-on-a-ubuntu-docker-image
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    gnupg \
    osm2pgsql \
    osmium-tool \
    pyosmium \
    gdal-bin \
    python3-psycopg2 \
    python3-yaml \
    python3-requests \
    unzip \
    postgresql-client \
  && rm -rf /var/lib/apt/lists/* \
  && apt-get clean

RUN mkdir -p /openrailwaymap
WORKDIR /openrailwaymap

COPY import/sql sql
COPY import/docker-startup.sh import/osm2pgsql-openrailwaymap.lua import/openrailwaymap.lua import/debug_tools.lua import/osmium-tags-filter ./

RUN echo '\\timing' >> ~/.psqlrc

COPY --from=build-lua \
  /build/tags.lua tags.lua

COPY --from=build-signals \
  /build/signal_features.sql sql/signal_features.sql

COPY --from=build-operators \
  /build/operators.sql sql/operators.sql

COPY --from=build-diagnostics \
  /build/diagnostics.sql sql/diagnostics.sql

ENTRYPOINT ["/openrailwaymap/docker-startup.sh"]

# Empty command for adding arguments to the startup script
CMD []
