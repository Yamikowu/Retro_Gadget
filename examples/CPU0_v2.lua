-- ==========================================================
-- EP-133 (KO2-ish) Controller for Retro Gadgets
-- 根據 Readme.md & Structure.md 規格重構
--
-- 3-layer input model:
--   Layer 1: Mode (toggle page)
--   Layer 2: Modifiers (hold) -> SHIFT + ERASE
--   Layer 3: Actions (pads/transport/etc.)
--
-- Mode List:
--   24 = MAIN
--   22 = KEYS
--   26 = SAMPLE
--   23 = SOUND
--   25 = TEMPO
--   27 = STEP (原 TIMING)
--   28 = FX (支援 Hold 暫時進入)
--
-- 變更紀錄 (相比 CPU0.lua):
--   1. TIMING -> STEP
--   2. FX Mode 支援 Hold 暫時進入功能
--   3. SHIFT + -/+ = Pattern ± (全域)
--   4. TEMPO Mode Pad 功能 (Quantize/Swing/NoteRepeat/Metronome)
--   5. 各 Mode 的 Pad 行為按照 Readme 規格實作
-- ==========================================================

-- ---------- Modules ----------
local cpu        = gdt.CPU0
local audio      = gdt.AudioChip0
local keyboard   = gdt.KeyboardChip0
local rom        = gdt.ROM
local vchip      = gdt.VideoChip0

local knob0      = gdt.Knob0
local knob1      = gdt.Knob1
local knob2      = gdt.Knob2
local slider0    = gdt.Slider0
local slider1    = gdt.Slider1

-- ---------- Buttons ----------
local buttons = {}
for i = 0, 29 do
  buttons[i] = gdt["LedButton" .. i]
end

-- ---------- Constants ----------
local MODE = {
  MAIN   = 1,
  KEYS   = 2,
  SAMPLE = 3,
  SOUND  = 4,  -- 原本是 SOUND = 6
  TEMPO  = 5,
  STEP   = 6,  -- 原本叫 TIMING
  FX     = 7
}

-- Mode buttons -> mode constant
local modeButtonToMode = {
  [24] = MODE.MAIN,
  [22] = MODE.KEYS,
  [26] = MODE.SAMPLE,
  [23] = MODE.SOUND,
  [25] = MODE.TEMPO,
  [27] = MODE.STEP,  -- 原本是 TIMING
  [28] = MODE.FX
}

-- Special buttons
local BTN_MINUS  = 16
local BTN_PLUS   = 17
local BTN_RECORD = 18
local BTN_PLAY   = 19
local BTN_SHIFT  = 20
local BTN_ERASE  = 29
local BTN_FX     = 28

-- Pads that represent A/B/C/D when used with SHIFT
local PAD_BANK_A = 12
local PAD_BANK_B = 13
local PAD_BANK_C = 14
local PAD_BANK_D = 15

-- ---------- State ----------
local currentMode = MODE.MAIN
local prevMode = nil  -- FX Hold 功能用

local shiftHeld = false
local eraseHeld = false
local fxHeld = false  -- 追蹤 FX 是否為 Hold 進入

local currentBank = 1 -- 1..4 (A..D)

-- 目前選擇的 Pad (用於 SOUND/SAMPLE 編輯)
local selectedPad = 0

-- Transport
local isPlaying = false
local isRecording = false

-- Sequencer
local STEPS_PER_PAGE = 16
local stepPage = 1
local pages = 1 -- MVP 1 page (16)

local patternIndex = 1
local patternsCount = 16

-- Pattern data: patternSteps[pattern][bank][step] = { on=true, vel=1.0, accent=false }
local patternSteps = {}

-- Sound params: padParams[bank][pad] = { playMode, pitch, attack, release }
local padParams = {}

-- TEMPO Mode Settings
local tempoSettings = {
  quantize = 3,      -- 0=Off, 1=1/4, 2=1/8, 3=1/16
  swing = 0,         -- 0=0%, 1=25%, 2=50%, 3=75%
  noteRepeat = 2,    -- 0=1/4, 1=1/8, 2=1/16, 3=1/32
  metronome = 0      -- 0=Off, 1=Low, 2=Mid, 3=High
}

