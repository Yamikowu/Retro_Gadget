-- ==========================================================
-- screen_display.lua
-- VideoChip 螢幕顯示 (顯示當前 Mode/Bank/Pattern)
-- ==========================================================

local screen = {}
local config = nil
local utils = nil

function screen.init(cfg, u)
  config = cfg
  utils = u
end

-- 繪製主要資訊顯示
function screen.draw()
  local vc = config.vchip
  if not vc then return end
  
  -- 清空螢幕 (黑色背景)
  vc:Clear(color.black)
  
  -- 取得系統字型
  local font = gdt.ROM.System.SpriteSheets.StandardFont
  if not font then
    log("Font not found!")
    return
  end
  
  local mode = config.state.currentMode
  local modeName = utils.modeName(mode)
  local bankName = utils.bankName(config.state.currentBank)
  local pattern = config.state.patternIndex
  
  -- 標題：當前 Mode (大字)
  vc:DrawText(vec2(5, 5), font, "MODE: " .. modeName, color.yellow, color.clear)
  
  -- Bank 資訊
  vc:DrawText(vec2(5, 20), font, "Bank: " .. bankName, color.cyan, color.clear)
  
  -- Pattern 資訊
  vc:DrawText(vec2(5, 35), font, "Pattern: " .. pattern, color.green, color.clear)
  
  -- 顯示 Modifier 狀態
  local y = 50
  if config.state.shiftHeld then
    vc:DrawText(vec2(5, y), font, "[SHIFT]", color.red, color.clear)
    y = y + 15
  end
  if config.state.eraseHeld then
    vc:DrawText(vec2(5, y), font, "[ERASE]", color.red, color.clear)
    y = y + 15
  end
  
  -- Transport 狀態
  y = y + 5
  local status = ""
  if config.state.isPlaying then
    status = status .. "[PLAY] "
  end
  if config.state.isRecording then
    status = status .. "[REC] "
  end
  if status ~= "" then
    vc:DrawText(vec2(5, y), font, status, color.white, color.clear)
  end
  
  -- Mode-specific 資訊
  y = y + 20
  if mode == config.MODE.TEMPO then
    -- 顯示 TEMPO 設定
    local ts = config.state.tempoSettings
    local quantNames = { "Off", "1/4", "1/8", "1/16" }
    local swingNames = { "0%", "25%", "50%", "75%" }
    local noteRepeatNames = { "1/4", "1/8", "1/16", "1/32" }
    local metronomeNames = { "Off", "Low", "Mid", "High" }
    
    vc:DrawText(vec2(5, y), font, "--- TEMPO SETTINGS ---", color.yellow, color.clear)
    y = y + 12
    vc:DrawText(vec2(5, y), font, "Quantize: " .. quantNames[ts.quantize + 1], color.white, color.clear)
    y = y + 10
    vc:DrawText(vec2(5, y), font, "Swing: " .. swingNames[ts.swing + 1], color.white, color.clear)
    y = y + 10
    vc:DrawText(vec2(5, y), font, "NoteRpt: " .. noteRepeatNames[ts.noteRepeat + 1], color.white, color.clear)
    y = y + 10
    vc:DrawText(vec2(5, y), font, "Metro: " .. metronomeNames[ts.metronome + 1], color.white, color.clear)
    
  elseif mode == config.MODE.STEP then
    -- 顯示 STEP 資訊
    vc:DrawText(vec2(5, y), font, "Step Editor", color.white, color.clear)
    y = y + 12
    vc:DrawText(vec2(5, y), font, "Page: " .. config.state.stepPage .. "/" .. config.state.pages, color.white, color.clear)
    
  elseif mode == config.MODE.SAMPLE or mode == config.MODE.SOUND then
    -- 顯示選中的 Pad
    vc:DrawText(vec2(5, y), font, "Selected Pad: " .. config.state.selectedPad, color.white, color.clear)
    
  elseif mode == config.MODE.KEYS then
    -- KEYS Mode: 顯示選中的 Pad
    vc:DrawText(vec2(5, y), font, "Sel Pad: " .. config.state.selectedPad, color.white, color.clear)
  end
  
  -- KEYS Mode: 右下角顯示 Bank 音量 + 選中 Pad 的音量
  if mode == config.MODE.KEYS then
    local screenW = vc.Width or 128
    local screenH = vc.Height or 128
    
    -- Bank (Group) Volume - 白色
    local bankVol = config.state.groupVol[config.state.currentBank] or 1.0
    local bankPercent = math.floor(bankVol * 100 + 0.5)
    local bankText = "Bnk:" .. bankPercent .. "%"
    vc:DrawText(vec2(screenW - 50, screenH - 25), font, bankText, color.white, color.clear)
    
    -- Pad (Sample) Volume - 橘色 (自訂顏色，因為沒有內建 color.orange)
    local padPercent = math.floor(config.state.selectedPadVolume * 100 + 0.5)
    local padText = "Pad:" .. padPercent .. "%"
    vc:DrawText(vec2(screenW - 50, screenH - 12), font, padText, Color(255, 165, 0), color.clear)
  end
end

return screen
