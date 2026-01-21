-- ==========================================================
-- CPU0.lua
-- EP-133 (KO2-ish) 音樂工作站 主控制器
-- 根據 Specs.md & Structure.md
--
-- 架構說明：
--   - config.lua: 硬體定義、常數、全域狀態
--   - utils.lua: 工具函式
--   - audio_engine.lua: 音訊播放與混音
--   - ui_manager.lua: LED UI 管理
--   - mode_handlers.lua: 各 Mode 的 Pad 行為
--   - input_handler.lua: 輸入處理
--   - CPU0.lua: 主控制器 (此檔案)
-- ==========================================================

-- 載入模組
local config = require("config.lua")
local utils = require("utils.lua")
local audio = require("audio_engine.lua")
local ui = require("ui_manager.lua")
local modes = require("mode_handlers.lua")
local input = require("input_handler.lua")
local screen = require("screen_display.lua")

-- ==========================================================
-- 初始化
-- ==========================================================

-- 初始化硬體參照
config.initHardware()

-- 初始化各模組
audio.init(config, utils)
ui.init(config)
modes.init(config, ui, audio)
input.init(config, ui, modes, utils)
screen.init(config, utils)

-- ==========================================================
-- Data Structure Initialization
-- ==========================================================

local function ensureTables()
  -- 初始化 Pattern Steps
  for p = 1, config.state.patternsCount do
    config.data.patternSteps[p] = config.data.patternSteps[p] or {}
    for b = 1, 4 do
      config.data.patternSteps[p][b] = config.data.patternSteps[p][b] or {}
      for s = 1, config.state.stepsPerPage do
        config.data.patternSteps[p][b][s] = config.data.patternSteps[p][b][s] or {
          on = false,
          vel = 1.0,
          accent = false
        }
      end
    end
  end
  
  -- 初始化 Pad Parameters
  for b = 1, 4 do
    config.data.padParams[b] = config.data.padParams[b] or {}
    for pad = 0, 15 do
      if config.data.padParams[b][pad] == nil then
        config.data.padParams[b][pad] = {
          playMode = "oneshot",
          pitch = 1.0,
          attack = 0.0,
          release = 0.0
        }
      end
    end
  end
end

-- 載入音檔到 Bank A
local function loadSamples()
  if not config.rom or not config.rom.User or not config.rom.User.AudioSamples then
    log("No ROM or AudioSamples found")
    return
  end
  
  local samples = config.rom.User.AudioSamples
  
  -- Bank A (currentBank = 1) 的 Pad 配置
  -- Pad 0: kick (大鼓)
  -- Pad 1: snare (小鼓)
  -- Pad 2: hihat (Hi-Hat)
  -- Pad 3: clack
  -- Pad 10: sample (1分鐘 loop sample) - 原本在 Pad 4，移到 Pad 10 (鍵盤 X 鍵)
  
  config.data.bankSamples[1][0] = samples["kick"]
  config.data.bankSamples[1][1] = samples["snare"]
  config.data.bankSamples[1][2] = samples["hihat"]
  config.data.bankSamples[1][3] = samples["clack"]
  config.data.bankSamples[1][10] = samples["sample"]  -- 改為 Pad 10
  
  -- 設定 sample (Pad 10) 為 loop 模式
  config.data.padParams[1][10].playMode = "loop"
  
  -- 確認載入
  local loadedCount = 0
  local padsToCheck = {0, 1, 2, 3, 10}  -- kick, snare, hihat, clack, sample
  for _, pad in ipairs(padsToCheck) do
    if config.data.bankSamples[1][pad] then
      log("Loaded: Pad " .. pad .. " OK")
      loadedCount = loadedCount + 1
    else
      log("Missing: Pad " .. pad)
    end
  end
  
  log("Total samples loaded: " .. loadedCount .. "/5")
end

-- ==========================================================
-- CPU Event Handlers
-- ==========================================================

-- EventChannel1: KeyboardChip0
function eventChannel1(sender, event)
  input.handleKeyboardEvent(sender, event)
end

-- ==========================================================
-- Main Update Loop
-- ==========================================================

function update()
  -- 1) 確保資料結構已初始化
  ensureTables()
  
  -- 2) 檢查 FX Hold（長按進入 temp mode）
  if config.state.fxHeld and config.state.fxPressTime then
    local pressDuration = config.cpu.Time - config.state.fxPressTime
    if pressDuration >= 0.3 and config.state.currentMode ~= config.MODE.FX then
      -- 按住超過 0.3 秒，進入 temp FX mode
      if config.state.prevMode == nil then
        config.state.prevMode = config.state.currentMode
      end
      config.state.currentMode = config.MODE.FX
      ui.markLedsDirty()
      log("FX Mode (HOLD)")
    end
  end
  
  -- 3) 輪詢物理按鈕 (LedButtons)
  input.pollLedButtons()
  
  -- 4) 輪詢連續控制 (Knobs/Sliders)
  input.pollControls()
  
  -- 5) 更新 Sidechain Release
  audio.updateSidechain(config.cpu.DeltaTime)
  
  -- 6) 更新 LED UI (定時刷新)
  ui.update(config.cpu.DeltaTime)
  
  -- 7) 繪製螢幕顯示
  screen.draw()
  
  -- 8) TODO: Sequencer 播放邏輯
  -- if config.state.isPlaying then
  --   sequencer.update(config.cpu.DeltaTime)
  -- end
end

-- ==========================================================
-- 初次執行
-- ==========================================================
ensureTables()
loadSamples()  -- 載入 Samples (需要手動設定)
ui.markLedsDirty()

log("EP-133 Controller Initialized")
log("Current Mode: " .. utils.modeName(config.state.currentMode))
log("Current Bank: " .. utils.bankName(config.state.currentBank))
