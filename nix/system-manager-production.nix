# The production server as systemd services on its existing Linux distribution, with
# system-manager, pulling its configuration from this repository: an alternative to the
# NixOS host in `production.nix`.
{
  services.openrailwaymap = {
    enable = true;
    osmDownloadUrl = "https://download.geofabrik.de/north-america/us/new-york-latest.osm.pbf";
    serverName = "openrailwaymap.app";
    validReferers = "server_names openrailwaymap.app";
    publicHost = "openrailwaymap.app";
    publicProtocol = "https";
    openFirewall = true;
  };

  # Pull-based: a timer runs `system-manager switch` with the latest configuration.
  system.autoUpgrade = {
    enable = true;
    flake = "github:hiddewie/OpenRailwayMap-vector#production-x86_64-linux";
  };
}
