{
  pkgs,
  config,
  ...
}: {
  imports = [
    ../nixos
  ];

  jadestar = {
    encryption = false;
    minimal = true;
    headless = true;
    useIwd = true;
  };

  home-manager.users.jaden = {
    imports = [
      ../homes/jaden.nix
    ];
  };

  networking.hostName = "aesop";
  networking = {
    useDHCP = false;
  };

  sops.secrets = {
    wg_private_key = {
      mode = "640";
      owner = "systemd-network";
      group = "systemd-network";
    };
    wg_preshared_key = {
      sopsFile = ../secrets/aesop-dokja.yaml;
      mode = "640";
      owner = "systemd-network";
      group = "systemd-network";
    };
  };


  # Network interface
  systemd.network = {
    enable = true;
    networks = {
      "10-wan" = {
        matchConfig.Name = "enp1s0";
        address = ["192.168.1.4/24"];
        routes = [
          {Gateway = "192.168.1.1";}
        ];
        linkConfig.RequiredForOnline = "routable";
      };
      "50-wg0" = {
        matchConfig.Name = "wg0";
        address = ["10.169.2.1/32"];
      };
    };
    netdevs = {
      "50-wg0" = {
        netdevConfig = {
          Kind = "wireguard";
          Name = "wg0";
        };

        wireguardConfig = {
          ListenPort = 51820;

          PrivateKeyFile = config.sops.secrets.wg_private_key.path;

          RouteTable = "main";
        };

        wireguardPeers = [
          {
            PublicKey = "KXkoGa+awTJoOxVlFwdiREpGWExPxY3LUnh1pVWMyAo=";
            PresharedKeyFile = config.sops.secrets.wg_preshared_key.path;
            AllowedIPs = ["10.169.0.0/24" "10.169.1.0/24"];
            Endpoint = "167.71.116.104:51820";
            PersistentKeepalive = 25;
          }
        ];
      };
    };
  };

  # External drives
  environment.systemPackages = [pkgs.mergerfs];
  fileSystems = {
    "/mnt/disk1" = {
      device = "/dev/disk/by-uuid/1722f8b6-6c01-4a05-86b5-52c55ffd59a6";
      fsType = "btrfs";
      options = [
        "compress-force=zstd"
        "noatime"
        "discard=async"
        "nofail"
        "x-systemd.device-timeout=30s"
      ];
    };
    "/mnt/disk2" = {
      device = "/dev/disk/by-uuid/7d805b08-88fe-4720-8a85-04323903172e";
      fsType = "ext4";
      options = [
        "noatime"
        "nofail"
        "x-systemd.device-timeout=30s"
      ];
    };
    "/data" = {
      device = "/mnt/disk1=RW,50G:/mnt/disk2=RW,100G";
      fsType = "fuse.mergerfs";
      depends = [
        "/mnt/disk1"
        "/mnt/disk2"
      ];
      options = [
        "allow_other"
        "cache.files=off"
        "dropcacheonclose=false"
        "category.create=pfrd"
        "moveonenospc=true"
        "func.getattr=newest"
        "nofail"
        "x-systemd.device-timeout=30s"
      ];
    };
  };

  # Graphics
   hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
      intel-compute-runtime
    ];
  };
  hardware.enableRedistributableFirmware = true;
  boot.kernelParams = [
    "i915.force_probe=46d2"
    "i915.enable_guc=3"
  ];
  environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";

  # OCI containers
  sops.secrets ={
    gluetun_env_secret = {};
    qbittorrent_env_secret = {
      owner = "qbittorrent";
      group = "media";
    };
  };
  networking.firewall = {
    allowedUDPPorts = [
      7359 # jellyfin client auto-discover
    ];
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

      # Podman users
      qbittorrent  = (mkPodmanUser "qbittorrent"  10000)
        // {
          group = "media";
        };
      jellyfin     = (mkPodmanUser "jellyfin"     10001)
        // {
          group = "media";
          # jellyfin needs access to GPU for hardware acceleration
          extraGroups = ["render"];
        };
      prowlarr     =  mkPodmanUser "prowlarr"     10002;
      sonarr       = (mkPodmanUser "sonarr"       10003)
        // {
          group = "media";
        };
      radarr       = (mkPodmanUser "radarr"       10004)
        // {
          group = "media";
        };
      flaresolverr =  mkPodmanUser "flaresolverr" 10005;
      configarr    =  mkPodmanUser "configarr"    10006;
    };
    groups = {
      media = {};
      prowlarr = {};
      flaresolverr = {};
      configarr = {};
    };
  };


  systemd.tmpfiles.rules = [
    "d /var/lib/gluetun 0700 root root"
    "d /var/lib/configarr/config 0700 configarr configarr"
    "d /var/lib/configarr/dockerrepos 0700 configarr configarr"
  ];

  virtualisation.oci-containers.containers = {
    gluetun = {
      image = "docker.io/qmcgaw/gluetun:latest";
      pull = "newer";
      capabilities = {
        NET_ADMIN = true;
        NET_RAW = true;
      };
      extraOptions = [
        "--runtime=crun"
      ];
      environmentFiles = [
        config.sops.secrets.gluetun_env_secret.path
      ];
      devices = ["/dev/net/tun:/dev/net/tun"];
      volumes = [
        "/var/lib/gluetun:/gluetun"
      ];
      # Ports to publish for other containers using the "container:gluetun" network
      ports = [
        "8080:8080" # Expose qbittorrent WebUI to host
      ];
    };
    qbittorrent = {
      image = "lscr.io/linuxserver/qbittorrent:latest";
      pull = "newer";
      capabilities = {
        NET_ADMIN = true;
        NET_RAW = true;
      };
      extraOptions = [
        "--runtime=crun"
      ];
      environment = {
        PUID = "1000";
        PGID = "1000";
        TZ = "Etc/UTC";
        UMASK = "022";
        WEBUI_PORT = "8080";
      };
      environmentFiles = [
        config.sops.secrets.qbittorrent_env_secret.path
      ];
      volumes = [
        "/var/lib/qbittorrent:/config"
        "/data/qbittorrent:/data/qbittorrent"
      ];
      networks = ["container:gluetun"];
      podman.user = "qbittorrent";
    };
    jellyfin = {
      image = "lscr.io/linuxserver/jellyfin:latest";
      pull = "newer";
      extraOptions = [
        "--runtime=crun"
      ];
      environment = {
        PUID = "1000";
        PGID = "1000";
        TZ = "Etc/UTC";
        DOCKER_MODS = "linuxserver/mods:jellyfin-opencl-intel";
        JELLYFIN_PublishedServerUrl = "https://jellyfin.jadestar.dev";
      };
      devices = [
        "/dev/dri:/dev/dri"
      ];
      volumes = [
        "/var/lib/jellyfin:/config"
        "/data/media:/data/media"
      ];
      ports = [
        "8096:8096"
        "7359:7359/udp" # Allow clients to discover jellyfin on local network
      ];
      podman.user = "jellyfin";
    };
    prowlarr = {
      image = "lscr.io/linuxserver/prowlarr:latest";
      pull = "newer";
      extraOptions = [
        "--runtime=crun"
      ];
      environment = {
        PUID = "1000";
        PGID = "1000";
        TZ = "Etc/UTC";
      };
      volumes = [
        "/var/lib/prowlarr:/config"
      ];
      ports = [
        "9696:9696"
      ];
      podman.user = "prowlarr";
    };
    sonarr = {
      image = "lscr.io/linuxserver/sonarr:latest";
      pull = "newer";
      extraOptions = [
        "--runtime=crun"
      ];
      environment = {
        PUID = "1000";
        PGID = "1000";
        TZ = "Etc/UTC";
      };
      volumes = [
        "/var/lib/sonarr:/config"
        "/data:/data"
      ];
      ports = [
        "8989:8989"
      ];
      podman.user = "sonarr";
    };
    radarr = {
      image = "lscr.io/linuxserver/radarr:latest";
      pull = "newer";
      environment = {
        PUID = "1000";
        PGID = "1000";
        TZ = "Etc/UTC";
      };
      volumes = [
        "/var/lib/radarr:/config"
        "/data:/data"
      ];
      ports = [
        "7878:7878"
      ];
      podman.user = "radarr";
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
      volumes = [
        "/var/lib/flaresolverr:/config"  
      ];
      tmpFs = {
        "/tmp" = [
          "size=256M"
          "mode=1777"
        ];
      };
      ports = [
        "8191:8191"
      ];
      podman.user = "flaresolverr";
    };
    configarr = {
      image = "docker.io/configarr/configarr:latest";
      pull = "newer";
      environment = {
        TZ = "Etc/UTC";
      };
      volumes = [
        "/var/lib/configarr/config:/app/config"
        "/var/lib/configarr/dockerrepos:/app/repos"
      ];
      podman.user = "configarr";
    };
  };

  # Ensure mounts are ready before starting podman
  systemd.services = let
    mediaContainers = [
      "jellyfin"
      "qbittorrent"
      "sonarr"
      "radarr"
    ];
  in
  builtins.listToAttrs (map (x: {
    name = "podman-${x}";
    value = {
      unitConfig.RequiresMountsFor = ["/data"];
    };
  }) mediaContainers);

  system.stateVersion = "26.11";
}