-- Mixer params
local masterVol = 1.0
local metronomeLevel = 0.0
local groupVol = { 1.0, 1.0, 1.0, 1.0 }

-- Sidechain
local sidechainDepth = 0.0
local duckMul = 1.0
local duckRelease = 0.25

-- Voice allocation
local channelsCount = audio.ChannelsCount
local nextChannel = 0

-- Sample mapping: bankSamples[bank][pad] = AudioSample
local bankSamples = { {}, {}, {}, {} }

-- ---------- Utility ----------
local function clamp(x, a, b)
  if x < a then return a end
  if x > b then return b end
  return x
end

local function lerp(a, b, t)
  return a + (b - a) * t
end

local function bankName(bank)
  local names = { "A", "B", "C", "D" }
  return names[bank] or "?"
end

local function modeName(mode)
  local names = { "MAIN", "KEYS", "SAMPLE", "SOUND", "TEMPO", "STEP", "FX" }
  return names[mode] or "?"
end

local function allocChannel()
  local ch = nextChannel
  nextChannel = (nextChannel + 1) % channelsCount
  return ch
end

local function setChannelMix(ch, bank, baseVol01)
  local gv = groupVol[bank] or 1.0
  local vol01 = baseVol01 * gv * masterVol

  -- Sidechain: duck everything except bank 1
  if bank ~= 1 then
    vol01 = vol01 * duckMul
  end

  local vol0_100 = math.floor(clamp(vol01, 0.0, 1.0) * 100 + 0.5)
  audio:SetChannelVolume(vol0_100, ch)
end

local function triggerSidechain()
  local depth = clamp(sidechainDepth, 0.0, 1.0)
  duckMul = clamp(1.0 - depth, 0.0, 1.0)
end

-- Initialize tables
local function ensureTables()
  for p = 1, patternsCount do
    patternSteps[p] = patternSteps[p] or {}
    for b = 1, 4 do
      patternSteps[p][b] = patternSteps[p][b] or {}
      for s = 1, STEPS_PER_PAGE do
        patternSteps[p][b][s] = patternSteps[p][b][s] or { on = false, vel = 1.0, accent = false }
      end
    end
  end

  for b = 1, 4 do
    padParams[b] = padParams[b] or {}
    for pad = 0, 15 do
      if padParams[b][pad] == nil then
        padParams[b][pad] = {
          playMode = "oneshot",
          pitch = 1.0,
          attack = 0.0,
          release = 0.0
        }
      end
    end
  end
end

local function tryAutoMapSamples()
  if not rom or not rom.User or not rom.User.AudioSamples then return end
  local samples = rom.User.AudioSamples
  local idx = 0
  for b = 1, 4 do
    for pad = 0, 15 do
      if samples[idx] ~= nil then
        bankSamples[b][pad] = samples[idx]
      end
      idx = idx + 1
    end
  end
end

-- ---------- LED UI ----------
local ledsDirty = true
local ledRefreshTimer = 0.0
local LED_REFRESH_HZ = 30.0

local function setLed(i, on)
  local btn = buttons[i]
  if not btn then return end
  if btn.LedState ~= on then
    btn.LedState = on
  end
end

