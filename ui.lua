-- ui.lua
-- builds the window/widgets and wires up navigation events

local lgi = require("lgi")
local gtk = lgi.require("Gtk", "3.0")
local webkit = lgi.require("WebKit2", "4.1")
local gdk = lgi.require("Gdk")

local config = require("config")
local url = require("url")

local M = {}

function M.build_window()
  local window = gtk.Window {
    title = config.app_name,
    default_width = config.window_width,
    default_height = config.window_height,
  }
  window.on_destroy = gtk.main_quit

  if config.icon_file then
    local ok, err = pcall(function()
      window:set_icon_from_file(config.icon_file)
    end)
    if not ok then
      io.stderr:write("Could not load icon file: " .. tostring(err) .. "\n")
      window.icon_name = config.icon_name
    end
  else
    window.icon_name = config.icon_name
  end

  local webview = webkit.WebView {}

  local back_button = gtk.Button { image = gtk.Image { icon_name = "go-previous-symbolic" } }
  local forward_button = gtk.Button { image = gtk.Image { icon_name = "go-next-symbolic" } }
  local reload_button = gtk.Button { image = gtk.Image { icon_name = "view-refresh-symbolic" } }
  local url_entry = gtk.Entry { hexpand = true, placeholder_text = "Search or enter address" }

  local toolbar = gtk.Box {
    orientation = "HORIZONTAL",
    spacing = 6,
    border_width = 6,
    back_button, forward_button, reload_button, url_entry,
  }

  local vbox = gtk.Box { orientation = "VERTICAL", spacing = 0 }
  vbox:add(toolbar)

  local scrolled = gtk.ScrolledWindow { expand = true }
  scrolled:add(webview)
  vbox:add(scrolled)

  window:add(vbox)

  -- Navigation
  local function go(target_text)
    local target = url.normalize(target_text)
    if target then
      webview:load_uri(target)
    end
  end

  back_button.on_clicked = function() if webview:can_go_back() then webview:go_back() end end
  forward_button.on_clicked  = function() if webview:can_go_forward() then webview:go_forward() end end
  reload_button.on_clicked = function() webview:reload() end

  url_entry.on_activate = function(entry)
    go(entry.text)
  end

  webview.on_notify = {
    ["uri"] = function(wv)
      url_entry.text = wv.uri or ""
    end,
    ["title"] = function(wv)
      window.title = (wv.title or config.app_name) .. " - " .. config.app_name
    end,
    ["estimated-load-progress"] = function() end,
  }

  webview.on_notify["can-go-back"] = function(wv)
    back_button.sensitive = wv:can_go_back()
  end
  webview.on_notify["can-go-forward"] = function(wv)
    forward_button.sensitive = wv:can_go_forward()
  end

  window.on_key_press_event = function(_, event)
    local keyval = event.keyval
    local ctrl = event.state.CONTROL_MASK
    if ctrl and keyval == gdk.KEY_l then
      url_entry:grab_focus()
      url_entry:select_region(0, -1)
      return true
    end
    return false
  end

  back_button.sensitive = false
  forward_button.sensitive = false
  reload_button.sensitive = false

  return window, go
end

return M
