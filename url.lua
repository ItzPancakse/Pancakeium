-- url.lua
-- url stuff yea

local glib = require("lgi").require("GLib")
local config = require("config")
 
local url = {}
 
function url.normalize(text)
  text = text:match("^%s*(.-)%s*$")
  if text == "" then return nil end
 
  if text:match("^%a+://") then
    return text
  end
 
  if text:find("%.") and not text:find("%s") then
    return "https://" .. text
  end
 
  local escaped = glib.uri_escape_string(text, nil, true)
  return config.search_engine_url:format(escaped)
end
 
return url
