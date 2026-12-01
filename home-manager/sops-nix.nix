{config, ...}: {
  sops = {
    defaultSopsFile = ../secrets/users/${config.home.username}.yaml;
    age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
  };
}
