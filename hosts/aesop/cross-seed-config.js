module.exports = {
  port: 2468,
  delay: 60,

  torznab: ["http://host.containers.internal:9696/6/api?apikey=@PROWLARR_API_KEY@"],
  sonarr: ["http://host.containers.internal:8989/?apikey=@SONARR_API_KEY@"],
  radarr: ["http://host.containers.internal:7878/?apikey=@RADARR_API_KEY@"],

  action: "inject",
  torrentClients: ["qbittorrent:http://admin:@QBITTORRENT_PASSWORD@@host.containers.internal:8080"],
  linkDirs: ["/data/qbittorrent/links"],
  linkType: "hardlink",
};
