-- ==========================================================
-- ui_manager.lua
-- LED 指示燈管理與 UI 更新
-- ==========================================================

local ui = {}
local config = nil

function ui.init(cfg)
  config = cfg
end

-- 設定單顆 LED
local function setLed(i, on)
  local btn = config.buttons[i]
  if not btn then return end
  if btn.LedState ~= on then
    btn.LedState = on
  end
end

-- 刷新所有 LED (根據目前狀態)
function ui.refreshLeds()
  -- 1) 全部關閉
  for i = 0, 29 do
    setLed(i, false)
  end
  
  -- 2) Mode 指示燈
  for btnId, mode in pairs(config.modeButtonToMode) do
    if mode == config.state.currentMode then
      setLed(btnId, true)
    end
  end
  
  -- 3) Shift / Erase 指示燈
  setLed(config.BTN_SHIFT, config.state.shiftHeld)
  setLed(config.BTN_ERASE, config.state.eraseHeld)
  
  -- 4) Bank 指示燈 (A/B/C/D 對應 Pad 12-15)
  setLed(config.PAD_BANK_A, config.state.currentBank == 1)
  setLed(config.PAD_BANK_B, config.state.currentBank == 2)
  setLed(config.PAD_BANK_C, config.state.currentBank == 3)
  setLed(config.PAD_BANK_D, config.state.currentBank == 4)
  
  -- 5) Play/Record LED 同步
  setLed(config.BTN_PLAY, config.state.isPlaying)
  setLed(config.BTN_RECORD, config.state.isRecording)
  
  -- 5) Mode-specific Pad 指示燈
  local mode = config.state.currentMode
  
  if mode == config.MODE.STEP then
    -- STEP Mode: 顯示 Step 開/關
    for s = 1, config.state.stepsPerPage do
      local pad = s - 1
      local cell = config.data.patternSteps[config.state.patternIndex][config.state.currentBank][s]
      setLed(pad, cell.on)
    end
    
  elseif mode == config.MODE.KEYS then
    -- KEYS Mode: 顯示目前按住的 Pad + 選中的 Pad 恆亮
    setLed(config.state.selectedPad, true)  -- 選中的 Pad 恆亮
    for pad = 0, 15 do
      local btn = config.buttons[pad]
      if btn and btn.ButtonState then
        setLed(pad, true)  -- 正在按的 Pad 也亮
      end
    end
    
  elseif mode == config.MODE.TEMPO then
    -- TEMPO Mode: 顯示設定 (Quantize/Swing/NoteRepeat/Metronome)
    local ts = config.state.tempoSettings
    setLed(ts.quantize, true)           -- Pad 0-3
    setLed(4 + ts.swing, true)          -- Pad 4-7
    setLed(8 + ts.noteRepeat, true)     -- Pad 8-11
    setLed(12 + ts.metronome, true)     -- Pad 12-15
    
  elseif mode == config.MODE.MAIN then
    -- MAIN Mode: 顯示目前 Pattern (1-16 對應 Pad 0-15)
    if config.state.patternIndex >= 1 and config.state.patternIndex <= 16 then
      setLed(config.state.patternIndex - 1, true)
    end
    
  elseif mode == config.MODE.SAMPLE or mode == config.MODE.SOUND then
    -- SAMPLE/SOUND Mode: 顯示選中的 Pad
    setLed(config.state.selectedPad, true)
  end
  
  config.state.ledsDirty = false
end

-- 標記 LED 需要刷新
function ui.markLedsDirty()
  config.state.ledsDirty = true
end

-- 定時刷新 LED (避免每 frame 都更新)
function ui.update(deltaTime)
  config.state.ledRefreshTimer = config.state.ledRefreshTimer + deltaTime
  local interval = 1.0 / config.state.LED_REFRESH_HZ
  
  if config.state.ledsDirty and config.state.ledRefreshTimer >= interval then
    ui.refreshLeds()
    config.state.ledRefreshTimer = 0.0
  end
end

return ui
