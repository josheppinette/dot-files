{ lib, pkgs, ... }:

let
  tuicr = pkgs.llm-agents.tuicr;
in
{
  home.packages = [
    pkgs.files-to-prompt
    pkgs.llm-agents.ccusage
    pkgs.llm-agents.pi
    pkgs.ollama
    tuicr
  ];

  home.file.".config/tuicr/config.toml".text = ''
    theme = "catppuccin-mocha"
    no_update_check = true
  '';

  home.file.".claude/skills/tuicr".source = "${tuicr.src}/skills/tuicr";

  home.file.".claude/status.sh" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash
      input=$(cat)
      model=$(echo "$input" | jq -r '.model.display_name // empty')
      used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
      [ -z "$model" ] && exit 0
      if [ -n "$used" ]; then
        printf "%s  %s%%" "$model" "$(printf '%.0f' "$used")"
      else
        printf "%s" "$model"
      fi
    '';
  };

  programs.claude-code = {
    enable = true;
    package = pkgs.llm-agents.claude-code;

    settings = {
      model = "opus";
      effortLevel = "medium";
      statusLine = {
        type = "command";
        command = "$HOME/.claude/status.sh";
      };
      enabledPlugins = {
        "gopls-lsp@claude-plugins-official" = true;
        "typescript-lsp@claude-plugins-official" = true;
        "lua-lsp@claude-plugins-official" = true;
        "clangd-lsp@claude-plugins-official" = true;
        "rust-analyzer-lsp@claude-plugins-official" = true;
      };
      autoMemoryEnabled = false;
      permissions = {
        allow = [
          "Bash(git status:*)"
          "Bash(git diff:*)"
          "Bash(git log:*)"
          "Bash(git show:*)"
          "Bash(git branch:*)"
          "Bash(git worktree list:*)"
          "Bash(git rev-parse:*)"
          "Bash(tuicr review:*)"
          "Bash(gh pr diff:*)"
        ];
      };

      hooks =
        let
          workmux = matcher: command: [
            (
              {
                hooks = [
                  {
                    type = "command";
                    inherit command;
                  }
                ];
              }
              // lib.optionalAttrs (matcher != null) { inherit matcher; }
            )
          ];
        in
        {
          SessionStart = workmux "startup|resume|clear|fork" "workmux register-agent";
          UserPromptSubmit = workmux null "workmux set-window-status working";
          PostToolUse = workmux null "workmux set-window-status working";
          Notification = workmux "permission_prompt|elicitation_dialog" "workmux set-window-status waiting";
          Stop = workmux null "workmux set-window-status done";
        };
    };
  };
}
