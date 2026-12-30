{
  config,
  pkgs,
  ...
}: {
  sops = {
    secrets = {
      gluetun_env_secret.owner = "qbittorrent";
      qbittorrent_env_secret.owner = "qbittorrent";
      radarr_api_key = {};
      sonarr_api_key = {};
      sonarr-anime_api_key = {};
      prowlarr_api_key = {};
      jellyfin_api_key = {};
      seerr_api_key = {};
      qbittorrent_api_key = {};
      qbittorrent_password= {};
      darkpeers_api_key = {};
      nzbget_server1_name = {};
      nzbget_server1_host = {};
      nzbget_server1_username = {};
      nzbget_server1_password = {};
      nzbget_client_username = {};
      nzbget_client_password = {};
      nzbgeek_key = {};
      nzbgeek_expiration = {};
    };

    templates = {
      "configarr_secrets_env.yml" = {
        content = ''
          RADARR_API_KEY=${config.sops.placeholder.radarr_api_key}
          SONARR_API_KEY=${config.sops.placeholder.sonarr_api_key}
          SONARR_ANIME_API_KEY=${config.sops.placeholder.sonarr-anime_api_key}
          PROWLARR_API_KEY=${config.sops.placeholder.prowlarr_api_key}
          JELLYFIN_API_KEY=${config.sops.placeholder.jellyfin_api_key}
          SEERR_API_KEY=${config.sops.placeholder.seerr_api_key}
          QBITTORRENT_API_KEY=${config.sops.placeholder.qbittorrent_api_key}
          DARKPEERS_API_KEY=${config.sops.placeholder.darkpeers_api_key}
          NZBGET_ADMIN_USERNAME=${config.sops.placeholder.nzbget_client_username}
          NZBGET_ADMIN_PASSWORD=${config.sops.placeholder.nzbget_client_password}
          NZBGEEK_API_KEY=${config.sops.placeholder.nzbgeek_key}
          NZBGEEK_EXPIRATION=${config.sops.placeholder.nzbgeek_expiration}
        '';
        owner = "configarr";
        group = "configarr";
      };
      "decluttarr_rendered_config.yml" = {
        content =
          builtins.replaceStrings
            [
              "@SONARR_API_KEY@"
              "@SONARR_ANIME_API_KEY@"
              "@RADARR_API_KEY@"
              "@QBITTORRENT_API_KEY@"
            ]
            [
              config.sops.placeholder.sonarr_api_key
              config.sops.placeholder.sonarr-anime_api_key
              config.sops.placeholder.radarr_api_key
              config.sops.placeholder.qbittorrent_api_key
            ]
            (builtins.readFile ./decluttarr_config.yaml);
        owner = "decluttarr";
        group = "decluttarr";
      };
      "cross-seed_rendered_config.js" = {
        content =
          builtins.replaceStrings
            [
              "@PROWLARR_API_KEY@"
              "@SONARR_API_KEY@"
              "@RADARR_API_KEY@"
              "@QBITTORRENT_PASSWORD@"
            ]
            [
              config.sops.placeholder.prowlarr_api_key
              config.sops.placeholder.sonarr_api_key
              config.sops.placeholder.radarr_api_key
              config.sops.placeholder.qbittorrent_password
            ]
            (builtins.readFile ./cross-seed-config.js);
        owner = "qbittorrent";
        group = "media";
      };
      "nzbget_rendered_config.conf" = {
        content =
          builtins.replaceStrings
            [
              "@SERVER1_NAME@"
              "@SERVER1_HOST@"
              "@SERVER1_USERNAME@"
              "@SERVER1_PASSWORD@"
              "@ADMIN_USERNAME@"
              "@ADMIN_PASSWORD@"
            ]
            [
              config.sops.placeholder.nzbget_server1_name
              config.sops.placeholder.nzbget_server1_host
              config.sops.placeholder.nzbget_server1_username
              config.sops.placeholder.nzbget_server1_password
              config.sops.placeholder.nzbget_client_username
              config.sops.placeholder.nzbget_client_password
            ]
            (builtins.readFile ./nzbget.conf);
        owner = "qbittorrent";
        group = "media";
      };
      "qbit_manage_env" = {
        content = ''
          QBITTORRENT_API_KEY=${config.sops.placeholder.qbittorrent_api_key}
        '';
        owner = "qbittorrent";
      };
    };
  };

  services.firewalld.zones = let
    tcpPorts = map (port: {inherit port; protocol = "tcp";}) [
      # jellyfin
      8096      
      # qbittorrent
      8080
      # nzbget
      6789
      # radarr
      7878
      # sonarr
      8989
      # sonarr for anime
      8990
      # prowlarr
      9696
      # seerr
      5055
      # wizarr
      5690
      # bazarr
      6767
      # jellyfin
      8096      
    ];
  in {
    public.ports = tcpPorts ++ [
      # jellyfin client auto-discover
      {port = 7359; protocol = "udp";}
    ];
    # Open port on internal zone (wg0) for reverse proxy from dokja
    # and general access via other wireguard hosts
    internal.ports = tcpPorts;
  };

  users = let
    mkPodmanUser = name: uid: {
      inherit uid;
      isSystemUser = true;
      linger = true;
      home = "/var/lib/${name}";
      createHome = true;
      group = name;
      autoSubUidGidRange = true;
    };
  in {
    users = {
      jaden.openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG6yI1ucQ4O7xGmIUsRWZDUN0dMhn9XfxCKc5YFl1Own "
      ];

      qbittorrent = (mkPodmanUser "qbittorrent" 10000) // {
        group = "media";
      };
      jellyfin = (mkPodmanUser "jellyfin" 10001) // {
        group = "media";
        # jellyfin needs access to GPU for hardware acceleration
        extraGroups = ["render"];
      };

      prowlarr = mkPodmanUser "prowlarr" 10002;

      sonarr = (mkPodmanUser "sonarr" 10003) // {
        group = "media";
      };

      radarr = (mkPodmanUser "radarr" 10004) // {
        group = "media";
      };

      flaresolverr = mkPodmanUser "flaresolverr" 10005;
      configarr = mkPodmanUser "configarr" 10006;
      seerr = mkPodmanUser "seerr" 10007;
      wizarr = mkPodmanUser "wizarr" 10008;
      decluttarr = mkPodmanUser "decluttarr" 10009;
      bazarr = (mkPodmanUser "bazarr" 10010) // {
        group = "media";
      };
    };

    groups = {
      media.gid = 10000;
      prowlarr.gid = 10002;
      flaresolverr.gid = 10005;
      configarr.gid = 10006;
      seerr.gid = 10007;
      wizarr.gid = 10008;
      decluttarr.gid = 10009;
    };
  };

  systemd.tmpfiles.rules = [
    "d /var/lib/gluetun 0700 qbittorrent media"

    "d /data/media 0775 jellyfin media"
    "d /data/media/Anime 0775 jellyfin media"
    "d /data/media/Books 0775 jellyfin media"
    "d /data/media/Movies 0775 jellyfin media"
    "d /data/media/Shows 0775 jellyfin media"

    "d /data/qbittorrent 0775 qbittorrent media"
    "d /data/qbittorrent/archive 0700 qbittorrent media"
    "d /data/qbittorrent/incomplete 0775 qbittorrent media"
    "d /data/qbittorrent/links 0775 qbittorrent media"
    "d /data/qbittorrent/orphaned 0700 qbittorrent root"
    "d /data/qbittorrent/.RecycleBin 0700 qbittorrent root"
    # Manually creating category folders in advance so radarr/sonarr won't complain
    "d /data/qbittorrent/radarr-movie 0775 qbittorrent media"
    "d /data/qbittorrent/sonarr-anime 0775 qbittorrent media"
    "d /data/qbittorrent/sonarr-tv 0775 qbittorrent media"

    "d /data/nzbget 0775 qbittorrent media"
    "d /data/nzbget/incomplete 0775 qbittorrent media"
    # Manually creating category folders in advance so radarr/sonarr won't complain
    "d /data/nzbget/sonarr-tv 0775 qbittorrent media"
    "d /data/nzbget/sonarr-anime 0775 qbittorrent media"
    "d /data/nzbget/radarr-movie 0775 qbittorrent media"

    "d /var/lib/qbittorrent/config 0755 qbittorrent media"
    "d /var/lib/qbittorrent/config-qbit_manage 0755 qbittorrent media"
    "d /var/lib/jellyfin/config 0755 jellyfin media"
    "d /var/lib/sonarr/config 0755 sonarr media"
    "d /var/lib/sonarr/config-anime 0755 sonarr media"
    "d /var/lib/radarr/config 0755 radarr media"
    "d /var/lib/prowlarr/config 0755 prowlarr prowlarr"
    "d /var/lib/flaresolverr/config 0755 flaresolverr flaresolverr"
    "d /var/lib/seerr/config 0755 seerr seerr"
    "d /var/lib/wizarr/config 0755 wizarr wizarr"
    "d /var/lib/decluttarr/logs 0755 decluttarr decluttarr"
    "d /var/lib/bazarr/config 0700 bazarr bazarr"

    "d /var/lib/cross-seed 0755 qbittorrent media"
    "d /var/lib/cross-seed/config 0755 qbittorrent media"

    "d /var/lib/nzbget/config 0755 qbittorrent media"

    "d /var/lib/configarr/config 0700 configarr configarr"
    "d /var/lib/configarr/dockerrepos 0700 configarr configarr"
  ];

  # Using podman>6.2.1 since using the uid and gid mount options aren't available until
  # this pr was merged: https://github.com/podman-container-tools/podman/pull/29987
  virtualisation.podman.package = pkgs.podman.overrideAttrs (final: prev: {
    version = "6.3.0-dev";
    src = pkgs.fetchFromGitHub {
      inherit (prev.src) owner repo;
      rev = "e4b95dacd5fe6a508e7d217cce483453ea330c81";
      hash = "sha256-A+v0XGQTrDGD6YuVJ+1eRUV0V4eFBf2PCK/Svqgp3bM=";
    };
  });


  virtualisation.oci-containers.containers = {
    gluetun = {
      image = "docker.io/qmcgaw/gluetun:latest";
      pull = "newer";
      capabilities = {
        NET_ADMIN = true;
        NET_RAW = true;
      };
      extraOptions = ["--runtime=crun"];
      environmentFiles = [config.sops.secrets.gluetun_env_secret.path];
      devices = ["/dev/net/tun:/dev/net/tun"];
      volumes = ["/var/lib/gluetun:/gluetun"];
      # Ports to publish for other containers using the "container:gluetun" network
      ports = [
        "8080:8080" # Expose qbittorrent WebUI to host
        "6789:6789" # Expose nzbget to host
      ];
      podman.user = "qbittorrent";
    };

    qbittorrent = {
      image = "lscr.io/linuxserver/qbittorrent:amd64-5.3.1";
      pull = "newer";
      user = "10000:10000";
      environment = {
        TZ = "Etc/UTC";
        UMASK = "002";
        WEBUI_PORT = "8080";
      };
      environmentFiles = [config.sops.secrets.qbittorrent_env_secret.path];
      volumes = [
        "/var/lib/qbittorrent/config:/config"
        "/data/qbittorrent:/data/qbittorrent"
      ];
      tmpFs."/run" = [
        "uid=10000"
        "gid=10000"
        "exec"
      ];
      extraOptions = [
        "--runtime=crun"
        "--userns=keep-id"
      ];
      networks = ["container:gluetun"];
      podman.user = "qbittorrent";
      dependsOn = ["gluetun"];
    };

    jellyfin = {
      image = "lscr.io/linuxserver/jellyfin:latest";
      pull = "newer";
      environment = {
        TZ = "Etc/UTC";
        DOCKER_MODS = "linuxserver/mods:jellyfin-opencl-intel";
        JELLYFIN_PublishedServerUrl = "https://jellyfin.jadestar.dev";
      };
      devices = ["/dev/dri:/dev/dri"];
      volumes = [
        "/var/lib/jellyfin/config:/config"
        "/data/media:/data/media"
      ];
      extraOptions = [
        "--runtime=crun"
        "--add-host=host.containers.internal:host-gateway"
        "--health-cmd" "curl --silent --fail --show-error http://localhost:8096/health"
        "--health-start-period" "20s"
        "--health-timeout" "3s"
        "--health-interval" "15s"
        "--health-retries" "3"
      ];
      ports = [
        "8096:8096"
        "7359:7359/udp" # Allow clients to discover jellyfin on local network
      ];
      podman = {
        user = "jellyfin";
        sdnotify = "healthy";
      };
    };

    prowlarr = {
      image = "lscr.io/linuxserver/prowlarr:latest";
      pull = "newer";
      user = "10002:10000";
      environment = {
        TZ = "Etc/UTC";
      };
      volumes = ["/var/lib/prowlarr/config:/config"];
      extraOptions = [
        "--runtime=crun"
        "--add-host=host.containers.internal:host-gateway"
        "--userns=keep-id"
        "--health-cmd" "curl -i --silent --fail http://localhost:9696"
        "--health-start-period" "20s"
        "--health-timeout" "3s"
        "--health-interval" "15s"
        "--health-retries" "3"
      ];
      ports = ["9696:9696"];
      podman = {
        user = "prowlarr";
        sdnotify = "healthy";
      };
      dependsOn = ["flaresolverr"];
    };

    sonarr = {
      image = "lscr.io/linuxserver/sonarr:latest";
      pull = "newer";
      user = "10003:10000";
      environment = {
        TZ = "Etc/UTC";
      };
      volumes = [
        "/var/lib/sonarr/config:/config"
        "/data:/data"
      ];
      tmpFs."/run" = [
        "uid=10003"
        "gid=10000"
        "exec"
      ];
      extraOptions = [
        "--runtime=crun"
        "--add-host=host.containers.internal:host-gateway"
        "--userns=keep-id"
        "--health-cmd" "curl -i --silent --fail http://localhost:8989"
        "--health-start-period" "20s"
        "--health-timeout" "3s"
        "--health-interval" "15s"
        "--health-retries" "3"
      ];
      ports = ["8989:8989"];
      podman = {
        user = "sonarr";
        sdnotify = "healthy";
      };
      dependsOn = ["qbittorrent"];
    };

    sonarr-anime = {
      image = "lscr.io/linuxserver/sonarr:latest";
      pull = "newer";
      user = "10003:10000";
      environment = {
        TZ = "Etc/UTC";
      };
      volumes = [
        "/var/lib/sonarr/config-anime:/config"
        "/data:/data"
      ];
      tmpFs."/run" = [
        "uid=10003"
        "gid=10000"
        "exec"
      ];
      extraOptions = [
        "--runtime=crun"
        "--add-host=host.containers.internal:host-gateway"
        "--userns=keep-id"
        # Use internal port for healthcheck
        "--health-cmd" "curl -i --silent --fail http://localhost:8989"
        "--health-start-period" "20s"
        "--health-timeout" "3s"
        "--health-interval" "15s"
        "--health-retries" "3"
      ];
      ports = ["8990:8989"];
      podman = {
        user = "sonarr";
        sdnotify = "healthy";
      };
      dependsOn = ["qbittorrent"];
    };

    radarr = {
      image = "lscr.io/linuxserver/radarr:latest";
      pull = "newer";
      user = "10004:10000";
      environment = {
        TZ = "Etc/UTC";
      };
      volumes = [
        "/var/lib/radarr/config:/config"
        "/data:/data"
      ];
      tmpFs."/run" = [
        "uid=10004"
        "gid=10000"
        "exec"
      ];
      extraOptions = [
        "--runtime=crun"
        "--add-host=host.containers.internal:host-gateway"
        "--userns=keep-id"
        "--health-cmd" "curl -i --silent --fail http://localhost:7878"
        "--health-start-period" "20s"
        "--health-timeout" "3s"
        "--health-interval" "15s"
        "--health-retries" "3"
      ];
      ports = ["7878:7878"];
      podman = {
        user = "radarr";
        sdnotify = "healthy";
      };
      dependsOn = ["qbittorrent"];
    };

    flaresolverr = {
      image = "docker.io/flaresolverr/flaresolverr:latest";
      pull = "newer";
      environment = {
        LOG_LEVEL = "info";
        LOG_FILE = "none";
        LOG_HTML = "false";
        CAPTCHA_SOLVER = "none";
        TZ = "Etc/UTC";
      };
      volumes = ["/var/lib/flaresolverr/config:/config"];
      tmpFs."/tmp" = [
        "size=256M"
        "mode=1777"
      ];
      extraOptions = [
        "--runtime=crun"
      ];
      ports = ["8191:8191"];
      podman.user = "flaresolverr";
    };

    configarr = {
      image = "docker.io/configarr/configarr:latest";
      pull = "newer";
      user = "10006:10006";
      environment.TZ = "Etc/UTC";
      environmentFiles = [config.sops.templates."configarr_secrets_env.yml".path];
      volumes = [
        "/var/lib/configarr/config:/app/config"
        "${./configarr_config.yml}:/app/config/config.yml"
        "/var/lib/configarr/dockerrepos:/app/repos"
      ];
      extraOptions = [
        "--runtime=crun"
        "--add-host=host.containers.internal:host-gateway"
        "--userns=keep-id"
      ];
      podman.user = "configarr";
      dependsOn = ["sonarr" "sonarr-anime" "radarr" "prowlarr" "seerr"];
    };

    seerr = {
      image = "ghcr.io/seerr-team/seerr:latest";
      pull = "newer";
      user = "10007:10007";
      environment.TZ = "Etc/UTC";
      volumes = [
        "/var/lib/seerr/config:/app/config"
      ];
      extraOptions = [
        "--runtime=crun"
        "--add-host=host.containers.internal:host-gateway"
        "--userns=keep-id"
        "--health-cmd" "wget --no-verbose --tries=1 --spider http://localhost:5055/api/v1/settings/public || exit 1"
        "--health-start-period" "20s"
        "--health-timeout" "3s"
        "--health-interval" "15s"
        "--health-retries" "3"
      ];
      ports = [
        "5055:5055"
      ];
      podman = {
        user = "seerr";
        sdnotify = "healthy";
      };
      dependsOn = ["sonarr" "sonarr-anime" "radarr" "jellyfin"];
    };
    wizarr = {
      image = "ghcr.io/wizarrrr/wizarr";
      pull = "newer";
      environment = {
        PUID = "10008";
        PGID = "10008";
        TZ = "Etc/UTC";
      };
      volumes = [
        "/var/lib/wizarr/config:/data"
      ];
      environment = {
        TRUST_PROXY_HEADERS = "true";
        PROXY_FIX_X_FOR = "1";
        PROXY_FIX_X_PROTO = "1";
        PROXY_FIX_X_HOST = "1";
        PROXY_FIX_X_PORT = "1";
        PROXY_FIX_X_PREFIX = "1";
      };
      extraOptions = [
        "--runtime=crun"
        # Use host networking because wizarr refuses to connect to jellyfin using host.containers.internal
        "--network=host"
        "--health-cmd" "wget --no-verbose --tries=1 --spider http://localhost:5055/api/v1/settings/public || exit 1"
        "--health-start-period" "20s"
        "--health-timeout" "3s"
        "--health-interval" "15s"
        "--health-retries" "3"
      ];
      podman = {
        user = "wizarr";
        sdnotify = "healthy";
      };
      dependsOn = ["jellyfin"];
    };
    decluttarr = {
      image = "ghcr.io/manimatter/decluttarr:latest";
      pull = "newer";
      user = "10009:10009";
      volumes = [
        "${config.sops.templates."decluttarr_rendered_config.yml".path}:/app/config/config.yaml"
        "/var/lib/decluttarr/logs:/app/logs"
        "/data/media:/data/media"
      ];
      environment.TZ = "Etc/UTC";
      extraOptions = [
        "--runtime=crun"
        "--add-host=host.containers.internal:host-gateway"
        "--userns=keep-id"
      ];
      podman = {
        user = "decluttarr";
      };
      dependsOn = ["sonarr" "sonarr-anime" "qbittorrent" "radarr"];
    };
    cross-seed = {
      image = "ghcr.io/cross-seed/cross-seed:6";
      pull = "newer";
      user = "10000:10000";
      cmd = ["daemon"];
      volumes = [
        "/var/lib/cross-seed/config:/config"
        "${config.sops.templates."cross-seed_rendered_config.js".path}:/config/config.js"
        "/data/qbittorrent:/data/qbittorrent"
      ];
      environment.TZ = "Etc/UTC";
      extraOptions = [
        "--runtime=crun"
        "--add-host=host.containers.internal:host-gateway"
        "--userns=keep-id"
      ];
      podman = {
        user = "qbittorrent";
      };
      dependsOn = ["sonarr" "qbittorrent" "radarr"];
    };
    nzbget = {
      image = "lscr.io/linuxserver/nzbget:latest";
      pull = "newer";
      user = "10000:10000";
      volumes = [
        "/var/lib/nzbget/config:/config"
        "${config.sops.templates."nzbget_rendered_config.conf".path}:/config/nzbget.conf"
        "/data/nzbget:/data/nzbget"
      ];
      environment = {
        TZ = "Etc/UTC";
        UMASK = "002";
      };
      extraOptions = [
        "--runtime=crun"
        "--userns=keep-id"
      ];
      podman = {
        user = "qbittorrent";
      };
      networks = ["container:gluetun"];
    };
    qbit_manage = {
      image = "ghcr.io/stuffanthings/qbit_manage:latest";
      pull = "newer";
      user = "10000:10000";
      volumes = [
        "/var/lib/qbittorrent/config-qbit_manage:/config"
        "${./qbit_manage_config.yml}:/config/config.yml"
        "/data/qbittorrent:/data/qbittorrent"
        "/var/lib/qbittorrent/config/qBittorrent/BT_backup:/config/BT_backup"
      ];
      environment = {
        TZ = "Etc/UTC";
        UMASK = "002";
      };
      environmentFiles = [
        config.sops.templates."qbit_manage_env".path
      ];
      extraOptions = [
        "--runtime=crun"
        "--add-host=host.containers.internal:host-gateway"
        "--userns=keep-id"
      ];
      podman = {
        user = "qbittorrent";
      };
    };
    bazarr= {
      image = "lscr.io/linuxserver/bazarr:latest";
      pull = "newer";
      user = "10010:10000";
      environment = {
        TZ = "Etc/UTC";
        UMASK = "002";
      };
      volumes = [
        "/var/lib/bazarr/config:/config"
        "/data/media:/data/media"
      ];
      extraOptions = [
        "--runtime=crun"
        "--add-host=host.containers.internal:host-gateway"
        "--userns=keep-id"
        #"--health-cmd" "curl -i --silent --fail http://localhost:6767"
        #"--health-start-period" "20s"
        #"--health-timeout" "3s"
        #"--health-interval" "15s"
        #"--health-retries" "3"
      ];
      ports = ["6767:6767"];
      podman = {
        user = "bazarr";
        #sdnotify = "healthy";
      };
      dependsOn = ["radarr" "sonarr" "sonarr-anime"];
    };
  };

  # Ensure mounts are ready before starting podman
  systemd.services = let
    mediaContainers = [
      "jellyfin"
      "qbittorrent"
      "sonarr"
      "radarr"
      "decluttarr"
      "nzbget"
    ];
  in
    builtins.listToAttrs (map (name: {
      name = "podman-${name}";
      value.unitConfig.RequiresMountsFor = ["/data"];
    }) mediaContainers);
}
