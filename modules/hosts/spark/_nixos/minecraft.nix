{ inputs, pkgs, ... }:
let
  port = 25565;
in
{
  imports = [
    inputs.nix-minecraft.nixosModules.minecraft-servers
  ];

  nixpkgs.overlays = [
    inputs.nix-minecraft.overlay
  ];

  services.minecraft-servers = {
    enable = true;
    eula = true;

    servers.main = {
      enable = true;
      package = pkgs.paperServers.paper-26_3;

      jvmOpts = toString [
        "-Xms4G"
        "-Xmx8G"
      ];

      serverProperties = {
        server-port = port;
        motd = "spark";
        difficulty = "normal";
        # TODO: set `white-list = true;` and fill `whitelist` below.
        white-list = false;

        online-mode = false;
      };

      # whitelist = {
      #   <player-name> = "<uuid>";
      # };
    };
  };

  networking.firewall = {
    allowedTCPPorts = [ port ];
    allowedUDPPorts = [ port ];
  };
}
