{ config, pkgs, ... }:

{
  programs.wezterm = {
    enable = true;
    extraConfig = ''
      local wezterm = require("wezterm")
      local config = wezterm.config_builder()

      -- Shell & Working Directory
      config.default_prog = { "zsh", "-l" }
      config.default_cwd = wezterm.home_dir
      config.font_size = 13.5

      -- Font
      config.font = wezterm.font_with_fallback({
        "JetBrainsMono Nerd Font",
        "JetBrains Mono",
        "monospace",
      })

      -- Appearance (matching Windows/macOS dotfiles)
      config.color_scheme = "rose-pine-moon"
      config.window_background_opacity = 0.88
      config.window_decorations = "TITLE | RESIZE"

      config.use_fancy_tab_bar = false
      config.tab_bar_at_bottom = false
      config.hide_tab_bar_if_only_one_tab = true
      config.tab_max_width = 32

      config.colors = {
        tab_bar = {
          background = "#191724",
          active_tab = { bg_color = "#2a273f", fg_color = "#e0def4" },
          inactive_tab = { bg_color = "#191724", fg_color = "#6e6a86" },
          inactive_tab_hover = { bg_color = "#393552", fg_color = "#e0def4" },
          new_tab = { bg_color = "#191724", fg_color = "#6e6a86" },
          new_tab_hover = { bg_color = "#393552", fg_color = "#e0def4" },
        },
      }

      -- Scrollback & behaviour
      config.scrollback_lines = 10000
      config.audible_bell = "Disabled"
      config.window_close_confirmation = "NeverPrompt"
      config.unicode_version = 14
      config.treat_east_asian_ambiguous_width_as_wide = false
      config.allow_square_glyphs_to_overflow_width = "Never"

      -- Hyperlinks & URI Handling
      local hyperlink_rules = wezterm.default_hyperlink_rules()
      table.insert(hyperlink_rules, 1, {
        regex = [[\bhttps?://[^\s)\]"'<>│┃|]+(?:[ \t│┃|]*\r?\n[ \t│┃|]*[A-Za-z0-9\-._~:/?#\[\]@!$&'()*+,;=%]+)+]],
        format = "$0",
      })
      config.hyperlink_rules = hyperlink_rules
      config.bypass_mouse_reporting_modifiers = "CTRL"

      local function strip_tui_borders(line)
        local s = line
        for _, ch in ipairs({ "│", "┃", "║", "▕", "▏", "▎", "▍", "▌", "▋", "▊", "▉", "█", "░", "▒", "▓", "┌", "┐", "└", "┘", "─", "━" }) do
          s = s:gsub(ch, " ")
        end
        return s:gsub("^[ \t|]+", ""):gsub("[ \t|]+$", "")
      end

      local function extract_stitched_urls(text)
        local raw_lines = {}
        for line in (text .. "\n"):gmatch("([^\r\n]*)\r?\n") do
          table.insert(raw_lines, strip_tui_borders(line))
        end
        local urls, seen, i = {}, {}, 1
        while i <= #raw_lines do
          local line = raw_lines[i]
          local search_pos = 1
          while true do
            local s, e = line:find("https?://[^%s%)%]\"'<>]+", search_pos)
            if not s then break end
            local url = line:sub(s, e)
            local reached_eol = (e == #line)
            local j = i
            while reached_eol and j < #raw_lines do
              local next_line = raw_lines[j + 1]
              local prev_last = url:sub(-1)
              local prev_ends_param = prev_last:match("[=&:]") or url:sub(-3) == "%20"
              if next_line == "" or next_line:match("^[%-*#>]%s") or (next_line:match("^https?://") and not prev_ends_param) then
                break
              end
              local cont = next_line:match("^([A-Za-z0-9%-._~:/?#%[%]@!$&'()*+,;=%%]+)")
              if not cont then break end
              local cont_only_token = (#cont == #next_line)
              local looks_like_url_cont =
                prev_last:match("[%-/%?=&_%%.~:@]")
                or prev_ends_param
                or cont:find("[/%?=&_@%%]")
                or (cont_only_token and not cont:match("^[A-Z][a-z]+$"))
              if not looks_like_url_cont then break end
              url = url .. cont
              reached_eol = cont_only_token
              j = j + 1
            end
            url = url:gsub("[%.,;:%]%)>\"']+$", "")
            if #url > 10 and not seen[url] then
              seen[url] = true
              table.insert(urls, url)
            end
            if j > i then i = j; break end
            search_pos = e + 1
          end
          i = i + 1
        end
        local reversed = {}
        for idx = #urls, 1, -1 do table.insert(reversed, urls[idx]) end
        return reversed
      end

      wezterm.on("open-uri", function(window, pane, uri)
        if uri:match("^https?://") then
          local clean_uri = uri:gsub("[%s%)%]\"'<>.,;:]+$", "")
          if pane then
            local dims = pane:get_dimensions()
            local rows = (dims and dims.viewport_rows) or 60
            for _, full_url in ipairs(extract_stitched_urls(pane:get_lines_as_text(rows + 60))) do
              if #full_url > #clean_uri and full_url:sub(1, #clean_uri) == clean_uri then
                clean_uri = full_url
                break
              end
            end
          end
          wezterm.open_with(clean_uri)
          return false
        end
      end)

      config.mouse_bindings = {
        { event = { Up = { streak = 1, button = "Left" } }, mods = "NONE", action = wezterm.action.CompleteSelection("Clipboard") },
        { event = { Down = { streak = 1, button = "Left" } }, mods = "CTRL", action = wezterm.action.Nop, mouse_reporting = true },
        { event = { Up = { streak = 1, button = "Left" } }, mods = "CTRL", action = wezterm.action.OpenLinkAtMouseCursor, mouse_reporting = true },
        { event = { Up = { streak = 1, button = "Left" } }, mods = "CTRL", action = wezterm.action.OpenLinkAtMouseCursor },
      }

      config.keys = {
        {
          key = "O",
          mods = "CTRL|SHIFT",
          action = wezterm.action.QuickSelectArgs({
            label = "open url",
            patterns = { [[https?://[^\s)\]"'<>│┃▕▏]+]] },
            action = wezterm.action_callback(function(window, pane)
              local selected = window:get_selection_text_for_pane(pane)
              if not selected or selected == "" then return end
              local clean_uri = selected:gsub("[%s%)%]\"'<>.,;:]+$", "")
              for _, full_url in ipairs(extract_stitched_urls(pane:get_lines_as_text(500))) do
                if #full_url > #clean_uri and full_url:sub(1, #clean_uri) == clean_uri then
                  clean_uri = full_url
                  break
                end
              end
              wezterm.open_with(clean_uri)
            end),
          }),
        },
      }

      return config
    '';
  };
}
