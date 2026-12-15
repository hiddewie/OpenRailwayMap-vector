# Setup

## Fetching data

Download an OpenStreetMap data file, for example from https://download.geofabrik.de/europe.html. Store the file as `data/data.osm.pbf` (you can customize the filename with `OSM2PGSQL_DATAFILE`).

## Development

Ensure [Docker](https://docs.docker.com/engine/install/) or [Podman](https://podman.io/docs/installation) is installed. In case of Podman, see the Podman specific instructions below.

Ensure you are authenticated to the Github Package registry:
```shell
echo "$GITHUB_TOKEN" | docker login ghcr.io -u USERNAME --password-stdin
```
with `USERNAME` replaced with your Github username and your personal Github token stored in the environment variable `GITHUB_TOKEN`.

Start the services with:
```shell
docker compose up --build --watch db import martin proxy api
```

The command will start the database (service `db`), run the data import (service `import`), start the tile server Martin (service `martin`), start the API (service `api`) and the web server (service `proxy`). The import can take a few minutes depending on the amount of data to be imported.

Docker Compose will automatically rebuild and restart the `martin` and `proxy` containers if relevant files are modified.

The OpenRailwayMap is now available on http://localhost:8000.

### Making changes

If changes are made to features, the materialized views in the database have to be refreshed:
```shell
docker compose run --no-deps --build --remove-orphans import refresh
```

### Updating the OSM data

The OSM data file can be updated with:
```shell
docker compose run --no-deps --build --remove-orphans import update
```
This command will request all updates in the region and process them into the OSM data file.

After updating the data, run a new import:
```shell
docker compose run --no-deps --build --remove-orphans import import
```

### JOSM preset

Download the generated JOSM preset on http://localhost:8000/preset.zip.

### Enabling SSL

SSL is supported by generating a trusted certificate, and installing it in the proxy.

- [Install mkcert](https://github.com/FiloSottile/mkcert?tab=readme-ov-file)
- Install the `mkcert` CA in the system:
  ```shell
  mkcert -install
  ```
- Restart your browser
- Run `mkcert` to generate certificates for `localhost`:
  ```shell
  mkcert localhost
  ```
- Create a file `compose.override.yaml` with 
  ```yaml
  services:
    proxy:
      volumes:
        - './localhost.pem:/etc/nginx/ssl/certificate.pem'
        - './localhost-key.pem:/etc/nginx/ssl/key.pem'
  ```
- Restart the proxy with:
  ```shell
  docker compose up --build --watch proxy
  ```

The OpenRailwayMap is available on https://localhost, with SSL enabled and without browser warnings. 

You can modify the TLS port 443 to port 8443 [in the Compose configuration](./compose.yaml), if you want the container to start without privileges, for example using Podman.

### Podman

Create a Docker context that uses Podman for building and running containers:
```shell
docker context create podman --docker host=unix://$XDG_RUNTIME_DIR/podman/podman.sock
docker context use podman
```

This will let Docker (Compose) use the Podman daemon to build and run containers, rootless.

## Tests

### Import tests

The import tests verify the correctness of the Lua import configuration.

Run the tests with:
```shell
docker compose run --rm --build import-test
```

If the process exists successfully, the tests have succeeded. If not, the assertion error will be displayed.

### API tests

API tests use [*hurl*](https://hurl.dev/docs/installation.html).

The API tests depend on a fixed set of OpenStreetMap data found in `import/test/data/`. Copy the test data into `data/filtered/` and import with `OSM2PGSQL_DATAFILE=berlin.osm.pbf`.

Run tests against the API:
```shell
docker compose run --build --no-deps api-test
```

### Proxy tests

Proxy tests use [*hurl*](https://hurl.dev/docs/installation.html).

The proxy tests depend on a fixed set of OpenStreetMap data found in `import/test/data/`. Copy the test data into `data/filtered/` and import with `OSM2PGSQL_DATAFILE=berlin.osm.pbf`.

Run tests against the proxy:
```shell
docker compose run --build --no-deps proxy-test
```

### UI tests

UI tests use [*Cypress*](https://docs.cypress.io).

Run the UI tests:
```shell
cd proxy/test/ui
npm ci
npx cypress run
```

Run the tests in interactive mode with:
```shell
npx cypress open
```

### Feature tests

The feature tests validate the contents of the `features` directory, by matching the files against the JSON schema specification.

Run the feature tests with:
```shell
docker compose run --rm --build feature-test
```

## Development

### Code generation

The YAML files in the `features` directory are templated into SQL and Lua code.

You can view the generated files:
```shell
docker build --target build-signals --tag build-signals --file import/Dockerfile . \
  && docker run --rm --entrypoint cat build-signals /build/signal_features.sql | less

docker build --target build-operators --tag build-operators --file import/Dockerfile . \
  && docker run --rm --entrypoint cat build-operators /build/operators.sql | less

docker build --target build-lua --tag build-lua --file import/Dockerfile . \
  && docker run --rm --entrypoint cat build-lua /build/tags.lua | less

docker build --target build-styles --tag build-styles --file proxy.Dockerfile . \
  && docker run --rm --entrypoint ls build-styles

docker build --target build-styles --tag build-styles --file proxy.Dockerfile . \
  && docker run --rm --entrypoint cat build-styles standard.json | jq . | less

docker build --target build-features --tag build-features --file api.Dockerfile . \
  && docker run --rm --entrypoint cat build-features features.json | jq . | less
```
