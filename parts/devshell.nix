{...}: {
  perSystem = {
    pkgs,
    config,
    ...
  }: {
    devShells.default = pkgs.mkShell {
      packages = with pkgs; [
        nixd
        nixfmt
        nil
      ];

      shellHook = ''
        ${config.pre-commit.shellHook}
      '';
    };
  };
}
