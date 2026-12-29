{
  determinateNix.enable = true;

  # The home-manager-applications build exceeds the 64KB macOS sandbox limit.
  determinateNix.customSettings.sandbox = false;

  programs._1password.enable = true;
  programs._1password-gui.enable = true;

  users.users.joshep.home = "/Users/joshep";

  system.stateVersion = 7;

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.joshep = {
      imports = [
        ../../modules/home/base.nix
        ../../modules/home/desktop.nix
      ];

      services.ollama = {
        enable = true;
        # We only use one model at a time, so give it all the memory for context.
        environmentVariables.OLLAMA_MAX_LOADED_MODELS = "1";
      };

      # Readline keys missing from Mac text fields; apps read it at launch.
      home.file."Library/KeyBindings/DefaultKeyBinding.dict".text = ''
        {
          "^w" = "deleteWordBackward:";
          "^u" = "deleteToBeginningOfLine:";
          "~b" = "moveWordBackward:";
          "~f" = "moveWordForward:";
          "~d" = "deleteWordForward:";
        }
      '';

      programs.git.settings.user.email = "josh.eppinette@realtruck.com";
    };
  };
}
