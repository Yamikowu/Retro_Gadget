-- ==========================================================
-- mode_handlers.lua
-- 各 Mode 的 Pad 行為處理
-- 根據 Structure.md 的規格實作
-- ==========================================================

local modes = {}
local config = nil
local ui = nil
local audio = nil

function modes.init(cfg, uiMgr, audioEngine)
  config = cfg
  ui = uiMgr
  audio = audioEngine
end

-- ========== KEYS Mode ==========
function modes.handleKeysModePadDown(pad, isShift)
  if isShift then
    -- SHIFT + Pad: 選擇 Pad (用於 Knob1 音量控制)
    config.state.selectedPad = pad
    -- 同步讀取該 Pad 的音量到 selectedPadVolume (用於螢幕顯示)
    local bank = config.state.currentBank
    config.state.selectedPadVolume = config.data.padVol[bank][pad] or 1.0
    log("Selected Pad: " .. pad .. " Vol: " .. string.format("%.0f%%", config.state.selectedPadVolume * 100))
    ui.markLedsDirty()
  else
    -- Pad: 觸發對應 sample
    audio.playSample(config.state.currentBank, pad)
  end
end

function modes.handleKeysModePadUp(pad)
  local params = config.data.padParams[config.state.currentBank][pad]
  if params.playMode == "gate" then
    -- Gate 模式：放開時停止聲音
    audio.stopPad(config.state.currentBank, pad)
  end
end

-- ========== STEP Mode ==========
function modes.handleStepModePadDown(pad, isShift)
  local step = pad + 1
  local cell = config.data.patternSteps[config.state.patternIndex][config.state.currentBank][step]
  
  if isShift then
    -- SHIFT + Pad: Toggle Accent
    cell.accent = not cell.accent
  else
    -- Pad: Toggle step on/off
    cell.on = not cell.on
  end
  ui.markLedsDirty()
end

-- ========== MAIN Mode ==========
function modes.handleMainModePadDown(pad)
  -- Quick Pattern Select (Pad 0-15 對應 Pattern 1-16)
  config.state.patternIndex = pad + 1
  ui.markLedsDirty()
end

-- ========== TEMPO Mode ==========
function modes.handleTempoModePadDown(pad)
  local ts = config.state.tempoSettings
  
  if pad >= 0 and pad <= 3 then
    -- Quantize: Off / 1/4 / 1/8 / 1/16
    ts.quantize = pad
  elseif pad >= 4 and pad <= 7 then
    -- Swing: 0% / 25% / 50% / 75%
    ts.swing = pad - 4
  elseif pad >= 8 and pad <= 11 then
    -- Note Repeat: 1/4 / 1/8 / 1/16 / 1/32
    ts.noteRepeat = pad - 8
  elseif pad >= 12 and pad <= 15 then
    -- Metronome: Off / Low / Mid / High
    ts.metronome = pad - 12
  end
  ui.markLedsDirty()
end

-- ========== SAMPLE Mode ==========
function modes.handleSampleModePadDown(pad, isShift)
  if isShift then
    -- SHIFT + Pad: Assign current sample to Pad N
    -- TODO: 需要有 currentSample 的概念
  else
    -- Pad: Select sample slot
    config.state.selectedPad = pad
  end
  ui.markLedsDirty()
end

-- ========== SOUND Mode ==========
function modes.handleSoundModePadDown(pad, isShift)
  if isShift then
    -- SHIFT + Pad: Secondary layer
    -- TODO: 進階功能
  else
    -- Pad: Select parameter tab
    config.state.selectedPad = pad
  end
  ui.markLedsDirty()
end

-- ========== FX Mode ==========
function modes.handleFXModePadDown(pad)
  if pad == 0 then
    -- Stutter 1/8
    -- TODO: 實作 FX
  elseif pad == 1 then
    -- Stutter 1/16
  elseif pad == 2 then
    -- Gate
  elseif pad == 3 then
    -- Tremolo
  elseif pad == 4 then
    -- Pitch Up
  elseif pad == 5 then
    -- Pitch Down
  elseif pad == 6 then
    -- Reverse
  elseif pad == 7 then
    -- Duck Trigger (Manual Sidechain)
    audio.triggerSidechain()
  end
end

-- ========== Unified Pad Handler ==========
function modes.handlePadDown(pad)
  local mode = config.state.currentMode
  
  if mode == config.MODE.KEYS then
    modes.handleKeysModePadDown(pad, config.state.shiftHeld)
  elseif mode == config.MODE.STEP then
    modes.handleStepModePadDown(pad, config.state.shiftHeld)
  elseif mode == config.MODE.MAIN then
    modes.handleMainModePadDown(pad)
  elseif mode == config.MODE.TEMPO then
    modes.handleTempoModePadDown(pad)
  elseif mode == config.MODE.SAMPLE then
    modes.handleSampleModePadDown(pad, config.state.shiftHeld)
  elseif mode == config.MODE.SOUND then
    modes.handleSoundModePadDown(pad, config.state.shiftHeld)
  elseif mode == config.MODE.FX then
    modes.handleFXModePadDown(pad)
  end
end

function modes.handlePadUp(pad)
  if config.state.currentMode == config.MODE.KEYS then
    modes.handleKeysModePadUp(pad)
  end
end

-- ========== Erase Layer ==========
function modes.handleErasePadDown(pad)
  local mode = config.state.currentMode
  
  if mode == config.MODE.STEP then
    -- STEP Mode 不使用 Erase (根據 Structure.md)
    return
    
  elseif mode == config.MODE.KEYS then
    -- 停止該 Pad 的聲音
    audio.stopPad(config.state.currentBank, pad)
    log("Stop Pad: Bank " .. config.state.currentBank .. " Pad " .. pad)
    
  elseif mode == config.MODE.SAMPLE then
    -- 清除 Sample Mapping
    config.data.bankSamples[config.state.currentBank][pad] = nil
    ui.markLedsDirty()
    
  elseif mode == config.MODE.SOUND then
    -- 重設參數為預設值
    config.data.padParams[config.state.currentBank][pad] = {
      playMode = "oneshot",
      pitch = 1.0,
      attack = 0.0,
      release = 0.0
    }
    ui.markLedsDirty()
  end
end

return modes
