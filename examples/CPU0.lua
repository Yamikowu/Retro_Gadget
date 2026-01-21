-- ==========================================================
-- EP-133 (KO2-ish) Controller Skeleton for Retro Gadgets
-- 3-layer input model:
--   Layer 1: Mode (toggle page)
--   Layer 2: Modifiers (hold) -> SHIFT + ERASE
--   Layer 3: Actions (pads/transport/etc.)
--
-- Hardware assumptions from your layout:
--   LedButton0..15  : Pads (only these glow visually, but all LedButtons exist)
--   LedButton16     : "-" (Prev)
--   LedButton17     : "+" (Next)
--   LedButton18     : Record
--   LedButton19     : Play
--   LedButton20     : Shift (hold)
--   LedButton21     : Fader (unused / optional)
--   LedButton22     : Keys mode
--   LedButton23     : Sound mode
--   LedButton24     : Main mode
--   LedButton25     : Tempo mode
--   LedButton26     : Sample mode
--   LedButton27     : Timing mode
--   LedButton28     : FX mode
--   LedButton29     : Erase (hold)
--
-- Continuous controls:
--   Knob0   : Selected group volume (we map knob -100..100 to 0..100)
--   Knob1   : BPM
--   Knob2   : Metronome level
--   Slider0 : Sidechain depth
--   Slider1 : Master volume
--
-- KeyboardChip0:
--   (optional) lets you trigger buttons with PC keyboard.
--
-- IMPORTANT SETUP (Multitool):
--   CPU0.EventChannels[1] = KeyboardChip0
--   (Optional) you can also set channels for Knobs/Sliders, but this skeleton polls them in update().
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
  TIMING = 4,
  TEMPO  = 5,
  SOUND  = 6,
  FX     = 7
}

-- Mode buttons -> mode constant
local modeButtonToMode = {
  [24] = MODE.MAIN,
  [22] = MODE.KEYS,
  [26] = MODE.SAMPLE,
  [27] = MODE.TIMING,
  [25] = MODE.TEMPO,
  [23] = MODE.SOUND,
  [28] = MODE.FX
}

-- Special buttons
local BTN_MINUS  = 16
local BTN_PLUS   = 17
local BTN_RECORD = 18
local BTN_PLAY   = 19
local BTN_SHIFT  = 20
local BTN_ERASE  = 29

-- Pads that represent A/B/C/D when used with SHIFT
-- (your A/B/C/D labels are on Pad12..15)
local PAD_BANK_A = 12
local PAD_BANK_B = 13
local PAD_BANK_C = 14
local PAD_BANK_D = 15

-- ---------- State ----------
local currentMode = MODE.MAIN

local shiftHeld = false
local eraseHeld = false

local currentBank = 1 -- 1..4 (A..D)

-- Transport
local isPlaying = false
local isRecording = false

-- Sequencer (MVP = 16 steps, but structure supports pages later)
local STEPS_PER_PAGE = 16
local stepPage = 1
local pages = 1 -- MVP 1 page (16). Later: pages=4 for 64.

local patternIndex = 1
local patternsCount = 16

-- Pattern data:
-- patternSteps[pattern][bank][step] = { on=true, vel=1.0 }
local patternSteps = {}

-- Sound params (very minimal skeleton)
-- per bank, per pad
local padParams = {} -- padParams[bank][pad] = { playMode="oneshot"/"gate"/"loop", pitch=1.0, attack=0.0, release=0.0 }

-- Mixer params
local masterVol = 1.0          -- 0..1 (Slider1)
local metronomeLevel = 0.0     -- 0..1 (Knob2)
local groupVol = { 1.0, 1.0, 1.0, 1.0 } -- 4 banks/groups (Knob0 affects selected group)

-- Sidechain (simple duck envelope)
local sidechainDepth = 0.0     -- 0..1 (Slider0)
local duckMul = 1.0            -- 0..1 multiplier applied to non-kick groups (or globally)
local duckRelease = 0.25       -- seconds (tweak later)

-- Voice allocation
local channelsCount = audio.ChannelsCount
local nextChannel = 0

-- Sample mapping:
-- bankSamples[bank][pad] = AudioSample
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
  if bank == 1 then return "A" end
  if bank == 2 then return "B" end
  if bank == 3 then return "C" end
  return "D"
