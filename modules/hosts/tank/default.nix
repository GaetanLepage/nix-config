{ config, ... }:
{
  nixosHosts.tank = {
    unstable = false;
    tags = [ "server" ];

    modules = [
      config.flake.modules.nixos.server
      config.flake.modules.nixos.caddy
      config.flake.modules.nixos.seedstral-reporter
      ./_nixos
    ];
  };
}