local function refreshLeds()
  -- 全部關閉
  for i = 0, 29 do
    setLed(i, false)
  end

  -- Mode 指示燈
  for btnId, m in pairs(modeButtonToMode) do
    if m == currentMode then
      setLed(btnId, true)
    end
  end

  -- Shift / Erase 指示燈
  setLed(BTN_SHIFT, shiftHeld)
  setLed(BTN_ERASE, eraseHeld)

  -- Bank 指示燈 (A/B/C/D on Pad 12..15)
  setLed(PAD_BANK_A, currentBank == 1)
  setLed(PAD_BANK_B, currentBank == 2)
  setLed(PAD_BANK_C, currentBank == 3)
  setLed(PAD_BANK_D, currentBank == 4)

  -- Mode-specific pad lights
  if currentMode == MODE.STEP then
    -- 顯示 Step 開/關狀態
    for s = 1, STEPS_PER_PAGE do
      local pad = s - 1
      local cell = patternSteps[patternIndex][currentBank][s]
      setLed(pad, cell.on)
    end
  elseif currentMode == MODE.KEYS then
    -- 顯示目前按住的 Pad
    for pad = 0, 15 do
      local btn = buttons[pad]
      if btn and btn.ButtonState then
        setLed(pad, true)
      end
    end
  elseif currentMode == MODE.TEMPO then
    -- 顯示 TEMPO 設定 (Quantize/Swing/NoteRepeat/Metronome)
    setLed(tempoSettings.quantize, true)      -- Pad 0-3: Quantize
    setLed(4 + tempoSettings.swing, true)     -- Pad 4-7: Swing
    setLed(8 + tempoSettings.noteRepeat, true) -- Pad 8-11: Note Repeat
    setLed(12 + tempoSettings.metronome, true) -- Pad 12-15: Metronome
  elseif currentMode == MODE.MAIN then
    -- 顯示目前 Pattern (0-15 對應 Pattern 1-16)
    if patternIndex >= 1 and patternIndex <= 16 then
      setLed(patternIndex - 1, true)
    end
  elseif currentMode == MODE.SAMPLE then
    -- 顯示目前選擇的 Pad
    setLed(selectedPad, true)
  elseif currentMode == MODE.SOUND then
    -- 顯示目前選擇的 Pad
    setLed(selectedPad, true)
  end

  ledsDirty = false
end

local function markLedsDirty()
  ledsDirty = true
end

-- ---------- Mode Switching ----------
local function setMode(newMode, isTemporary)
  if currentMode ~= newMode then
    if isTemporary then
      prevMode = currentMode
    else
      prevMode = nil
    end
    currentMode = newMode
    markLedsDirty()
  end
end

local function returnFromTempFX()
  if prevMode ~= nil then
    currentMode = prevMode
    prevMode = nil
    markLedsDirty()
  end
end

local function setBank(bank)
  bank = clamp(bank, 1, 4)
  if currentBank ~= bank then
    currentBank = bank
    markLedsDirty()
  end
end

-- ---------- Actions ----------
local function actionPlayToggle()
  isPlaying = not isPlaying
  markLedsDirty()
end

local function actionStopAndReset()
  isPlaying = false
  markLedsDirty()
end

local function actionRecordToggle()
  isRecording = not isRecording
  markLedsDirty()
end

-- Pattern navigation (Global: SHIFT + -/+)
local function actionPatternPrev()
  patternIndex = clamp(patternIndex - 1, 1, patternsCount)
  markLedsDirty()
end

local function actionPatternNext()
  patternIndex = clamp(patternIndex + 1, 1, patternsCount)
  markLedsDirty()
end

-- Mode-specific -/+ actions
local function actionPrev()
  if currentMode == MODE.MAIN then
    -- MAIN: Group -
    setBank(currentBank - 1)
  elseif currentMode == MODE.STEP then
    -- STEP: StepPage -
    if pages > 1 then
      stepPage = clamp(stepPage - 1, 1, pages)
      markLedsDirty()
    end
  elseif currentMode == MODE.KEYS then
    -- KEYS: Group -
    setBank(currentBank - 1)
  elseif currentMode == MODE.SAMPLE then
    -- SAMPLE: Sample/Page -
    -- Placeholder
  elseif currentMode == MODE.SOUND then
    -- SOUND: Parameter -
    -- Placeholder
  elseif currentMode == MODE.TEMPO then
    -- TEMPO: Parameter Prev
    -- Placeholder
  end
end

