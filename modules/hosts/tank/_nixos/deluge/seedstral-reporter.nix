{ config, ... }:
{
  age.secrets.seedstral-reporter-env.rekeyFile = ./seedstral-reporter-env.age;

  services.seedstral-reporter = {
    enable = true;
    name = "glepage-tank";

    client = "deluge";
    clientUrl = "http://127.0.0.1:${toString config.services.deluge.web.port}";

    environmentFile = config.age.secrets.seedstral-reporter-env.path;
  };

  systemd.services.seedstral-reporter = {
    wants = [ "delugeweb.service" ];
    after = [ "delugeweb.service" ];
  };
}