end

-- Allocate next audio channel (simple round-robin)
local function allocChannel()
  local ch = nextChannel
  nextChannel = (nextChannel + 1) % channelsCount
  return ch
end

-- Apply per-channel volume with master/group/duck
local function setChannelMix(ch, bank, baseVol01)
  -- baseVol01: 0..1 from velocity etc.
  local gv = groupVol[bank] or 1.0
  local vol01 = baseVol01 * gv * masterVol

  -- Simple sidechain: duck everything except bank 1 (treat bank A as "kick group" if you want)
  -- You can change this rule later.
  if bank ~= 1 then
    vol01 = vol01 * duckMul
  end

  local vol0_100 = math.floor(clamp(vol01, 0.0, 1.0) * 100 + 0.5)
  audio:SetChannelVolume(vol0_100, ch)
end

local function triggerSidechain()
  -- immediately reduce duckMul based on depth, then release back to 1.0 in update()
  local depth = clamp(sidechainDepth, 0.0, 1.0)
  duckMul = clamp(1.0 - depth, 0.0, 1.0)
end

-- Initialize tables
local function ensureTables()
  -- patterns
  for p = 1, patternsCount do
    patternSteps[p] = patternSteps[p] or {}
    for b = 1, 4 do
      patternSteps[p][b] = patternSteps[p][b] or {}
      for s = 1, STEPS_PER_PAGE do
        patternSteps[p][b][s] = patternSteps[p][b][s] or { on = false, vel = 1.0 }
      end
    end
  end

  -- params
  for b = 1, 4 do
    padParams[b] = padParams[b] or {}
    for pad = 0, 15 do
      if padParams[b][pad] == nil then
        padParams[b][pad] = {
          playMode = "oneshot", -- "oneshot" | "gate" | "loop"
          pitch = 1.0,
          attack = 0.0, -- placeholder (seconds)
          release = 0.0 -- placeholder (seconds)
        }
      end
    end
  end
end

-- Try to auto-fill bankSamples from ROM.User.AudioSamples sequentially (optional).
-- You can replace this mapping later with your own assignment UI.
local function tryAutoMapSamples()
  if not rom or not rom.User or not rom.User.AudioSamples then return end
  local samples = rom.User.AudioSamples
  -- Fill 4 banks * 16 pads = 64 slots if available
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
local LED_REFRESH_HZ = 30.0 -- refresh rate limiter

local function setLed(i, on)
  local btn = buttons[i]
  if not btn then return end
  if btn.LedState ~= on then
    btn.LedState = on
  end
end

local function refreshLeds()
  -- Turn everything off first (cheap enough for 30 buttons)
  for i = 0, 29 do
    setLed(i, false)
  end

  -- Mode indicators (light the mode button)
  for btnId, _ in pairs(modeButtonToMode) do
    setLed(btnId, false)
  end
  for btnId, m in pairs(modeButtonToMode) do
    if m == currentMode then
      setLed(btnId, true)
    end
  end

  -- Shift / Erase indicators
  setLed(BTN_SHIFT, shiftHeld)
  setLed(BTN_ERASE, eraseHeld)

  -- Bank indicator using A/B/C/D pads (12..15)
  -- (Lights the current bank even without shift, so you always see it.)
  setLed(PAD_BANK_A, currentBank == 1)
  setLed(PAD_BANK_B, currentBank == 2)
  setLed(PAD_BANK_C, currentBank == 3)
  setLed(PAD_BANK_D, currentBank == 4)

  -- Mode-specific pad lights
  if currentMode == MODE.TIMING then
    -- show steps on/off for current pattern + current bank
    for s = 1, STEPS_PER_PAGE do
      local pad = s - 1 -- pad index 0..15 corresponds to step 1..16
      local cell = patternSteps[patternIndex][currentBank][s]
      setLed(pad, cell.on)
    end
  elseif currentMode == MODE.KEYS then
    -- show currently held pads (physical polling will update too, but this is fine)
    for pad = 0, 15 do
      local btn = buttons[pad]
      if btn and btn.ButtonState then
        setLed(pad, true)
      end
    end
  end

  ledsDirty = false
end

local function markLedsDirty()
  ledsDirty = true
end

