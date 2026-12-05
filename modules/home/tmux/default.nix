{
  config,
  lib,
  pkgs,
  ...
}:

let
  tmux = config.programs.tmux.package;
  tms = pkgs.tmux-sessionizer;
  workmux = pkgs.llm-agents.workmux;

  icons = {
    working = "🤖";
    waiting = "💬";
    done = "✅";
  };

  agentStatus = pkgs.writeShellApplication {
    name = "tmux-agent-status";
    runtimeInputs = [
      tmux
      pkgs.gnugrep
    ];
    text = ''
      WORKING="${icons.working}"
      WAITING="${icons.waiting}"
      DONE="${icons.done}"
      ${builtins.readFile ./agent-status.sh}
    '';
  };

  # agentsModule is its own file since inline %hidden values don't reach source.
  agentsModule = pkgs.writeText "catppuccin-agents.conf" ''
    %hidden MODULE_NAME="agents"
    set -g @catppuccin_agents_icon "󰚩 "
    set -g @catppuccin_agents_color "#{E:@thm_peach}"
    set -g @catppuccin_agents_text " #(${agentStatus}/bin/tmux-agent-status)"
    source -F "${pkgs.tmuxPlugins.catppuccin}/share/tmux-plugins/catppuccin/utils/status_module.conf"
  '';

  # reviewPrompt must avoid quotes, % and #, which break its tmux binding.
  reviewPrompt = lib.concatStringsSep " " [
    "Review this pull request."
    "Read its description and comments with gh pr view --comments, then compare the branch against its base."
    "Report bugs, risky changes and missing tests, with file and line references."
    "Do not push, comment on GitHub or change any files."
  ];
  # maxName caps branch names in the status line so several windows fit.
  maxName = 20;
  windowText = " #{=/${toString maxName}/…:window_name}#{?@workmux_status, #{@workmux_status},}";
