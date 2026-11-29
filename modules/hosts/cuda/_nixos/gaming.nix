{ pkgs, ... }:
{
  # Enable the xone driver for Xbox controllers
  hardware.xone.enable = true;

  programs.steam = {
    enable = true;

    # Open ports in the firewall for Steam Remote Play
    remotePlay.openFirewall = true;

    # Open ports in the firewall for Source Dedicated Server
    dedicatedServer.openFirewall = true;
  };

  environment.systemPackages = with pkgs; [
    mumble
    teamspeak6-client

    # Minecraft launcher (handles Microsoft login, Java versions, and mods)
    prismlauncher
  ];
}
