# Setup

Everything is built and run with [Nix](https://nixos.org/download/), with flakes enabled (`experimental-features = nix-command flakes` in `nix.conf`). How the Nix code fits together is described in [`nix/README.md`](nix/README.md), which also covers deployment.

## Fetching data

The development setup downloads its OpenStreetMap data itself, from the URL set in `services.openrailwaymap.osmDownloadUrl` in [`nix/example-host.nix`](nix/example-host.nix), for example an extract from https://download.geofabrik.de/. To use a file you already have instead, set `services.openrailwaymap.osmFile` to its path.

## Development

The development setup is the example host in `nix/example-host.nix`: the database, the data import, the tile server Martin, the API and the web server (nginx), as a NixOS system in a container on your machine. The import can take a few minutes, depending on the amount of data.

### On NixOS

Make sure that `boot.enableContainers = true;` is set in the host's NixOS configuration (it provides the `nixos-container` command). Then:
```shell
sudo nixos-container create orm --flake .#container-x86_64-linux
sudo nixos-container start orm
sudo nixos-container show-ip orm
```
The OpenRailwayMap is now available on port 8000 of that address. On an ARM machine, use `.#container-aarch64-linux` instead.

After changing anything, apply the changes with:
```shell
sudo nixos-container update orm --flake .#container-x86_64-linux
```

Follow the import with `sudo nixos-container run orm -- journalctl -fu openrailwaymap-import`.

### On other Linux distributions

With systemd and Nix installed, the same system runs directly under `systemd-nspawn`, sharing the host's Nix store:
```shell
sudo nix run .#nixosConfigurations.container-x86_64-linux.config.system.build.nspawn
```
The container's root filesystem is created in `./nixos-root`. The host gets a bridge `br1` at 192.168.1.254 and the container is 192.168.1.1, so the OpenRailwayMap is available on http://192.168.1.1:8000. The container has no route to the internet by default, so either NAT `br1` on the host, or use `osmFile` with a local extract (see above).

### Rebuilding on changes

[watchexec](https://watchexec.github.io/) can apply every change as it is saved:
```shell
nix run nixpkgs#watchexec -- --watch api --watch features --watch import --watch martin --watch proxy --watch nix \
  sudo nixos-container update orm --flake .#container-x86_64-linux
```
Only what a change affects is rebuilt and restarted, for example the web server for a change in `proxy/`, or Martin for a change in `martin/`.

### Making changes

If changes are made to features, the materialized views in the database have to be refreshed. In the container (`sudo nixos-container root-login orm`):
```shell
sudo -u openrailwaymap env ORM_DATA=/var/lib/openrailwaymap PGHOST=/run/postgresql orm-import refresh
```

### Updating the OSM data

The container updates its OSM data daily, with a timer. To update it now:
```shell
sudo nixos-container run orm -- systemctl start openrailwaymap-update
```
This requests all updates in the region, processes them into the OSM data file, and imports the result.

### Running the pieces by hand

The import, Martin and the API can also be run by hand, against any PostgreSQL with PostGIS, hstore and unaccent and the schema from `db/*.sql`:
```shell
nix develop                              # psql, osmium, osm2pgsql, hurl and:
ORM_DATA=./data orm-import import        # also: update, refresh, filter
DATABASE_URL=postgresql://... orm-martin # tiles on 127.0.0.1:3001 (MARTIN_LISTEN)
POSTGRES_HOST=... orm-api                # API on 127.0.0.1:5002 (HOST, PORT)
```

### JOSM preset

Download the generated JOSM preset from the container, at `/preset.zip` on port 8000.

## Tests

All the tests run with:
```shell
nix flake check
```
GitHub Actions runs the same. Each also runs on its own, as below.

### Import tests

The import tests verify the correctness of the Lua import configuration:
```shell
nix build .#checks.x86_64-linux.import-test
```

### API and proxy tests

The API and proxy tests use [*hurl*](https://hurl.dev). They run in a NixOS container in the Nix build sandbox, which imports the fixed set of OpenStreetMap data in `import/test/data/`, and answers the API's Wikidata requests with the responses recorded in `nix/test/wikidata`:
```shell
nix build .#checks.x86_64-linux.container-test
```

The container needs Nix's user-namespace support. On NixOS, enable it with:
```nix
{
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" "auto-allocate-uids" "cgroups" ];
    auto-allocate-uids = true;
    use-cgroups = true;
    system-features = [ "nixos-test" "benchmark" "big-parallel" "kvm" "uid-range" ];
  };
}
```
or put the same settings in `/etc/nix/nix.conf` and restart the Nix daemon. Without `uid-range`, Nix refuses to build the check (`required system features ... uid-range`).

The suites can also be run against the development container, when it has imported the same data:
```shell
nix shell nixpkgs#hurl -c hurl --test --variable base_url=http://<container>:8000/api api/test/api.hurl
nix shell nixpkgs#hurl -c hurl --test --variable base_url=http://<container>:8000 proxy/test/proxy.hurl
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

The feature tests validate the contents of the `features` directory, by matching the files against the JSON schema specification:
```shell
nix build .#checks.x86_64-linux.feature-test
```

### Formatting

`nix fmt` formats the Nix files, which `nix flake check` checks.

## Code generation

The YAML files in the `features` directory are templated into SQL and Lua code, and the map styles.

You can view the generated files:
```shell
nix build .#generated
ls result result/sql
less result/tags.lua
jq . result/style.json | less
```
