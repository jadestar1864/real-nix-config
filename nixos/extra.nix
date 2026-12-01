{
  config,
  pkgs,
  lib,
  ...
}:
lib.mkIf (!config.jadestar.minimal) {
  boot.binfmt.emulatedSystems =
    (lib.lists.optional (pkgs.stdenv.hostPlatform.system != "x86_64-linux") "x86_64-linux")
    ++ (lib.lists.optional (pkgs.stdenv.hostPlatform.system != "aarch64-linux") "aarch64-linux");
}
