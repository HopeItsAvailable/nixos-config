{ config, pkgs, ... }:

{
  xdg.configFile."herdr/config.toml".text = ''
    onboarding = false

    [theme]
    name = "rose-pine"

    [ui]
    mouse_capture = true
    tab_bar_position = "top"
    agent_panel_sort = "priority"

    [keys]
    prefix = "ctrl+space"
    help = "prefix+?"
    reload_config = "prefix+shift+r"

    split_vertical = "prefix+v"
    split_horizontal = "prefix+minus"

    focus_pane_left = "prefix+h"
    focus_pane_down = "prefix+j"
    focus_pane_up = "prefix+k"
    focus_pane_right = "prefix+l"

    swap_pane_left = ["alt+h", "prefix+alt+h"]
    swap_pane_down = ["alt+j", "prefix+alt+j"]
    swap_pane_up = ["alt+k", "prefix+alt+k"]
    swap_pane_right = ["alt+l", "prefix+alt+l"]

    resize_mode = "prefix+r"

    navigate_pane_left = "h"
    navigate_pane_down = "j"
    navigate_pane_up = "k"
    navigate_pane_right = "l"

    previous_tab = ["prefix+p", "prefix+shift+p", "ctrl+alt+[", "ctrl+alt+p"]
    next_tab = ["prefix+n", "prefix+shift+n", "ctrl+alt+]", "ctrl+alt+n"]

    move_tab_previous = ["shift+left", "alt+shift+left", "prefix+shift+left"]
    move_tab_next = ["shift+right", "alt+shift+right", "prefix+shift+right"]

    [[keys.command]]
    key = "prefix+m"
    type = "shell"
    command = "herdr pane split --direction right --focus && herdr pane split --direction down --no-focus && herdr pane focus --direction left"
    description = "Auto-configure 3-pane main-vertical layout"
  '';
}