-- ---------- Input routing ----------
-- Physical button polling uses ButtonDown/ButtonUp (first tick only).
-- Keyboard events are translated into these same handlers.
local lastDown = {} -- lastDown[i] = bool (used only if needed; ButtonDown already edge-detects)

local function setMode(newMode)
  if currentMode ~= newMode then
    currentMode = newMode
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

-- ---- Actions ----
local function actionPlayToggle()
  isPlaying = not isPlaying
  -- Sequencer playback scheduling is not implemented in this skeleton yet.
  -- You’ll add “schedule next step” logic later using audio:GetDspTime() and PlayScheduled().
  markLedsDirty()
end

local function actionStopAndReset()
  isPlaying = false
  -- TODO: reset playhead state when you implement playback
  markLedsDirty()
end

local function actionRecordToggle()
  isRecording = not isRecording
  markLedsDirty()
end

local function actionPrev()
  if currentMode == MODE.MAIN then
    patternIndex = clamp(patternIndex - 1, 1, patternsCount)
    markLedsDirty()
  elseif currentMode == MODE.TIMING then
    -- StepPage switching only matters when pages>1 (future 64-step).
    if pages > 1 then
      stepPage = clamp(stepPage - 1, 1, pages)
      markLedsDirty()
    end
  elseif currentMode == MODE.SAMPLE then
    -- TODO: sample list page-
  end
end

local function actionNext()
  if currentMode == MODE.MAIN then
    patternIndex = clamp(patternIndex + 1, 1, patternsCount)
    markLedsDirty()
  elseif currentMode == MODE.TIMING then
    if pages > 1 then
      stepPage = clamp(stepPage + 1, 1, pages)
      markLedsDirty()
    end
  elseif currentMode == MODE.SAMPLE then
    -- TODO: sample list page+
  end
end

-- ---- Mode handlers for pads ----
local function handlePadDown(pad)
  if currentMode == MODE.KEYS then
    -- Play the pad sample (live)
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
      -- Optional: treat Pad0 as kick trigger for sidechain (change rule later)
      if currentBank == 1 and pad == 0 then
        triggerSidechain()
      end
    end
  elseif currentMode == MODE.TIMING then
    -- Toggle step on/off (16-step MVP, stepPage assumed 1)
    local step = pad + 1
    local cell = patternSteps[patternIndex][currentBank][step]
    cell.on = not cell.on
    markLedsDirty()
  elseif currentMode == MODE.FX then
    -- Punch-in FX (placeholder routing)
    -- You can implement stutter/tremolo/duck triggers here.
    if pad == 7 then
      triggerSidechain()
    end
  elseif currentMode == MODE.SAMPLE then
    -- Select slot / sample (placeholder)
    -- e.g. selectSampleSlot = pad
  elseif currentMode == MODE.TEMPO then
    -- Example discrete settings (placeholder)
    -- e.g. pads set quantize/swing/note-repeat presets
  elseif currentMode == MODE.SOUND then
    -- Example: choose which param page to edit (placeholder)
  elseif currentMode == MODE.MAIN then
    -- Example: quick pattern select (optional)
    -- patternIndex = pad + 1  (if you want 16 patterns on pads)
  end
end

local function handlePadUp(pad)
  -- For gate mode, stop on release
  if currentMode == MODE.KEYS then
    local params = padParams[currentBank][pad]
    if params.playMode == "gate" then
      -- Skeleton: we don't track which channel was used for each pad yet.
      -- Later you can store lastChannelByPad[bank][pad] and Stop that channel here.
      -- audio:Stop(ch)
    end
  end
end

-- ---- Erase layer (hold) ----
local function handleErasePadDown(pad)
  if currentMode == MODE.TIMING then
    local step = pad + 1
    local cell = patternSteps[patternIndex][currentBank][step]
    cell.on = false
    markLedsDirty()
  elseif currentMode == MODE.KEYS then
    -- Optional: stop sound / or clear mapping (choose later)
  elseif currentMode == MODE.SAMPLE then
    -- Optional: clear mapping slot
  end
end

