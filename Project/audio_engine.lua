-- ==========================================================
-- audio_engine.lua
-- 音訊播放、混音處理
-- 使用 AudioChip API
-- ==========================================================

local audio = {}
local config = nil
local utils = nil

-- 每個 Pad 固定使用的 Channel (避免被覆蓋)
-- Bank 1 Pad 0-15 -> Channel 0-15
-- Bank 2 Pad 0-15 -> Channel 16-31 (如果有的話)
local function getPadChannel(bank, pad)
  local channelsCount = config.audio.ChannelsCount
  -- 每個 Bank 最多用 16 個 channel
  local ch = ((bank - 1) * 16 + pad) % channelsCount
  return ch
end

function audio.init(cfg, u)
  config = cfg
  utils = u
end

-- 設定 Channel 音量
function audio.setChannelVolume(ch, vol01)
  local vol0_100 = math.floor(utils.clamp(vol01, 0.0, 1.0) * 100 + 0.5)
  config.audio:SetChannelVolume(vol0_100, ch)
end

-- 播放 Sample (用於 KEYS Mode)
function audio.playSample(bank, pad)
  local sample = config.data.bankSamples[bank][pad]
  if sample == nil then 
    log("No sample for Bank " .. bank .. " Pad " .. pad)
    return 
  end
  
  -- 每個 Pad 有固定的 Channel，避免被其他音覆蓋
  local ch = getPadChannel(bank, pad)
  local params = config.data.padParams[bank][pad]
  
  -- 設定 Pitch
  config.audio:SetChannelPitch(params.pitch, ch)
  
  -- 設定音量 (使用 Group Volume * Pad Volume)
  local gv = config.state.groupVol[bank] or 1.0
  local pv = config.data.padVol[bank][pad] or 1.0
  local vol = gv * pv
  audio.setChannelVolume(ch, vol)
  
  -- 播放 (根據 PlayMode)
  if params.playMode == "loop" then
    config.audio:PlayLoop(sample, ch)
    log("PlayLoop: Bank " .. bank .. " Pad " .. pad .. " Ch " .. ch)
  else
    config.audio:Play(sample, ch)
  end
end

-- 停止 Pad 的聲音
function audio.stopPad(bank, pad)
  local ch = getPadChannel(bank, pad)
  config.audio:Stop(ch)
end

-- 更新空函數 (保持相容)
function audio.updateSidechain(deltaTime)
  -- 暫時停用 Sidechain，之後再加回來
end

return audio

