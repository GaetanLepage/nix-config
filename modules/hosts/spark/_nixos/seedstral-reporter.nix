{ config, ... }:
{
  age.secrets.seedstral-reporter-env.rekeyFile = ./seedstral-reporter-env.age;

  services.seedstral-reporter = {
    enable = true;
    name = "glepage-spark";

    client = "transmission";
    clientUrl = "http://10.10.10.9:${toString config.services.transmission.settings.rpc-port}";
    clientUser = "gaetan";

    environmentFile = config.age.secrets.seedstral-reporter-env.path;
  };

  # Transmission's RPC only listens on wg0.
  systemd.services.seedstral-reporter = {
    wants = [ "transmission.service" ];
    after = [ "transmission.service" ];
  };
}
