-- ==========================================================
-- input_handler.lua
-- 按鍵輸入處理 (LedButton + Keyboard + Knob/Slider)
-- ==========================================================

local input = {}
local config = nil
local ui = nil
local modes = nil
local utils = nil

function input.init(cfg, uiMgr, modeHandlers, u)
  config = cfg
  ui = uiMgr
  modes = modeHandlers
  utils = u
end

-- ========== Mode Switching ==========
local function setMode(newMode, isTemporary)
  if config.state.currentMode ~= newMode then
    if isTemporary then
      config.state.prevMode = config.state.currentMode
    else
      config.state.prevMode = nil
    end
    
    local oldModeName = utils.modeName(config.state.currentMode)
    local newModeName = utils.modeName(newMode)
    
    config.state.currentMode = newMode
    ui.markLedsDirty()
    
    log("Mode: " .. oldModeName .. " -> " .. newModeName .. (isTemporary and " (TEMP)" or ""))
  end
end

local function returnFromTempFX()
  if config.state.prevMode ~= nil then
    config.state.currentMode = config.state.prevMode
    config.state.prevMode = nil
    ui.markLedsDirty()
  end
end

local function setBank(bank)
  bank = utils.clamp(bank, 1, 4)
  if config.state.currentBank ~= bank then
    local oldBank = utils.bankName(config.state.currentBank)
    local newBank = utils.bankName(bank)
    
    config.state.currentBank = bank
    ui.markLedsDirty()
    
    log("Bank: " .. oldBank .. " -> " .. newBank)
  end
end

-- ========== Transport Actions ==========
local function actionPlayToggle()
  config.state.isPlaying = not config.state.isPlaying
  ui.markLedsDirty()
end

local function actionStopAndReset()
  config.state.isPlaying = false
  ui.markLedsDirty()
end

local function actionRecordToggle()
  config.state.isRecording = not config.state.isRecording
  ui.markLedsDirty()
end

-- ========== Pattern Navigation (Global: SHIFT + -/+) ==========
local function actionPatternPrev()
  local oldIdx = config.state.patternIndex
  local idx = utils.clamp(config.state.patternIndex - 1, 1, config.state.patternsCount)
  config.state.patternIndex = idx
  ui.markLedsDirty()
  
  if oldIdx ~= idx then
    log("Pattern: " .. oldIdx .. " -> " .. idx)
  end
end

local function actionPatternNext()
  local oldIdx = config.state.patternIndex
  local idx = utils.clamp(config.state.patternIndex + 1, 1, config.state.patternsCount)
  config.state.patternIndex = idx
  ui.markLedsDirty()
  
  if oldIdx ~= idx then
    log("Pattern: " .. oldIdx .. " -> " .. idx)
  end
end

-- ========== Mode-specific -/+ Actions ==========
local function actionPrev()
  local mode = config.state.currentMode
  
  if mode == config.MODE.MAIN or mode == config.MODE.KEYS then
    -- Group -
    setBank(config.state.currentBank - 1)
    
  elseif mode == config.MODE.STEP then
    -- StepPage -
    if config.state.pages > 1 then
      local sp = utils.clamp(config.state.stepPage - 1, 1, config.state.pages)
      config.state.stepPage = sp
      ui.markLedsDirty()
    end
  end
  -- SAMPLE/SOUND/TEMPO: Placeholder
end

local function actionNext()
  local mode = config.state.currentMode
  
  if mode == config.MODE.MAIN or mode == config.MODE.KEYS then
    -- Group +
    setBank(config.state.currentBank + 1)
    
  elseif mode == config.MODE.STEP then
    -- StepPage +
    if config.state.pages > 1 then
      local sp = utils.clamp(config.state.stepPage + 1, 1, config.state.pages)
      config.state.stepPage = sp
      ui.markLedsDirty()
    end
  end
  -- SAMPLE/SOUND/TEMPO: Placeholder
end

-- ========== Button Down Handler ==========
-- 防止雙重觸發：記錄每個按鈕最後觸發的 frame
local lastButtonFrame = {}
local currentFrame = 0

function input.onButtonDown(id, source)
  -- 防止同一 frame 內重複觸發
  if lastButtonFrame[id] == currentFrame then
    return
  end
  lastButtonFrame[id] = currentFrame
  
  -- 1) Modifiers
  if id == config.BTN_SHIFT then
    config.state.shiftHeld = true
    ui.markLedsDirty()
    return
  end
  if id == config.BTN_ERASE then
    config.state.eraseHeld = true
    ui.markLedsDirty()
    return
  end
  
  -- 2) FX Hold 功能準備（不立即進入，等 ButtonUp 判斷）
  if id == config.BTN_FX then
    config.state.fxHeld = true
    config.state.fxPressTime = config.cpu.Time  -- 記錄按下時間
    return
  end
  
  -- 3) SHIFT + A/B/C/D => Bank select
  if config.state.shiftHeld then
    if id == config.PAD_BANK_A then setBank(1); return end
    if id == config.PAD_BANK_B then setBank(2); return end
    if id == config.PAD_BANK_C then setBank(3); return end
    if id == config.PAD_BANK_D then setBank(4); return end
  end
  
  -- 4) SHIFT + -/+ => Pattern ± (Global)
  if config.state.shiftHeld then
    if id == config.BTN_MINUS then
      actionPatternPrev()
      return
    end
    if id == config.BTN_PLUS then
      actionPatternNext()
      return
    end
  end
  
  -- 5) Transport
  if id == config.BTN_PLAY then
    if config.state.shiftHeld then
      actionStopAndReset()
    else
      actionPlayToggle()
    end
    return
  end
  
  if id == config.BTN_RECORD then
    actionRecordToggle()
    return
  end
  
  -- 6) Navigation (non-SHIFT)
  if id == config.BTN_MINUS then
    actionPrev()
    return
  end
  if id == config.BTN_PLUS then
    actionNext()
    return
  end
  
  -- 7) Mode switching (only when not holding SHIFT/ERASE, and not FX)
  if id ~= config.BTN_FX then
    local m = config.modeButtonToMode[id]
    if m ~= nil and (not config.state.shiftHeld) and (not config.state.eraseHeld) then
      setMode(m, false)
      return
    end
  end
  
  -- 8) Pads (0-15)
  if id >= 0 and id <= 15 then
    if config.state.eraseHeld then
      modes.handleErasePadDown(id)
    else
      modes.handlePadDown(id)
    end
    return
  end
