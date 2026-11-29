{ lib, ... }:
{
  systemd.network = {
    enable = true;
    networks."10-lan" = {
      matchConfig.Name = "enP7s7";
      networkConfig = {
        DHCP = "ipv4";
        IPv6AcceptRA = true;
        # No temp address
        IPv6PrivacyExtensions = "no";
      };
      ipv6AcceptRAConfig.Token = "static:::100";
    };
  };

  networking = {
    useNetworkd = true;
    useDHCP = false;

    tempAddresses = "disabled";

    # systemd-networkd manages the interface. NetworkManager would add its own SLAAC address
    # (used as the default source), so the stable `::100` token address would not be the one
    # seen by the Livebox firewall.
    networkmanager.enable = lib.mkForce false;
  };
}
