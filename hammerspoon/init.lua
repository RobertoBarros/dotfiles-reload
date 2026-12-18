local overlay = nil
local shortcutGroups = {
  apps = {
    { key = "C", name = "Chrome", bundleID = "com.google.Chrome" },
    { key = "⇧C", name = "Visitante", bundleID = "com.google.Chrome" },
    { key = "G", name = "Gmail", bundleID = "com.google.Chrome.app.fmgjjmmmlfnkbppncabfkddbjimcfncm" },
    { key = "L", name = "Localhost", bundleID = "com.google.Chrome" },
    { key = "M", name = "Meet", bundleID = "com.google.Chrome.app.kjgfgldnnfoeklkmfkjfagphfepbbdan" },
    { key = "X", name = "X", bundleID = "com.google.Chrome.app.lodlkdfmihgonocnmddehnfgiljnadcf" },
    { key = "Y", name = "YouTube", bundleID = "com.google.Chrome.app.agimnkijcaahngcdmfeangaknmldooml" },
  },
  tools = {
    { key = "F", name = "Finder", bundleID = "com.apple.finder" },
    { key = "H", name = "ChatGPT", bundleID = "com.openai.codex" },
    { key = "K", name = "Slack", bundleID = "com.tinyspeck.slackmacgap" },
    { key = "T", name = "Herdr", bundleID = "dev.herdr.app" },
    { key = "V", name = "VS Code", bundleID = "com.microsoft.VSCode" },
  },
  media = {
    { key = "S", name = "Spotify", bundleID = "com.spotify.client" },
    { key = "W", name = "WhatsApp", bundleID = "net.whatsapp.WhatsApp" },
  },
}

local managementGroups = {
  {
    title = "WORKSPACES  ·  1–9 TAMBÉM NO NUMPAD",
    shortcuts = {
      { key = "⌥ 1–9", name = "Ir ao workspace" },
      { key = "⌥⇧ 1–9", name = "Enviar janela ao workspace" },
      { key = "⌃⌥ Tab", name = "Alternar com o workspace anterior" },
      { key = "⌃⌥⇧ ↑ / ↓", name = "Janela → workspace acima / abaixo" },
      { key = "⌃⌥⇧ PgUp / PgDn", name = "Coluna → workspace vizinho (Niri)" },
    },
  },
  {
    title = "JANELAS",
    shortcuts = {
      { key = "⌥ ← ↑ ↓ →", name = "Focar janela na direção" },
      { key = "⌥⇧ ← ↑ ↓ →", name = "Mover janela na direção" },
      { key = "⌥ Tab", name = "Focar a última janela usada" },
      { key = "⌥ ↩", name = "Alternar tela cheia do OmniWM" },
      { key = "⌥⇧ R", name = "Trazer janelas flutuantes à frente" },
      { key = "⌥⌘ Z / ⌥⇧⌘ Z", name = "Desfazer / refazer" },
    },
  },
  {
    title = "MONITORES E OVERVIEW",
    shortcuts = {
      { key = "⌥⇧ Tab", name = "Mover workspace ao outro monitor" },
      { key = "⌃⌘ Tab", name = "Focar o próximo monitor" },
      { key = "⌃⌘ `", name = "Focar o último monitor ativo" },
      { key = "⌥⇧ O", name = "Abrir / fechar o Overview" },
    },
  },
  {
    title = "COLUNAS NO NIRI",
    shortcuts = {
      { key = "⌃⌥ 1–9", name = "Focar coluna pelo número" },
      { key = "⌥ Home / End", name = "Focar primeira / última coluna" },
      { key = "⌃⌥ Home / End", name = "Mover coluna para início / fim" },
      { key = "⌥ T", name = "Alternar abas da coluna" },
      { key = "⌥⇧ F", name = "Alternar largura total" },
      { key = "⌃⌥ F", name = "Expandir para a largura disponível" },
    },
  },
  {
    title = "LAYOUT E TAMANHO",
    shortcuts = {
      { key = "⌥⇧ L", name = "Alternar Niri / Dwindle" },
      { key = "⌃⌥⇧ ← / →", name = "Mover coluna ou grupo" },
      { key = "⌥ , / .", name = "Tamanho predefinido anterior / próximo" },
      { key = "⌥ − / =", name = "Diminuir / aumentar largura (Niri)" },
      { key = "⌥⇧ − / =", name = "Diminuir / aumentar altura (Niri)" },
      { key = "⌃⌥ R", name = "Restaurar altura da janela (Niri)" },
      { key = "⌥⇧ B", name = "Equilibrar tamanhos" },
    },
  },
  {
    title = "FERRAMENTAS DO OMNIWM",
    shortcuts = {
      { key = "⌃⌥ Espaço", name = "Abrir paleta de comandos" },
      { key = "⌃⌥ M", name = "Abrir Menu Anywhere" },
      { key = "⌥ `", name = "Abrir / fechar o terminal Quake" },
    },
  },
}

