local overlay = nil
local closeOverlayHotkey
local omniShortcuts = {
  { key = "⌥ 1–9", name = "Ir ao workspace" },
  { key = "⌥⇧ 1–9", name = "Enviar janela ao workspace" },
  { key = "⌥⇧ Tab", name = "Mover workspace ao outro monitor" },
  { key = "⌥⇧ O", name = "Alternar Overview" },
  { key = "⌥⇧ L", name = "Alternar Niri / Dwindle" },
  { key = "⌥ ← ↑ ↓ →", name = "Focar janela na direção" },
  { key = "⌥⇧ ← ↑ ↓ →", name = "Mover janela na direção" },
  { key = "⌥ ↩", name = "Alternar tela cheia" },
  { key = "⌥⇧ R", name = "Trazer janelas flutuantes à frente" },
  { key = "⌥⇧ F", name = "Alternar largura total (Niri)" },
  { key = "⌥ `", name = "Alternar terminal Quake" },
}

local appShortcuts = {
  { key = "C", name = "Chrome", bundleID = "com.google.Chrome" },
  { key = "⇧C", name = "Visitante", bundleID = "com.google.Chrome" },
  { key = "G", name = "Gmail", bundleID = "com.google.Chrome.app.fmgjjmmmlfnkbppncabfkddbjimcfncm" },
  { key = "L", name = "Localhost", bundleID = "com.google.Chrome" },
  { key = "M", name = "Meet", bundleID = "com.google.Chrome.app.kjgfgldnnfoeklkmfkjfagphfepbbdan" },
  { key = "X", name = "X", bundleID = "com.google.Chrome.app.lodlkdfmihgonocnmddehnfgiljnadcf" },
  { key = "Y", name = "YouTube", bundleID = "com.google.Chrome.app.agimnkijcaahngcdmfeangaknmldooml" },
  { key = "F", name = "Finder", bundleID = "com.apple.finder" },
  { key = "H", name = "ChatGPT", bundleID = "com.openai.codex" },
  { key = "K", name = "Slack", bundleID = "com.tinyspeck.slackmacgap" },
  { key = "T", name = "Herdr", bundleID = "dev.herdr.app" },
  { key = "V", name = "VS Code", bundleID = "com.microsoft.VSCode" },
  { key = "S", name = "Spotify", bundleID = "com.spotify.client" },
  { key = "W", name = "WhatsApp", bundleID = "net.whatsapp.WhatsApp" },
}

local function showOverlay()
  if overlay or not closeOverlayHotkey:enable() then
    return
  end

  local screenFrame = hs.mouse.getCurrentScreen():frame()
  local width, height = 696, 444
  local scale = math.min(1, (screenFrame.w - 24) / width, (screenFrame.h - 24) / height)
  local panelWidth, panelHeight = width * scale, height * scale

  overlay = hs.canvas.new({
    x = screenFrame.x + (screenFrame.w - panelWidth) / 2,
    y = screenFrame.y + (screenFrame.h - panelHeight) / 2,
    w = panelWidth,
    h = panelHeight,
  })
  overlay:level(hs.canvas.windowLevels.overlay)
  overlay:behavior({ "canJoinAllSpaces", "stationary", "fullScreenAuxiliary" })

  local colors = {
    background = { hex = "#14171C" },
    surface = { hex = "#1C2129" },
    border = { hex = "#373E4A" },
    text = { hex = "#F0F2F6" },
    muted = { hex = "#A6AFBD" },
    key = { hex = "#C5CFDF" },
  }
  local index = 0

  local function addElement(element)
    local frame = element.frame
    element.frame = { x = frame.x * scale, y = frame.y * scale, w = frame.w * scale, h = frame.h * scale }
    index = index + 1
    overlay[index] = element
  end

  local function label(value, frame, size, color, font, alignment)
    addElement({
      type = "text",
      text = value,
      textAlignment = alignment or "left",
      textColor = color,
      textFont = font or ".AppleSystemUIFont",
      textSize = size * scale,
      frame = frame,
    })
  end

  local headingFont = "HelveticaNeue-Medium"
  local keyFont = "Menlo-Regular"

  addElement({
    type = "rectangle",
    action = "strokeAndFill",
    fillColor = colors.background,
    strokeColor = colors.border,
    strokeWidth = scale,
    roundedRectRadii = { xRadius = 16 * scale, yRadius = 16 * scale },
    frame = { x = 0, y = 0, w = width, h = height },
  })
  label("Esc para fechar", { x = width - 144, y = 24, w = 120, h = 19 }, 12, colors.muted, nil, "right")

  local omniX, omniWidth = 262, width - 286
  local keyWidth = 100
  label("OmniWM", { x = omniX, y = 20, w = 180, h = 26 }, 17, colors.text, headingFont)
  for row, shortcut in ipairs(omniShortcuts) do
    local y = 58 + (row - 1) * 32
    label(shortcut.name, { x = omniX, y = y, w = omniWidth - keyWidth - 12, h = 20 }, 13, colors.text)
    label(shortcut.key, { x = omniX + omniWidth - keyWidth, y = y, w = keyWidth, h = 20 },
      12, colors.key, keyFont, "right")
  end

  local appX, appWidth = 30, 190
  addElement({
    type = "rectangle",
    action = "fill",
    fillColor = colors.surface,
    roundedRectRadii = { xRadius = 12 * scale, yRadius = 12 * scale },
    frame = { x = 14, y = 12, w = appWidth + 32, h = height - 24 },
  })
  label("Caps + tecla", { x = appX, y = 20, w = appWidth, h = 26 }, 17, colors.text, headingFont)

  for row, shortcut in ipairs(appShortcuts) do
    local y = 53 + (row - 1) * 27
    local icon = hs.image.imageFromAppBundle(shortcut.bundleID)
    if icon then
      addElement({
        type = "image",
        image = icon,
        imageScaling = "scaleProportionally",
        frame = { x = appX, y = y, w = 18, h = 18 },
      })
    end
    label(shortcut.name, { x = appX + 26, y = y + 1, w = appWidth - 58, h = 18 }, 12, colors.text)
    label(shortcut.key, { x = appX + appWidth - 28, y = y + 1, w = 28, h = 18 },
      12, colors.key, keyFont, "right")
  end

  overlay:show()
