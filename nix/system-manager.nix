# What `nixosModules.default` needs from NixOS that system-manager does not provide,
# for running the services in the systemd of another Linux distribution. system-manager
# imports NixOS's nginx module itself; NixOS's PostgreSQL module is imported here, with
# stubs for the NixOS options it refers to.
{ nixosModulesPath, ... }:
{
  imports = [ (nixosModulesPath + "/services/databases/postgresql.nix") ];
}