end

-- ========== Button Up Handler ==========
function input.onButtonUp(id, source)
  -- Modifiers release
  if id == config.BTN_SHIFT then
    config.state.shiftHeld = false
    ui.markLedsDirty()
    return
  end
  if id == config.BTN_ERASE then
    config.state.eraseHeld = false
    ui.markLedsDirty()
    return
  end
  
  -- FX 按鈕放開：判斷是短按還是長按
  if id == config.BTN_FX then
    if config.state.fxHeld then
      local pressDuration = config.cpu.Time - (config.state.fxPressTime or 0)
      
      if pressDuration < 0.3 then
        -- 短按（< 0.3 秒）：切換到 FX Mode
        setMode(config.MODE.FX, false)
      else
        -- 長按：返回原 Mode
        returnFromTempFX()
      end
      
      config.state.fxHeld = false
      config.state.fxPressTime = nil
    end
    return
  end
  
  -- Pad up
  if id >= 0 and id <= 15 then
    modes.handlePadUp(id)
    return
  end
end

-- ========== Keyboard Event Handler (eventChannel1) ==========
function input.handleKeyboardEvent(sender, event)
  local name = event.InputName
  local id = config.keyboardMap[name]
  if id == nil then return end
  
  if event.ButtonDown then
    if config.data.kbHeld[name] then return end
    config.data.kbHeld[name] = true
    input.onButtonDown(id, "keyboard")
  elseif event.ButtonUp then
    config.data.kbHeld[name] = false
    input.onButtonUp(id, "keyboard")
  end
end

-- ========== Poll Physical LedButtons ==========
function input.pollLedButtons()
  for i = 0, 29 do
    local btn = config.buttons[i]
    if btn then
      if btn.ButtonDown then
        input.onButtonDown(i, "ledbutton")
      elseif btn.ButtonUp then
        input.onButtonUp(i, "ledbutton")
      end
    end
  end
end

-- ========== Poll Continuous Controls (Knobs/Sliders) ==========
local lastKnob0, lastKnob1, lastKnob2 = nil, nil, nil
local lastSlider0, lastSlider1 = nil, nil

function input.pollControls()
  -- Knob0: Selected Group Volume
  local k0 = config.KnobVolume.Value
  if lastKnob0 == nil or k0 ~= lastKnob0 then
    lastKnob0 = k0
    local v01 = utils.clamp((k0 + 100) / 200, 0.0, 1.0)
    config.state.groupVol[config.state.currentBank] = v01
  end
  
  -- Knob1: 
  -- KEYS Mode: 控制被選中 Pad 的音量
  -- 其他 Mode: BPM (原本功能)
  local k1 = config.KnobBPM.Value
  if lastKnob1 == nil or k1 ~= lastKnob1 then
    lastKnob1 = k1
    local t = utils.clamp((k1 + 100) / 200, 0.0, 1.0)
    
    if config.state.currentMode == config.MODE.KEYS then
      -- KEYS Mode: 控制選中 Pad 的音量 (儲存到 padVol)
      local bank = config.state.currentBank
      local pad = config.state.selectedPad
      config.data.padVol[bank][pad] = t
      config.state.selectedPadVolume = t  -- 儲存音量值用於螢幕顯示
      
      -- 立即更新正在播放的 channel 音量
      local ch = ((bank - 1) * 16 + pad) % config.audio.ChannelsCount
      local gv = config.state.groupVol[bank] or 1.0
      local vol0_100 = math.floor(utils.clamp(gv * t, 0.0, 1.0) * 100 + 0.5)
      config.audio:SetChannelVolume(vol0_100, ch)
    else
      -- 其他 Mode: BPM
      local bpm = math.floor(utils.lerp(60, 200, t) + 0.5)
      -- TODO: 實際設定 BPM
    end
  end
  
  -- Knob2: Metronome Level
  local k2 = config.KnobMetronome.Value
  if lastKnob2 == nil or k2 ~= lastKnob2 then
    lastKnob2 = k2
    config.state.metronomeLevel = utils.clamp((k2 + 100) / 200, 0.0, 1.0)
  end
  
  -- Slider0: Sidechain Depth
  local s0 = config.SliderSidechain.Value
  if lastSlider0 == nil or s0 ~= lastSlider0 then
    lastSlider0 = s0
    config.state.sidechainDepth = utils.clamp(s0 / 100, 0.0, 1.0)
  end
  
  -- Slider1: Master Volume
  local s1 = config.SliderMaster.Value
  if lastSlider1 == nil or s1 ~= lastSlider1 then
    lastSlider1 = s1
    config.state.masterVol = utils.clamp(s1 / 100, 0.0, 1.0)
  end
  
  -- 增加 frame counter（用於防止雙重觸發）
  currentFrame = currentFrame + 1
end

return input