end

local function hideOverlay()
  closeOverlayHotkey:disable()
  if overlay then
    overlay:delete()
    overlay = nil
  end
end

closeOverlayHotkey = hs.hotkey.new({}, "escape", hideOverlay)
capsOverlayHotkey = hs.hotkey.bind({ "cmd", "alt", "ctrl", "shift" }, "/", showOverlay)

local event = hs.eventtap.event
local keycodes = hs.keycodes.map
local masks = event.rawFlagMasks
local optionMask = masks.deviceLeftAlternate | masks.deviceRightAlternate
local shiftMask = masks.deviceLeftShift | masks.deviceRightShift
local workspaceModifierMask = optionMask | shiftMask
local modifierMasks = {
  [keycodes.alt] = masks.deviceLeftAlternate,
  [keycodes.rightalt] = masks.deviceRightAlternate,
  [keycodes.cmd] = masks.deviceLeftCommand,
  [keycodes.rightcmd] = masks.deviceRightCommand,
  [keycodes.ctrl] = masks.deviceLeftControl,
  [keycodes.rightctrl] = masks.deviceRightControl,
  [keycodes.shift] = masks.deviceLeftShift,
  [keycodes.rightshift] = masks.deviceRightShift,
  [keycodes.fn] = masks.secondaryFn,
}
local keypadDigits = {}
for digit = 1, 9 do
  keypadDigits[keycodes["pad" .. digit]] = keycodes[tostring(digit)]
end

local heldModifiers = 0
local translatedDigits = {}
omniNumpadTap = hs.eventtap.new({ event.types.flagsChanged, event.types.keyDown, event.types.keyUp }, function(input)
  local keycode = input:getKeyCode()
  local eventType = input:getType()

  -- macOS drops modifiers from the other keyboard on separate numpad events.
  if eventType == event.types.flagsChanged then
    local mask = modifierMasks[keycode]
    if mask then
      heldModifiers = (heldModifiers & ~mask) | (input:rawFlags() & mask)
    end
    return false
  end

  local digit = keypadDigits[keycode]
  if eventType == event.types.keyUp then
    local translated = translatedDigits[keycode]
    translatedDigits[keycode] = nil
    return translated == true
  end
  if translatedDigits[keycode] then
    return true
  end
  if not digit or heldModifiers & optionMask == 0 or heldModifiers & ~workspaceModifierMask ~= 0
    or not hs.application.get("com.barut.OmniWM") then
    return false
  end

  local modifiers = heldModifiers & shiftMask ~= 0 and { "alt", "shift" } or { "alt" }
  translatedDigits[keycode] = true
  return true, { event.newKeyEvent(modifiers, digit, true), event.newKeyEvent(modifiers, digit, false) }
end):start()
