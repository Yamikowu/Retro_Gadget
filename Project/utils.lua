-- ==========================================================
-- utils.lua
-- 工具函式模組
-- ==========================================================

local utils = {}

-- 數值限制
function utils.clamp(x, a, b)
  if x < a then return a end
  if x > b then return b end
  return x
end

-- 線性插值
function utils.lerp(a, b, t)
  return a + (b - a) * t
end

-- Bank 名稱轉換 (1..4 -> "A".."D")
function utils.bankName(bank)
  local names = { "A", "B", "C", "D" }
  return names[bank] or "?"
end

-- Mode 名稱轉換 (順序調整：KEYS 現在是 Mode 1)
function utils.modeName(mode)
  local names = { "KEYS", "MAIN", "SAMPLE", "SOUND", "TEMPO", "STEP", "FX" }
  return names[mode] or "?"
end

return utils