in
{
  home.packages = [
    pkgs.gitmux
    tms
    workmux
    (if pkgs.stdenv.isDarwin then pkgs.reattach-to-user-namespace else pkgs.xclip)
  ];

  home.file.".config/tms/config.toml".text = ''
    [[search_dirs]]
    path = "~/Projects"
    depth = 1
  '';

  home.file.".config/tmux/cheatsheet.txt".source = ./cheatsheet.txt;

  home.file.".config/workmux/config.yaml".text = ''
    # worktree_dir keeps worktrees out of ~/Projects, which holds only repos.
    worktree_dir: ~/.worktrees/{project}

    window_prefix: ""
    nerdfont: true

    base_branch: auto
    merge_strategy: rebase

    # status_format is off because catppuccin's window text shows agent status.
    status_format: false
    status_icons:
      working: "${icons.working}"
      waiting: "${icons.waiting}"
      done: "${icons.done}"

    panes:
      - focus: true
    layouts:
      agent:
        panes:
          - command: <agent>
            focus: true
          - split: vertical
            percentage: 25

    post_create:
      - if [ -f .envrc ]; then direnv allow; fi
  '';

  home.file.".pi/agent/extensions/workmux-status.ts".source =
    "${workmux.src}/resources/pi/extensions/workmux-status.ts";

  # workmuxSetup declines workmux's offer to install hooks Nix already manages.
  home.activation.workmuxSetup = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    state="${config.xdg.stateHome}/workmux/setup.json"
    if [ ! -e "$state" ]; then
      run mkdir -p "$(dirname "$state")"
      run sh -c 'printf "%s\n" "$1" > "$2"' _ \
        '{"declined":["claude","pi"],"declined_skills":["claude","pi"]}' "$state"
    fi
  '';

  home.file.".gitmux.conf".text = ''
    tmux:
      layout: [branch, divergence, " ", flags]
      options:
        branch_max_len: ${toString maxName}
      styles:
        clear: "#[fg=#{@thm_fg}]"
        state: "#[fg=#{@thm_red},bold]"
        branch: "#[fg=#{@thm_fg},bold]"
        remote: "#[fg=#{@thm_teal}]"
        divergence: "#[fg=#{@thm_fg}]"
        staged: "#[fg=#{@thm_green},bold]"
        conflict: "#[fg=#{@thm_red},bold]"
        modified: "#[fg=#{@thm_yellow},bold]"
        untracked: "#[fg=#{@thm_mauve},bold]"
        stashed: "#[fg=#{@thm_blue},bold]"
        clean: "#[fg=#{@thm_rosewater},bold]"
        insertions: "#[fg=#{@thm_green}]"
        deletions: "#[fg=#{@thm_red}]"
  '';

  programs.tmux = {
    enable = true;
    keyMode = "vi";
    terminal = "screen-256color";
    shell = "${pkgs.zsh}/bin/zsh";
    baseIndex = 1;
    # focusEvents lets workmux clear an agent's status when you focus it.
    focusEvents = true;
    plugins = with pkgs; [
      tmuxPlugins.yank
      tmuxPlugins.sensible
      tmuxPlugins.open
      tmuxPlugins.resurrect
      tmuxPlugins.continuum
      {
        plugin = tmuxPlugins.catppuccin;
        # extraConfig sets window text here because catppuccin reads it on load.
        extraConfig = ''
          set -g @catppuccin_window_text "${windowText}"
          set -g @catppuccin_window_current_text "${windowText}"
        '';
      }
    ];
    extraConfig = ''
      set -g extended-keys on
      set -g extended-keys-format csi-u

      set -g renumber-windows on
      set -g automatic-rename-format "#{b:pane_current_path}"

      # catppuccin's centred prompts put typed input in the wrong place.
      set -gF message-style "fg=#{@thm_teal},bg=#{@thm_surface_0}"
      set -gF message-command-style "fg=#{@thm_teal},bg=#{@thm_surface_0}"

      set -g status-right-length 200
      set -g status-left-length 200

      set -g @catppuccin_date_time_text " %I:%M %p"

      source-file ${agentsModule}

      set -g status-left "#{E:@catppuccin_status_session}"

      set -g @catppuccin_status_left_separator "█"
      set -g @catppuccin_status_right_separator "█"

      set -g status-right "#{E:@catppuccin_status_agents}"
      set -agF status-right "#{@catppuccin_status_gitmux}"
      set -ag status-right "#{E:@catppuccin_status_date_time}"

      set -gu default-command

      bind s display-popup -E "tms switch"
      # tms windows lack workmux tags, but merge and remove find them by name.
      bind o display-popup -E "tms"
      bind q run-shell "tms kill"
      bind C command-prompt -p "clone (git remote):" "display-popup -EE 'tms clone-repo %1'"

      bind w display-popup -E "tms windows"
      bind n next-window
      bind p previous-window
      bind Tab last-window
      ${lib.concatMapStrings (i: ''
        bind -n M-${toString i} select-window -t :=${toString i}
      '') (lib.range 1 9)}

      # -EE keeps a popup open when its command fails.
      bind t command-prompt -p "new branch:" "display-popup -EE -d '#{pane_current_path}' 'workmux add %1'"
      bind T command-prompt -p "new branch with agent:" "display-popup -EE -w 80% -h 80% -d '#{pane_current_path}' 'workmux add -l agent -e %1'"
      bind R command-prompt -p "review PR (number or URL):" "display-popup -EE -w 80% -h 80% -d '#{pane_current_path}' 'workmux add -l agent --pr %1 -p \"${reviewPrompt}\"'"
      bind a display-popup -E -w 90% -h 90% "workmux dashboard"
      bind Space run-shell -b "workmux last-done"
      bind M confirm-before -p "merge #W into main? (y/n)" "display-popup -EE -d '#{pane_current_path}' 'workmux merge'"
      bind X confirm-before -p "remove worktree #W? (y/n)" "display-popup -EE -d '#{pane_current_path}' 'workmux remove'"

      bind ? display-popup -E -w 70 -h 40 "less ~/.config/tmux/cheatsheet.txt"

      bind % split-window -h -c "#{pane_current_path}"
      bind '"' split-window -v -c "#{pane_current_path}"

      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R
    '';
  };
}
