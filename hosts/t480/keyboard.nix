{ inputs, lib, ... }:

# Mac-style keyboard. The modmap swaps Alt and Super so the bottom row is the
# Mac's Control, Option, Command; below, Super is Command and Alt is Option.
# The text-editing rules skip kitty, where readline and tmux handle them.
let
  cmd =
    mod: keys:
    lib.listToAttrs (
      map (k: {
        name = "Super-${k}";
        value = "${mod}-${k}";
      }) keys
    );
  digits = map toString (lib.range 1 9);
  letters = lib.stringToCharacters "abcdefghijklmnopqrstuvwxyz";
in
{
  imports = [ inputs.xremap.nixosModules.default ];

  services.xremap = {
    enable = true;
    withKDE = true;
    serviceMode = "user";
    userName = "josh";
    watch = true;

    config = {
      modmap = [
        {
          name = "Mac modifier positions";
          remap = {
            Alt_L = "Super_L";
            Super_L = "Alt_L";
          };
        }
      ];

      keymap = [
        {
          # Plasma shortcuts on the Mac's keys.
          name = "Plasma";
          remap =
            # Sent to Plasma unchanged.
            lib.genAttrs [
              "Super-Shift-3"
              "Super-Shift-4"
              "Super-Shift-5"
              "Ctrl-Super-f"
              "Ctrl-Super-q"
              "Super-m"
            ] lib.id
            // {
              # Ctrl+arrow switches desktops, like Spaces on the Mac.
              "Ctrl-left" = "Ctrl-Super-left"; # previous desktop
              "Ctrl-right" = "Ctrl-Super-right"; # next desktop
            };
        }
        {
          # Firefox and tmux switch tabs with Alt+1..9, not Ctrl like other apps.
          name = "Tabs";
          application.only = [
            "firefox"
            "kitty"
          ];
          remap = cmd "Alt" digits;
        }
        {
          # In kitty, Command sends kitty's Ctrl+Shift shortcuts, and other Command
          # keys are dropped so Plasma can't catch them.
          name = "Terminal";
          application.only = "kitty";
          remap =
            lib.genAttrs (map (k: "Super-${k}") (
              letters
              ++ [
                "left"
                "right"
                "backspace"
              ]
            )) (_: [ ])
            // cmd "Ctrl-Shift" [
              "c"
              "v"
              "n"
              "w"
              "equal"
              "minus"
              "up"
              "down"
            ]
            // {
              "Super-0" = "Ctrl-Shift-backspace"; # reset font size
              "Super-q" = "Alt-F4"; # quit
            };
        }
        {
          # Elsewhere, Command sends Ctrl, keeping any extra modifiers, and Option
          # and Control edit text as on the Mac.
          name = "GUI";
          application.not = "kitty";
          remap =
            # Command+key sends Ctrl+key, the Linux equivalent.
            cmd "Ctrl" (
              letters
              ++ digits
              ++ [
                "equal"
                "minus"
                "0"
                "comma"
                "slash"
              ]
            )
            // {
              # Command shortcuts that Linux puts on other keys.
              "Super-Alt-i" = "Ctrl-Shift-i"; # developer tools
              "Super-Shift-leftbrace" = "Ctrl-pageup"; # previous tab
              "Super-Shift-rightbrace" = "Ctrl-pagedown"; # next tab
              "Super-Alt-left" = "Ctrl-pageup"; # previous tab
              "Super-Alt-right" = "Ctrl-pagedown"; # next tab
              "Super-leftbrace" = "Alt-left"; # back
              "Super-rightbrace" = "Alt-right"; # forward

              # Command edits by line and document.
              "Super-left" = "home"; # line start
              "Super-right" = "end"; # line end
              "Super-up" = "Ctrl-home"; # document start
              "Super-down" = "Ctrl-end"; # document end
              "Super-backspace" = [
                "Shift-home"
                "backspace"
              ]; # delete to line start

              # Option edits by word.
              "Alt-left" = "Ctrl-left"; # word back
              "Alt-right" = "Ctrl-right"; # word forward
              "Alt-backspace" = "Ctrl-backspace"; # delete word back
              "Alt-delete" = "Ctrl-delete"; # delete word forward
              "Alt-b" = "Ctrl-left"; # word back
              "Alt-f" = "Ctrl-right"; # word forward
              "Alt-d" = "Ctrl-delete"; # delete word forward

              # Control edits like readline.
              "Ctrl-a" = "home"; # line start
              "Ctrl-e" = "end"; # line end
              "Ctrl-b" = "left"; # character back
              "Ctrl-f" = "right"; # character forward
              "Ctrl-p" = "up"; # previous line
              "Ctrl-n" = "down"; # next line
              "Ctrl-d" = "delete"; # delete character forward
              "Ctrl-h" = "backspace"; # delete character back
              "Ctrl-w" = "Ctrl-backspace"; # delete word back
              "Ctrl-u" = [
                "Shift-home"
                "backspace"
              ]; # delete to line start
              "Ctrl-k" = [
                "Shift-end"
                "delete"
              ]; # delete to line end, or join the next line
            };
        }
      ];
    };
  };

  # Plasma shortcuts on the Mac's keys. Plasma matches Shift+digit by its symbol,
  # so Command+Shift+3 is Meta+#.
  home-manager.users.josh.programs.plasma.shortcuts = {
    "services/org.kde.krunner.desktop"._launch = [
      "Meta+Space"
      "Alt+F2"
      "Search"
    ]; # Spotlight
    "services/org.kde.plasma.emojier.desktop"._launch = "Meta+Ctrl+Space";
    plasmashell."activate application launcher" = "Alt+F1"; # not on a tap of Command
    kwin = {
      "Window Fullscreen" = "Meta+Ctrl+F";
      "Window Minimize" = "Meta+M";
      Overview = "Ctrl+Up"; # Mission Control
      ExposeClass = "Ctrl+Down"; # App Exposé
    };
    ksmserver."Lock Session" = [
      "Screensaver"
      "Meta+Ctrl+Q"
    ];
    "services/org.kde.spectacle.desktop" = {
      FullScreenScreenShot = "Meta+#";
      RectangularRegionScreenShot = "Meta+$";
      _launch = [
        "Print"
        "Meta+%"
      ];
    };
  };
}