local function actionNext()
  if currentMode == MODE.MAIN then
    -- MAIN: Group +
    setBank(currentBank + 1)
  elseif currentMode == MODE.STEP then
    -- STEP: StepPage +
    if pages > 1 then
      stepPage = clamp(stepPage + 1, 1, pages)
      markLedsDirty()
    end
  elseif currentMode == MODE.KEYS then
    -- KEYS: Group +
    setBank(currentBank + 1)
  elseif currentMode == MODE.SAMPLE then
    -- SAMPLE: Sample/Page +
    -- Placeholder
  elseif currentMode == MODE.SOUND then
    -- SOUND: Parameter +
    -- Placeholder
  elseif currentMode == MODE.TEMPO then
    -- TEMPO: Parameter Next
    -- Placeholder
  end
end

-- ---------- Mode Handlers for Pads ----------

-- KEYS Mode: 觸發 Sample
local function handleKeysModePadDown(pad)
  local sample = bankSamples[currentBank][pad]
  if sample ~= nil then
    local ch = allocChannel()
    local params = padParams[currentBank][pad]
    audio:SetChannelPitch(params.pitch, ch)
    setChannelMix(ch, currentBank, 1.0)
    if params.playMode == "loop" then
      audio:PlayLoop(sample, ch)
    else
      audio:Play(sample, ch)
    end
    -- Pad0 in Bank A = Kick trigger for sidechain
    if currentBank == 1 and pad == 0 then
      triggerSidechain()
    end
  end
end

local function handleKeysModePadUp(pad)
  local params = padParams[currentBank][pad]
  if params.playMode == "gate" then
    -- TODO: Stop channel (need to track lastChannelByPad)
  end
end

-- STEP Mode: Toggle step on/off
local function handleStepModePadDown(pad, isShift)
  local step = pad + 1
  local cell = patternSteps[patternIndex][currentBank][step]
  
  if isShift then
    -- SHIFT + Pad: Toggle Accent
    cell.accent = not cell.accent
  else
    -- Pad: Toggle step on/off
    cell.on = not cell.on
  end
  markLedsDirty()
end

-- MAIN Mode: Quick Pattern Select
local function handleMainModePadDown(pad)
  patternIndex = pad + 1
  markLedsDirty()
end

-- TEMPO Mode: Quantize/Swing/NoteRepeat/Metronome
local function handleTempoModePadDown(pad)
  if pad >= 0 and pad <= 3 then
    -- Quantize: Off / 1/4 / 1/8 / 1/16
    tempoSettings.quantize = pad
  elseif pad >= 4 and pad <= 7 then
    -- Swing: 0 / 25 / 50 / 75
    tempoSettings.swing = pad - 4
  elseif pad >= 8 and pad <= 11 then
    -- Note Repeat: 1/4 / 1/8 / 1/16 / 1/32
    tempoSettings.noteRepeat = pad - 8
  elseif pad >= 12 and pad <= 15 then
    -- Metronome: Off / Low / Mid / High
    tempoSettings.metronome = pad - 12
  end
  markLedsDirty()
end

-- SAMPLE Mode: Select slot / Assign sample
local function handleSampleModePadDown(pad, isShift)
  if isShift then
    -- SHIFT + Pad: Assign current sample to Pad N
    -- Placeholder: 需要有 currentSample 的概念
  else
    -- Pad: Select sample slot
    selectedPad = pad
  end
  markLedsDirty()
end

-- SOUND Mode: Select parameter tab
local function handleSoundModePadDown(pad, isShift)
  if isShift then
    -- SHIFT + Pad: Secondary layer
    -- Placeholder
  else
    -- Pad: Select parameter tab
    selectedPad = pad
  end
  markLedsDirty()
end

-- FX Mode: Punch-in FX
local function handleFXModePadDown(pad)
  if pad == 0 then
    -- Stutter 1/8
    -- Placeholder
  elseif pad == 1 then
    -- Stutter 1/16
    -- Placeholder
  elseif pad == 2 then
    -- Gate
    -- Placeholder
  elseif pad == 3 then
    -- Tremolo
    -- Placeholder
  elseif pad == 4 then
    -- Pitch Up
    -- Placeholder
  elseif pad == 5 then
    -- Pitch Down
    -- Placeholder
  elseif pad == 6 then
    -- Reverse
    -- Placeholder
  elseif pad == 7 then
    -- Duck Trigger (Manual Sidechain)
    triggerSidechain()
  end
