{ lib, pkgs, ... }:

let
  tuicr = pkgs.llm-agents.tuicr;
  workmux = pkgs.llm-agents.workmux;

  skills = {
    tuicr = "${tuicr.src}/skills/tuicr";
    workmux = "${workmux.src}/skills/workmux";
  };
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
    scroll_offset = 5
    ignore_whitespace = "auto"
    diff_view = "side-by-side"
    show_pr_checks = true
    compact_folders = true
    diff_watch_interval_ms = 1000
    single_file_view = true
    advance_on_reviewed = true

    comment_types = [
      { id = "none" }, # "none" first makes untyped comments the default
      { id = "question", definition = "wants an explanation; answer before changing code", color = "#89b4fa" },
      { id = "issue", definition = "problems to fix", color = "#f38ba8" },
      { id = "praise", definition = "positive feedback", color = "#a6e3a1" },
      { id = "nit", definition = "small optional tweaks", color = "#9399b2" },
    ]

    [forge]
    comment_type_prefix = false
  '';

  home.file.".agents/skills".source = pkgs.linkFarm "agent-skills" skills;
  # claude-code's `skills` option reads fetched paths at evaluation, breaking `nix flake check --no-build`.
  home.file.".claude/skills/tuicr".source = skills.tuicr;
  home.file.".claude/skills/workmux".source = skills.workmux;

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
      # Empty strings suppress the Co-Authored-By and "Generated with" lines.
      attribution = {
        commit = "";
        pr = "";
      };
      permissions = {
        # Any AWS command can reach a profile that changes production, so each one needs approval.
        ask = [ "Bash(aws *)" ];
        deny = [
          # The AWS config names every profile, and the SSO token grants every assigned role.
          "Read(~/.aws/**)"
          "Edit(~/.aws/**)"
          # The environment contains secrets that we want to protect. However, there
          # are ways around this. The only true protection is to use a sandbox.
          "Read(**/.env)"
          "Edit(**/.env)"
          "Read(**/.env.*)"
          "Edit(**/.env.*)"
          "Bash(cat *.env*)"
          "Bash(head *.env*)"
          "Bash(tail *.env*)"
          "Bash(less *.env*)"
          "Bash(env)"
          "Bash(printenv)"
          "Bash(printenv *)"
          "Bash(export -p)"
          "Bash(set)"
        ];
        allow = [
          "Bash(git status:*)"
          "Bash(git diff:*)"
          "Bash(git log:*)"
          "Bash(git show:*)"
          "Bash(git branch:*)"
          "Bash(git worktree list:*)"
          "Bash(git rev-parse:*)"
          "Bash(tuicr review:*)"
          "Bash(workmux status:*)"
          "Bash(workmux capture:*)"
          "Bash(workmux list:*)"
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
