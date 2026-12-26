{inputs, ...}: {
  imports = [inputs.git-hooks.flakeModule];

  perSystem = {
    self',
    system,
    ...
  }: {
    pre-commit.settings.hooks = {
      alejandra = {
        enable = true;
        settings.check = true;
        settings.verbosity = "quiet";
      };
      nil.enable = true;
      flake-checker.enable = true;

      agenix = {
        enable = true;
        name = "agenix";
        entry = "sh -c 'cd secrets && agenix -c'";
        language = "unsupported";
        pass_filenames = false;
      };
    };
  };
}
