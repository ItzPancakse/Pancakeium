-- main.lua
-- main file

local script_dir = arg[0]:match("^(.*)/[^/]+$") or "."
package.path = script_dir .. "/?.lua;" .. package.path

local lgi = require("lgi")
local gtk = lgi.require("Gtk", "3.0")

local config = require("config")
local ui = require("ui")

local start_url = arg[1] or config.default_start_url
 
local window, go = ui.build_window()
window:set_icon_from_file("logo.png")
 
go(start_url)

window:show_all()
gtk.main()
