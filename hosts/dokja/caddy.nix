{config, ...}: {
  sops.secrets.cloudflare_api_token = {};
  sops.templates.jadestar_acme_env.content = ''
    CLOUDFLARE_DNS_API_TOKEN=${config.sops.placeholder.cloudflare_api_token}
  '';

  security.acme = {
    acceptTerms = true;
    defaults.email = "proto@jadestar.dev";
    certs = {
      "jadestar.dev" = {
        domain = "*.jadestar.dev";
        group = "caddy";
        dnsProvider = "cloudflare";
        environmentFile = config.sops.templates.jadestar_acme_env.path;
      };
      "jellyfin.jadestar.dev" = {
        domain = "*.jellyfin.jadestar.dev";
        group = "caddy";
        dnsProvider = "cloudflare";
        environmentFile = config.sops.templates.jadestar_acme_env.path;
      };
    };
  }; 

  services.firewalld.zones.public.ports = [
    # HTTPS
    {port = 443; protocol = "tcp";}
  ];

  services.caddy = {
    enable = true;
    virtualHosts = let
      mkVirtualHost = host: {
        useACMEHost = "jadestar.dev";
        extraConfig = ''
          reverse_proxy http://${host} {
            header_down X-Real-IP {http.request.remote}
            header_down X-Forwarded-For {http.request.remote}
          }
        '';
      };
    in {
      "jellyfin.jadestar.dev" = mkVirtualHost "10.169.2.1:8096";
      "wizarr.jellyfin.jadestar.dev" = mkVirtualHost "10.169.2.1:5690" // {
        useACMEHost = "jellyfin.jadestar.dev";
      };
      "seerr.jellyfin.jadestar.dev" = mkVirtualHost "10.169.2.1:5055" // {
        useACMEHost = "jellyfin.jadestar.dev";
      };
      "radarr.jellyfin.jadestar.dev" = mkVirtualHost "10.169.2.1:7878" // {
        useACMEHost = "jellyfin.jadestar.dev";
      };
      "sonarr.jellyfin.jadestar.dev" = mkVirtualHost "10.169.2.1:8989" // {
        useACMEHost = "jellyfin.jadestar.dev";
      };
      "sonarr-anime.jellyfin.jadestar.dev" = mkVirtualHost "10.169.2.1:8990" // {
        useACMEHost = "jellyfin.jadestar.dev";
      };
    };
  };
}