end

-- Unified Pad Handler
local function handlePadDown(pad)
  if currentMode == MODE.KEYS then
    handleKeysModePadDown(pad)
  elseif currentMode == MODE.STEP then
    handleStepModePadDown(pad, shiftHeld)
  elseif currentMode == MODE.MAIN then
    handleMainModePadDown(pad)
  elseif currentMode == MODE.TEMPO then
    handleTempoModePadDown(pad)
  elseif currentMode == MODE.SAMPLE then
    handleSampleModePadDown(pad, shiftHeld)
  elseif currentMode == MODE.SOUND then
    handleSoundModePadDown(pad, shiftHeld)
  elseif currentMode == MODE.FX then
    handleFXModePadDown(pad)
  end
end

local function handlePadUp(pad)
  if currentMode == MODE.KEYS then
    handleKeysModePadUp(pad)
  end
end

-- Erase layer
local function handleErasePadDown(pad)
  if currentMode == MODE.STEP then
    -- STEP Mode 不使用 Erase (根據 Readme)
    -- 不做任何事
  elseif currentMode == MODE.KEYS then
    -- 停止該 Pad 的聲音
    -- Placeholder
  elseif currentMode == MODE.SAMPLE then
    -- 清除 mapping
    bankSamples[currentBank][pad] = nil
    markLedsDirty()
  elseif currentMode == MODE.SOUND then
    -- 重設參數
    padParams[currentBank][pad] = {
      playMode = "oneshot",
      pitch = 1.0,
      attack = 0.0,
      release = 0.0
    }
    markLedsDirty()
  end
end

-- ---------- Button Events ----------
local function onButtonDown(id, source)
  -- 1) Modifiers
  if id == BTN_SHIFT then
    shiftHeld = true
    markLedsDirty()
    return
  end
  if id == BTN_ERASE then
    eraseHeld = true
    markLedsDirty()
    return
  end

  -- 2) FX Hold 功能
  if id == BTN_FX then
    fxHeld = true
    setMode(MODE.FX, true)  -- 暫時進入 FX
    return
  end

  -- 3) SHIFT + A/B/C/D => Bank select
  if shiftHeld then
    if id == PAD_BANK_A then setBank(1); return end
    if id == PAD_BANK_B then setBank(2); return end
    if id == PAD_BANK_C then setBank(3); return end
    if id == PAD_BANK_D then setBank(4); return end
  end

  -- 4) SHIFT + -/+ => Pattern ± (Global)
  if shiftHeld then
    if id == BTN_MINUS then
      actionPatternPrev()
      return
    end
    if id == BTN_PLUS then
      actionPatternNext()
      return
    end
  end

  -- 5) Transport
  if id == BTN_PLAY then
    if shiftHeld then
      actionStopAndReset()
    else
      actionPlayToggle()
    end
    return
  end

  if id == BTN_RECORD then
    actionRecordToggle()
    return
  end

  -- 6) Navigation (non-SHIFT)
  if id == BTN_MINUS then
    actionPrev()
    return
  end
  if id == BTN_PLUS then
    actionNext()
    return
  end

  -- 7) Mode switching (only when not holding SHIFT/ERASE, and not FX)
  if id ~= BTN_FX then
    local m = modeButtonToMode[id]
    if m ~= nil and (not shiftHeld) and (not eraseHeld) then
      setMode(m, false)
      return
    end
  end

  -- 8) Pads (0..15)
  if id >= 0 and id <= 15 then
    if eraseHeld then
      handleErasePadDown(id)
    else
      handlePadDown(id)
    end
    return
  end
end