local function showOverlay()
  local screenFrame = hs.mouse.getCurrentScreen():frame()
  local width = 1120
  local height = 570

  overlay = hs.canvas.new({
    x = screenFrame.x + (screenFrame.w - width) / 2,
    y = screenFrame.y + (screenFrame.h - height) / 2,
    w = width,
    h = height,
  })

  overlay:level(hs.canvas.windowLevels.overlay)
  overlay:behavior({ "canJoinAllSpaces", "stationary", "fullScreenAuxiliary" })
  overlay[1] = {
    type = "rectangle",
    action = "strokeAndFill",
    fillColor = { red = 0.035, green = 0.045, blue = 0.05, alpha = 0.985 },
    strokeColor = { white = 1, alpha = 0.16 },
    strokeWidth = 1,
    roundedRectRadii = { xRadius = 14, yRadius = 14 },
  }
  overlay[2] = {
    type = "text",
    text = "Atalhos do OmniWM",
    textColor = { white = 1 },
    textFont = ".AppleSystemUIFont",
    textSize = 20,
    frame = { x = 24, y = 18, w = 300, h = 30 },
  }
  overlay[3] = {
    type = "text",
    text = "Caps + ?  ·  Segure para consultar",
    textAlignment = "right",
    textColor = { white = 0.68 },
    textFont = ".AppleSystemUIFont",
    textSize = 12,
    frame = { x = width - 250 - 24, y = 24, w = 250, h = 18 },
  }

  local elementIndex = 4

  local function addElement(element)
    overlay[elementIndex] = element
    elementIndex = elementIndex + 1
  end

  local function addAppRow(title, shortcuts, titleY)
    addElement({
      type = "text",
      text = title,
      textColor = { white = 0.72 },
      textFont = ".AppleSystemUIFont",
      textSize = 10,
      frame = { x = 27, y = titleY, w = width - 54, h = 16 },
    })

    local gap = 8
    local cardWidth = (width - 48 - (gap * 6)) / 7

    for index, shortcut in ipairs(shortcuts) do
      local x = 24 + ((index - 1) * (cardWidth + gap))
      local rowY = titleY + 18
      local icon = hs.image.imageFromAppBundle(shortcut.bundleID)

      addElement({
        type = "rectangle",
        action = "strokeAndFill",
        fillColor = { white = 1, alpha = 0.045 },
        strokeColor = { white = 1, alpha = 0.07 },
        strokeWidth = 1,
        roundedRectRadii = { xRadius = 8, yRadius = 8 },
        frame = { x = x, y = rowY, w = cardWidth, h = 34 },
      })

      if icon then
        addElement({
          type = "image",
          image = icon,
          imageScaling = "scaleProportionally",
          frame = { x = x + 6, y = rowY + 4, w = 26, h = 26 },
        })
      end

      addElement({
        type = "rectangle",
        action = "fill",
        fillColor = { white = 0.96, alpha = 1 },
        roundedRectRadii = { xRadius = 5, yRadius = 5 },
        frame = { x = x + 38, y = rowY + 5, w = 32, h = 24 },
      })
      addElement({
        type = "text",
        text = shortcut.key,
        textAlignment = "center",
        textColor = { white = 0.08 },
        textFont = "Menlo-Bold",
        textSize = 14,
        frame = { x = x + 38, y = rowY + 7, w = 32, h = 20 },
      })
      addElement({
        type = "text",
        text = shortcut.name,
        textColor = { white = 0.74 },
        textFont = ".AppleSystemUIFont",
        textSize = 10,
        frame = { x = x + 77, y = rowY + 8, w = cardWidth - 82, h = 18 },
      })
    end
  end

  local utilityShortcuts = {}
  for _, shortcut in ipairs(shortcutGroups.tools) do
    table.insert(utilityShortcuts, shortcut)
  end
  for _, shortcut in ipairs(shortcutGroups.media) do
    table.insert(utilityShortcuts, shortcut)
  end

  addAppRow("CAPS + TECLA  ·  CHROME E WEB APPS", shortcutGroups.apps, 58)
  addAppRow("CAPS + TECLA  ·  FERRAMENTAS, MÍDIA E MENSAGENS", utilityShortcuts, 112)

  addElement({
    type = "rectangle",
    action = "fill",
    fillColor = { white = 1, alpha = 0.24 },
    frame = { x = 24, y = 170, w = width - 48, h = 1 },
  })
  addElement({
    type = "text",
    text = "ATALHOS DO OMNIWM  ·  ⌥ OPTION  ·  ⌃ CONTROL  ·  ⇧ SHIFT  ·  ⌘ COMMAND",
    textColor = { white = 0.72 },
    textFont = ".AppleSystemUIFont",
    textSize = 10,
    frame = { x = 27, y = 184, w = width - 54, h = 16 },
  })

  local groupGap = 16
  local columns = 3
  local groupWidth = (width - 48 - groupGap * (columns - 1)) / columns
  local keyWidth = 126

  for groupIndex, group in ipairs(managementGroups) do
    local column = (groupIndex - 1) % columns
    local row = math.floor((groupIndex - 1) / columns)
    local groupX = 24 + column * (groupWidth + groupGap)
    local groupY = 208 + row * 165

    addElement({
      type = "text",
      text = group.title,
      textColor = { white = 0.82 },
      textFont = ".AppleSystemUIFont",
      textSize = 11,
      frame = { x = groupX + 3, y = groupY, w = groupWidth - 6, h = 18 },
    })

    for shortcutIndex, shortcut in ipairs(group.shortcuts) do
      local rowY = groupY + 22 + (shortcutIndex - 1) * 23

      addElement({
        type = "rectangle",
        action = "fill",
        fillColor = { white = 0.94, alpha = 1 },
        roundedRectRadii = { xRadius = 4, yRadius = 4 },
        frame = { x = groupX, y = rowY, w = keyWidth, h = 19 },
      })
      addElement({
        type = "text",
        text = shortcut.key,
        textAlignment = "center",
        textColor = { white = 0.08 },
        textFont = "Menlo-Bold",
        textSize = 11,
        frame = { x = groupX, y = rowY + 2, w = keyWidth, h = 16 },
      })
      addElement({
        type = "text",
        text = shortcut.name,
        textColor = { white = 0.72 },
        textFont = ".AppleSystemUIFont",
        textSize = 11,
        frame = { x = groupX + keyWidth + 8, y = rowY + 2, w = groupWidth - keyWidth - 8, h = 16 },
      })
    end
  end

  overlay:show()
end

local function hideOverlay()
  if overlay then
    overlay:delete()
    overlay = nil
  end
end

capsOverlayHotkey = hs.hotkey.bind({ "cmd", "alt", "ctrl", "shift" }, "/", showOverlay, hideOverlay)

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
