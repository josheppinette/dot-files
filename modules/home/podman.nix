{ pkgs, ... }:

{
  # On macOS this also creates the VM and starts it at login.
  services.podman.enable = true;

  # The `podman compose` command requires `docker-compose`, but
  # `docker-compose` will fail as it doesn't have a docker socket.
  home.packages = [ pkgs.docker-compose ];
}