local function onButtonUp(id, source)
  -- Modifiers release
  if id == BTN_SHIFT then
    shiftHeld = false
    markLedsDirty()
    return
  end
  if id == BTN_ERASE then
    eraseHeld = false
    markLedsDirty()
    return
  end

  -- FX Hold release
  if id == BTN_FX then
    if fxHeld then
      fxHeld = false
      returnFromTempFX()
    end
    return
  end

  -- Pad up
  if id >= 0 and id <= 15 then
    handlePadUp(id)
    return
  end
end

-- ---------- Keyboard Mapping ----------
local keyMap = {
  C = 0, S = 1, D = 2, F = 3,
  W = 4, E = 5, R = 6,
  Alpha2 = 7, Alpha3 = 8, Alpha4 = 9,
  X = 10, V = 11,
  Alpha1 = 12, Q = 13, A = 14, Z = 15,
  Minus = 16,
  Equals = 17,
  Return = 18,
  Space = 19,
  LeftControl = 20
}

local kbHeld = {}

function eventChannel1(sender, event)
  local name = event.InputName
  local id = keyMap[name]
  if id == nil then return end

  if event.ButtonDown then
    if kbHeld[name] then return end
    kbHeld[name] = true
    onButtonDown(id, "keyboard")
  elseif event.ButtonUp then
    kbHeld[name] = false
    onButtonUp(id, "keyboard")
  end
end

-- ---------- Polling Physical LedButtons ----------
local function pollLedButtons()
  for i = 0, 29 do
    local btn = buttons[i]
    if btn then
      if btn.ButtonDown then
        onButtonDown(i, "ledbutton")
      elseif btn.ButtonUp then
        onButtonUp(i, "ledbutton")
      end
    end
  end
end

-- ---------- Polling Continuous Controls ----------
local lastKnob0, lastKnob1, lastKnob2 = nil, nil, nil
local lastSlider0, lastSlider1 = nil, nil

local function pollControls()
  -- Knob0: Selected Group Volume
  local k0 = knob0.Value
  if lastKnob0 == nil or k0 ~= lastKnob0 then
    lastKnob0 = k0
    local v01 = clamp((k0 + 100) / 200, 0.0, 1.0)
    groupVol[currentBank] = v01
  end

  -- Knob1: BPM
  local k1 = knob1.Value
  if lastKnob1 == nil or k1 ~= lastKnob1 then
    lastKnob1 = k1
    local t = clamp((k1 + 100) / 200, 0.0, 1.0)
    local bpm = math.floor(lerp(60, 200, t) + 0.5)
    -- bpmValue = bpm
  end

  -- Knob2: Metronome Level
  local k2 = knob2.Value
  if lastKnob2 == nil or k2 ~= lastKnob2 then
    lastKnob2 = k2
    metronomeLevel = clamp((k2 + 100) / 200, 0.0, 1.0)
  end

  -- Slider0: Sidechain Depth
  local s0 = slider0.Value
  if lastSlider0 == nil or s0 ~= lastSlider0 then
    lastSlider0 = s0
    sidechainDepth = clamp(s0 / 100, 0.0, 1.0)
  end

  -- Slider1: Master Volume
  local s1 = slider1.Value
  if lastSlider1 == nil or s1 ~= lastSlider1 then
    lastSlider1 = s1
    masterVol = clamp(s1 / 100, 0.0, 1.0)
  end
end

-- ---------- Main Update ----------
function update()
  ensureTables()

  -- 1) Poll physical buttons
  pollLedButtons()

  -- 2) Poll knobs/sliders
  pollControls()

  -- 3) Sidechain release
  if duckMul < 1.0 then
    local dt = cpu.DeltaTime
    local k = dt / duckRelease
    duckMul = clamp(duckMul + (1.0 - duckMul) * k, 0.0, 1.0)
  end

  -- 4) LED refresh (rate-limited)
  ledRefreshTimer = ledRefreshTimer + cpu.DeltaTime
  if ledsDirty and ledRefreshTimer >= (1.0 / LED_REFRESH_HZ) then
    ledRefreshTimer = 0.0
    refreshLeds()
  end
end

-- ---------- Startup ----------
ensureTables()
tryAutoMapSamples()
markLedsDirty()
