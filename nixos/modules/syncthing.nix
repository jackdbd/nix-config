{
  config,
  lib,
  user,
  ...
}:
let
  cfg = config.services.syncthing;
  laptops = [
    "ThinkPad L380"
    "ThinkPad L390"
    "ThinkPad X395"
  ];
  phones = [ "Moto G55 5G" ];
  rawFolders = {
    "ipxyn-ow6d6" = {
      label = "Calibre Library";
      path = "/home/${user}/Documents/calibre-library";
      devices = laptops;
    };
    "tncee-nnpyf" = {
      label = "Claude working directory";
      path = "/home/${user}/Documents/claude-work";
      devices = laptops;
    };
    "mihyn-ggmuw" = {
      label = "Shared Docs";
      path = "/home/${user}/Documents/shared-documents";
      devices = laptops ++ phones;
    };
    "prz5n-egjgc" = {
      label = "Shared Music";
      path = "/home/${user}/Music/shared-music";
      devices = laptops ++ phones;
    };
    "ewwca-actnr" = {
      label = "Shared Pics";
      path = "/home/${user}/Pictures/shared-pictures";
      devices = laptops;
    };
    "vas43-ryr7l" = {
      label = "Shared Videos";
      path = "/home/${user}/Videos/shared-videos";
      devices = laptops;
    };
  };
in
{
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    # Useful commands (systemService = true runs a system unit, not a --user unit):
    # systemctl status syncthing.service
    # journalctl -u syncthing.service -f
    services.syncthing = {
      inherit user;
      group = "users"; # ensures created folders belong to your user's primary group

      configDir = "/home/${user}/.config/syncthing";
      dataDir = "/home/${user}";

      openDefaultPorts = true;
      overrideDevices = true;
      overrideFolders = true;
      # Create a systemd unit for the syncthing service in the systemd system
      # instance, and auto launch it at system startup.
      systemService = true;

      settings = {
        gui = {
          user = user;
          # If you want a password declaratively without sops, you can put a
          # bcrypt hash directly here (Syncthing accepts pre-hashed passwords),
          # or use top-level `services.syncthing.guiPasswordFile` with sops-nix.
        };
        devices = {
          "Moto G55 5G" = {
            id = "E4UI7ZU-U6IAELP-QXZQGT2-LXYFHKF-YZALZYB-GAFDHXW-JKY46AS-ENJQFQR";
            # autoAcceptFolders = true;
          };
          "ThinkPad L380" = {
            id = "O7TN5GB-HVEFBUW-C5N6F6A-JVQSECT-PT7EIQD-DDY25FD-RKHPSAG-TUPR2A7";
          };
          "ThinkPad L390" = {
            id = "KPVHYCY-WBF7QTW-UVEOQN4-BKQDYZB-QFBSYOQ-65SCSFR-LGIFVE4-ESN6GQQ";
          };
          "ThinkPad X395" = {
            id = "M3QRDHU-SFO3MQ4-HNTO5ZZ-EBSVI22-E7YEYV4-6LUAZMO-ZLIPOQ5-TRLL2QB";
          };
        };

        # Automatically set `enable = true` on every folder
        folders = lib.mapAttrs (_: folder: folder // { enable = true; }) rawFolders;
      };
    };
  };
}
