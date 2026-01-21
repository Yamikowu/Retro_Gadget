-- ==========================================================
-- config.lua
-- 硬體定義、常數定義、全域狀態
-- 根據 Specs.md 與 Structure.md
-- ==========================================================

local config = {}

-- ---------- 硬體模組參照 (gdt) ----------
function config.initHardware()
  config.cpu = gdt.CPU0
  config.audio = gdt.AudioChip0
  config.keyboard = gdt.KeyboardChip0
  config.rom = gdt.ROM
  config.vchip = gdt.VideoChip0
  config.flashMemory = gdt.FlashMemory0
  config.realityChip = gdt.RealityChip0
  config.speaker = gdt.Speaker0
  
  -- 旋鈕
  config.KnobVolume = gdt.Knob0       -- 音量 (Selected Group Volume)
  config.KnobBPM = gdt.Knob1          -- BPM
  config.KnobMetronome = gdt.Knob2    -- Metronome Level
  
  -- 推桿
  config.SliderSidechain = gdt.Slider0  -- Sidechain Depth
  config.SliderMaster = gdt.Slider1     -- Master Volume
  
  -- LedButtons (0-29)
  config.buttons = {}
  for i = 0, 29 do
    config.buttons[i] = gdt["LedButton" .. i]
  end
end

-- ---------- 常數定義 ----------
-- Mode 順序調整：KEYS 現在是 Mode 1 (原本是 MAIN)
config.MODE = {
  KEYS   = 1,  -- 原本 MAIN = 1，現在 KEYS 是 Mode 1
  MAIN   = 2,  -- 原本 KEYS = 2，現在 MAIN 是 Mode 2
  SAMPLE = 3,
  SOUND  = 4,
  TEMPO  = 5,
  STEP   = 6,
  FX     = 7
}

-- Mode Button 對應表 (LedButton ID -> MODE)
-- 調整：LedButton 24 現在是 KEYS，LedButton 22 是 MAIN
config.modeButtonToMode = {
  [24] = 1,  -- KEYS (原本是 MAIN)
  [22] = 2,  -- MAIN (原本是 KEYS)
  [26] = 3,  -- SAMPLE
  [23] = 4,  -- SOUND
  [25] = 5,  -- TEMPO
  [27] = 6,  -- STEP
  [28] = 7   -- FX
}

-- 功能鍵定義
config.BTN_MINUS  = 16
config.BTN_PLUS   = 17
config.BTN_RECORD = 18
config.BTN_PLAY   = 19
config.BTN_SHIFT  = 20
config.BTN_ERASE  = 29
config.BTN_FX     = 28

-- Bank 按鍵 (A/B/C/D 對應 Pad 12-15)
config.PAD_BANK_A = 12
config.PAD_BANK_B = 13
config.PAD_BANK_C = 14
config.PAD_BANK_D = 15

-- 鍵盤映射 (根據 Specs.md)
config.keyboardMap = {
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

-- ---------- 全域狀態 ----------
config.state = {
  -- Mode 與 Bank
  currentMode = 1,  -- MODE.MAIN
  prevMode = nil,   -- FX Hold 功能用
  currentBank = 1,  -- 1..4 (A..D)
  
  -- Modifiers
  shiftHeld = false,
  eraseHeld = false,
  fxHeld = false,
  fxPressTime = nil,  -- FX 按下時間（用於判斷短按/長按）
  
  -- Transport
  isPlaying = false,
  isRecording = false,
  
  -- Sequencer
  patternIndex = 1,
  patternsCount = 16,
  stepPage = 1,
  stepsPerPage = 16,
  pages = 1,  -- MVP: 1 page = 16 steps
  
  -- Selection
  selectedPad = 0,  -- 用於 SOUND/SAMPLE/KEYS 模式
  selectedPadVolume = 1.0,  -- KEYS Mode: 選中 Pad 的音量 (0-1)
  
  -- Mixer
  masterVol = 1.0,
  metronomeLevel = 0.0,
  groupVol = { 1.0, 1.0, 1.0, 1.0 },
  
  -- Sidechain
  sidechainDepth = 0.0,
  duckMul = 1.0,
  duckRelease = 0.25,
  
  -- Voice Allocation
  nextChannel = 0,
  
  -- LED UI
  ledsDirty = true,
  ledRefreshTimer = 0.0,
  LED_REFRESH_HZ = 30.0,
  
  -- TEMPO Mode Settings
  tempoSettings = {
    quantize = 3,      -- 0=Off, 1=1/4, 2=1/8, 3=1/16
    swing = 0,         -- 0=0%, 1=25%, 2=50%, 3=75%
    noteRepeat = 2,    -- 0=1/4, 1=1/8, 2=1/16, 3=1/32
    metronome = 0      -- 0=Off, 1=Low, 2=Mid, 3=High
  }
}

-- Data structures
config.data = {
  -- Pattern steps: [pattern][bank][step] = { on, vel, accent }
  patternSteps = {},
  
  -- Pad parameters: [bank][pad] = { playMode, pitch, attack, release }
  padParams = {},
  
  -- Sample mapping: [bank][pad] = AudioSample
  bankSamples = { {}, {}, {}, {} },
  
  -- Per-pad volume: [bank][pad] = volume (0.0-1.0)
  padVol = {
    [1] = {}, [2] = {}, [3] = {}, [4] = {}
  },
  
  -- Keyboard held state
  kbHeld = {}
}

return config
