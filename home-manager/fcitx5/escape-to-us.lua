local fcitx = require("fcitx")
local ESCAPE = 0xff1b

---@diagnostic disable-next-line: lowercase-global
function escapeToUS(sym, state, release)
  -- Switch to US on an unmodified Escape press.
  if sym == ESCAPE and state == 0 and not release then
    if fcitx.currentInputMethod() == "hazkey" or fcitx.currentInputMethod() == "mozc" then
      fcitx.setCurrentInputMethod("keyboard-us")
    end
  end

  -- Preserve the original key event.
  return false
end

fcitx.watchEvent(fcitx.EventType.KeyEvent, "escapeToUS")
