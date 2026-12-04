{ lib, pkgs, ... }:

{
  programs.kitty = {
    enable = true;
    themeFile = "Catppuccin-Mocha";
    shellIntegration = {
      enableZshIntegration = true;
    };
    keybindings = {
      "cmd+t" = "discard_event";
    }
    # cmd+1..9 send alt+1..9, since Command never reaches tmux.
    // lib.optionalAttrs pkgs.stdenv.isDarwin (
      lib.genAttrs' (lib.range 1 9) (
        i: lib.nameValuePair "cmd+${toString i}" "send_text all \\x1b${toString i}"
      )
    );
    settings = {
      font_size = lib.mkDefault "16.0";
      macos_option_as_alt = "yes";
      tab_bar_style = "hidden";
    };
  };
}