-- ---------- Button events (unified) ----------
local function onButtonDown(id, source)
  -- 1) Modifiers update first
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

  -- 2) SHIFT + A/B/C/D => Bank select (global, highest priority)
  if shiftHeld then
    if id == PAD_BANK_A then setBank(1); return end
    if id == PAD_BANK_B then setBank(2); return end
    if id == PAD_BANK_C then setBank(3); return end
    if id == PAD_BANK_D then setBank(4); return end
  end

  -- 3) Transport (global)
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

  -- 4) Navigation (global)
  if id == BTN_MINUS then
    actionPrev()
    return
  end
  if id == BTN_PLUS then
    actionNext()
    return
  end

  -- 5) Mode switching (only when not holding SHIFT/ERASE)
  -- (You can allow SHIFT+Mode for alternate features later if you want.)
  local m = modeButtonToMode[id]
  if m ~= nil and (not shiftHeld) and (not eraseHeld) then
    setMode(m)
    return
  end

  -- 6) Pads (0..15)
  if id >= 0 and id <= 15 then
    if eraseHeld then
      handleErasePadDown(id)
    else
      handlePadDown(id)
    end
    return
  end

  -- 7) Other buttons (21, etc.) - placeholder
  -- if id == 21 then ... end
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

  -- Pad up handling
  if id >= 0 and id <= 15 then
    handlePadUp(id)
    return
  end
end

-- ---------- Keyboard mapping ----------
-- Map KeyboardChip InputName -> LedButton id
-- NOTE: verify actual InputName strings by printing event.InputName once.
local keyMap = {
  -- Pads
  C = 0, S = 1, D = 2, F = 3,
  W = 4, E = 5, R = 6,
  Alpha2 = 7, Alpha3 = 8, Alpha4 = 9,
  X = 10, V = 11,
  Alpha1 = 12, Q = 13, A = 14, Z = 15,

  -- Specials (common names; confirm in your build)
  Minus = 16,
  Equals = 17,
  Return = 18,
  Space = 19,
  LeftControl = 20
}

-- De-dupe keyboard repeat floods (key-repeat can spam ButtonDown)
local kbHeld = {} -- kbHeld[inputName] = bool

function eventChannel1(sender, event)
  -- KeyboardChip event: event.InputName, event.ButtonDown, event.ButtonUp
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

-- ---------- Polling physical LedButtons ----------
local function pollLedButtons()
  -- Use ButtonDown/ButtonUp edges (first tick only)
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

-- ---------- Polling continuous controls ----------
local lastKnob0, lastKnob1, lastKnob2 = nil, nil, nil
local lastSlider0, lastSlider1 = nil, nil

local function pollControls()
  -- Knob0: -100..100 -> 0..1 group volume
  local k0 = knob0.Value
  if lastKnob0 == nil or k0 ~= lastKnob0 then
    lastKnob0 = k0
    local v01 = clamp((k0 + 100) / 200, 0.0, 1.0)
    groupVol[currentBank] = v01
  end

  -- Knob1: BPM (map -100..100 to 60..200 as a starting point)
  local k1 = knob1.Value
  if lastKnob1 == nil or k1 ~= lastKnob1 then
    lastKnob1 = k1
    local t = clamp((k1 + 100) / 200, 0.0, 1.0)
    local bpm = math.floor(lerp(60, 200, t) + 0.5)
    -- store bpm somewhere (when you add sequencer clock)
    -- bpmValue = bpm
  end

  -- Knob2: Metronome level -100..100 -> 0..1
  local k2 = knob2.Value
  if lastKnob2 == nil or k2 ~= lastKnob2 then
    lastKnob2 = k2
    metronomeLevel = clamp((k2 + 100) / 200, 0.0, 1.0)
  end

  -- Slider0: Sidechain depth 0..100 -> 0..1
  local s0 = slider0.Value
  if lastSlider0 == nil or s0 ~= lastSlider0 then
    lastSlider0 = s0
    sidechainDepth = clamp(s0 / 100, 0.0, 1.0)
  end

  -- Slider1: Master volume 0..100 -> 0..1
  local s1 = slider1.Value
  if lastSlider1 == nil or s1 ~= lastSlider1 then
    lastSlider1 = s1
    masterVol = clamp(s1 / 100, 0.0, 1.0)
  end
end

-- ---------- Main update ----------
function update()
  ensureTables()

  -- 1) Poll all physical buttons (since you have many LedButtons)
  pollLedButtons()

  -- 2) Poll knobs/sliders
  pollControls()

  -- 3) Sidechain release back to 1.0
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
