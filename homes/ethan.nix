{
  config,
  lib,
  pkgs,
  ...
}: {
  imports = [
    ../home-manager
  ];

  home.username = "ethan";

  home.packages = with pkgs; [
    thunderbird
  ];

  sops.secrets = {
    pcloud_access_token.sopsFile = ../secrets/users/ethan-jaden.yaml;
    pcloud_password = {};
    pcloud_password2 = {};
  };

  sops.templates.remote-pcloud-token.content = ''
    {"access_token":"${config.sops.placeholder.pcloud_access_token}","token_type":"bearer","expiry":"0001-01-01T00:00:00Z"}
  '';

  programs.rclone = lib.mkIf (!config.jadestar.minimal) {
    enable = true;
    remotes = {
      remote-pcloud = {
        config = {
          type = "pcloud";
          hostname = "api.pcloud.com";
        };
        secrets = {
          token = config.sops.templates.remote-pcloud-token.path;
        };
      };
      remote-ethan-space = {
        config = {
          type = "crypt";
          remote = "remote-pcloud:/ethan-space";
        };
        secrets = {
          password = config.sops.secrets.pcloud_password.path;
          password2 = config.sops.secrets.pcloud_password2.path;
        };
        mounts = {
          "/" = {
            enable = true;
            mountPoint = "/home/ethan/Documents/pcloud";
            options = {
              vfs-cache-mode = "writes";
              ignore-checksum = true;
            };
          };
        };
      };
    };
  };
}
