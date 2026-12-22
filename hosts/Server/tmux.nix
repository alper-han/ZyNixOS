{ pkgs, ... }:
{
  programs.tmux = {
    enable = true;
    clock24 = true;
    keyMode = "vi";
    baseIndex = 1;
    historyLimit = 100000;
    plugins = with pkgs.tmuxPlugins; [
      catppuccin
      sensible
      vim-tmux-navigator
    ];
    extraConfigBeforePlugins = ''
      set -g @catppuccin_flavor 'mocha'
    '';
    extraConfig = ''
      unbind C-b
      set -g prefix C-a
      bind C-a send-prefix

      set -g mouse on
      set -g allow-rename off
      set -g status-position top
      set -g renumber-windows on
      set -ga terminal-overrides ",*:Tc"

      bind r command-prompt "rename-window %%"
      bind R source-file /etc/tmux.conf
      bind S choose-session
      bind u choose-session
      bind w list-windows
      bind * setw synchronize-panes
      bind P set pane-border-status
      bind -n C-M-c kill-pane
      bind x swap-pane -D
      bind z resize-pane -Z

      # Select panes
      bind h select-pane -L
      bind l select-pane -R
      bind k select-pane -U
      bind j select-pane -D

      # Resize panes
      bind -n M-Left resize-pane -L 2
      bind -n M-Right resize-pane -R 2
      bind -n M-Up resize-pane -U 2
      bind -n M-Down resize-pane -D 2

      # Splits
      bind | split-window -h -c "#{pane_current_path}"
      bind [ split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"
      bind ] split-window -v -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"

      # Select windows
      bind -n S-Left  previous-window
      bind -n S-Right next-window
      bind -n C-M-h  previous-window
      bind -n C-M-l next-window

      # vi mode
      bind-key -T copy-mode-vi v send-keys -X begin-selection
      bind-key -T copy-mode-vi C-v send-keys -X rectangle-toggle
      bind-key -T copy-mode-vi y send-keys -X copy-selection-and-cancel
    '';
  };
}
