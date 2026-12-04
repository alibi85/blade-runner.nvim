# Blade Runner for tmux
# Generated from lua/blade-runner/palette.lua by scripts/extras/cli.lua — do not edit by hand.
# Usage: source-file /path/to/extras/tmux/blade-runner.tmux

# Status bar
set -g status-style "bg=#101520,fg=#E8EEF5"
set -g status-left-style "bg=#20C8B0,fg=#101520,bold"
set -g status-right-style "bg=#101520,fg=#8090A0"

# Window status
set -g window-status-style "bg=#101520,fg=#8090A0"
set -g window-status-current-style "bg=#1A2233,fg=#72E7CC,bold"
set -g window-status-last-style "bg=#101520,fg=#AEE6FC"
set -g window-status-activity-style "bg=#101520,fg=#F0B040"
set -g window-status-bell-style "bg=#101520,fg=#FF2870,bold"

# Pane borders & pane numbers
set -g pane-border-style "fg=#303840"
set -g pane-active-border-style "fg=#20C8B0"
set -g display-panes-colour "#8090A0"
set -g display-panes-active-colour "#72E7CC"

# Copy mode & selection
set -g mode-style "bg=#16335B,fg=#F0B040,bold"
set -g copy-mode-match-style "bg=#4F422E,fg=#E8EEF5"
set -g copy-mode-current-match-style "bg=#F0B040,fg=#141A28,bold"
set -g copy-mode-mark-style "bg=#FF83A8,fg=#141A28,bold"

# Messages & command prompt
set -g message-style "bg=#1A2233,fg=#72E7CC"
set -g message-command-style "bg=#1A2233,fg=#F0B040"

# Menus
set -g menu-style "bg=#101520,fg=#E8EEF5"
set -g menu-selected-style "bg=#1858A8,fg=#FFFFFF,bold"
set -g menu-border-style "bg=#101520,fg=#303840"

# Clock mode
set -g clock-mode-colour "#72E7CC"
