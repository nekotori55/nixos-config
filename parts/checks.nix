{inputs, ...}: {
  imports = [inputs.git-hooks.flakeModule];

  perSystem = {...}: {
    pre-commit.settings = {
      hooks = {
        alejandra = {
          enable = true;
          settings.check = true;
          settings.verbosity = "quiet";
        };
        nil.enable = true;
      };
    };
  };
}
