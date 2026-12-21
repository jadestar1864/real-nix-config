{
  config,
  lib,
  pkgs,
  ...
}: {
  imports = [
    ../home-manager
  ];

  home.username = "jaden";
  home.sessionVariables = {
    EDITOR = "hx";
  };

  # Version control identity info
  programs.git = {
    settings = {
      user = {
        name = "Jaden Nola";
        email = "proto@jadestar.dev";
      };
    };
    signing = {
      format = "openpgp";
      key = "7C7676FCAF8DF0A8";
      signByDefault = true;
    };
  };

  # Jujutsu alongside git
  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        name = "Jaden Nola";
        email = "proto@jadestar.dev";
      };
      signing = {
        backend = "gpg";
        behavior = "own";
        key = "7C7676FCAF8DF0A8";
        git = {
          sign-on-push = true;
        };
      };
      ui = {
        editor = "hx";
        show-cryptographic-signatures = true;
      };
      aliases = {
        tug = ["bookmark" "move" "main" "--to" "@"];
        "tug-" = ["bookmark" "move" "main" "--to" "@-"];
      };
    };
  };

  sops.secrets = {
    github_private_key = lib.mkIf (!config.jadestar.minimal) {};
    dokja_private_key = lib.mkIf (!config.jadestar.minimal) {};
    aesop_private_key = lib.mkIf (!config.jadestar.minimal) {};
    teemo_private_key = lib.mkIf (!config.jadestar.minimal) {};
  };

  programs.ssh = lib.mkIf (!config.jadestar.minimal) {
    enable = true;
    settings = {
      "gh-jadestar" = {
        HostName = "github.com";
        User = "git";
        IdentityFile = config.sops.secrets.github_private_key.path;
      };
      "dokja" = {
        HostName = "64.227.49.91";
        IdentityFile = config.sops.secrets.dokja_private_key.path;
      };
      "aesop" = {
        HostName = "10.169.2.1";
        IdentityFile = config.sops.secrets.aesop_private_key.path;
      };
      "aesop-int" = {
        HostName = "192.168.1.4";
        IdentityFile = config.sops.secrets.aesop_private_key.path;
      };
      "teemo" = {
        HostName = "10.169.0.2";
        IdentityFile = config.sops.secrets.teemo_private_key.path;
      };
      "teemo-int" = {
        HostName = "192.168.1.3";
        IdentityFile = config.sops.secrets.teemo_private_key.path;
      };
    };
  };

  programs.gpg.publicKeys = [
    {
      source = ./jaden.asc;
      trust = 5;
    }
  ];

  sops.secrets = {
    pcloud_access_token.sopsFile = ../secrets/users/ethan-jaden.yaml;
    pcloud_vault_pass = {};
    pcloud_vault_salt = {};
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
        mounts = {
          "/" = {
            enable = true;
            mountPoint = "/home/jaden/Documents/Pcloud";
            logLevel = "DEBUG";
            options = {
              vfs-cache-mode = "writes";
              ignore-checksum = true;
            };
          };          
        };
      };
      remote-pcloud-vault = {
        config = {
          type = "crypt";
          remote = "remote-pcloud:/vault";
        };
        secrets = {
          password = config.sops.secrets.pcloud_vault_pass.path;
          password2 = config.sops.secrets.pcloud_vault_salt.path;
        };
        mounts = {
          "/" = {
            enable = true;
            mountPoint = "/home/jaden/Documents/Pcloud-Vault";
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
