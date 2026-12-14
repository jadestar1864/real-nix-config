{
  inputs,
  config,
  lib,
  pkgs,
  system,
  ...
}:
lib.mkIf (!config.jadestar.minimal) {
  programs.helix = {
    enable = true;

    extraPackages = with pkgs; [
      nixd
      typescript-language-server
      vscode-css-languageserver
      vscode-html-languageserver
      vscode-json-languageserver
    ];
    languages = {
      language-server = {
        nixd = {
          command = "${pkgs.nixd}/bin/nixd";
          config = {
            nixpkgs.expr = "(builtins.getFlake \"${inputs.self}\").nixosConfigurations.${config.home.hostName}.pkgs";
            formatting.command = [ "${pkgs.nixfmt}/bin/nixfmt" ];
            options = {
              nixos.expr = "(builtins.getFlake \"${inputs.self}\").nixosConfigurations.${config.home.hostName}.options";
              home-manager.expr = "(builtins.getFlake \"${inputs.self}\").homeConfigurations.base-${config.home.username}-${system}.options";
              flake-parts.expr = "(builtins.getFlake \"${inputs.self}\").debug.options";
            };
          };
        };
      };
    };

    settings = {
      editor = {
        bufferline = "multiple";
        color-modes = true;
        indent-guides.render = true;
        cursor-shape = {
          normal = "block";
          insert = "bar";
          select = "underline";
        };
      };
    };
  };
}
