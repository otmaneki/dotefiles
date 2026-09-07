# Gruber Darker theme for tmux
# Palette ported from the canonical Emacs theme: https://github.com/rexim/gruber-darker-theme
#
# bg      #181818   base background
# bg+1    #282828   raised surface (status bar, active window)
# bg+2    #453d41   subtle border
# bg+3    #484848   selection background
# fg      #e4e4ef   primary text
# red     #f43841   error / bell / alert
# green   #73c936   success
# yellow  #ffdd33   primary accent (active window, cursor)
# brown   #cc8c3c   secondary accent (activity)
# quartz  #95a99f   muted/inactive text
# niagara #96a6c8   blue accent (paths, links)

set -g status-style "bg=#181818,fg=#e4e4ef"

set -g status-left-length 40
set -g status-left "#[bg=#282828,fg=#ffdd33,bold] #S #[bg=#181818,fg=#282828]"

set -g status-right-length 100
set -g status-right "#[fg=#96a6c8] #{pane_current_path} #[fg=#95a99f]│ #[fg=#e4e4ef]%H:%M "

set -g window-status-format "#[fg=#95a99f,bg=#181818] #I:#W "
set -g window-status-current-format "#[fg=#181818,bg=#ffdd33,bold] #I:#W "
set -g window-status-bell-style "fg=#f43841,bold"
set -g window-status-activity-style "fg=#cc8c3c"

set -g pane-border-style "fg=#453d41"
set -g pane-active-border-style "fg=#ffdd33"

set -g message-style "bg=#ffdd33,fg=#181818,bold"
set -g message-command-style "bg=#282828,fg=#e4e4ef"

set -g mode-style "bg=#484848,fg=#e4e4ef"

set -g clock-mode-colour "#ffdd33"
set -g clock-mode-style 24
