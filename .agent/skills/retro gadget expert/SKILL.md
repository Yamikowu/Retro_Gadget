---
name: retro-gadgets-expert
description: Retro Gadgets 遊戲的完整開發與 API 支援技能。
---

# Retro Gadgets Development Expert

你擁有此遊戲的完整技術文件。請根據使用者的問題類型，查閱 `resources/` 下對應的檔案。

## 📚 檔案導覽 (File Map)

### 1. 基礎與環境
- **入門指南**: `resources/getting_started.md`
- **工作桌與道具**: `resources/desk.md`
- **素材資源**: `resources/assets.md` (SpriteSheets, Audio Samples)

### 2. 硬體與 API (核心查詢區)
- **輸入裝置 (Input)**: `resources/Input_all.md`
  - 包含: Button, Switch, Knob, Keyboard, Gamepad。
- **輸出裝置 (Output)**: `resources/Output_all.md`
  - 包含: VideoChip (螢幕繪圖), AudioChip (聲音合成), Led, Speaker。
- **系統核心**: `resources/Misc_all.md` & `resources/APIs.md`
  - 包含: CPU (Time), Memory (存檔), Wifi, 及lua和遊戲的基本規範。

### 3. 實戰與範例 (Cookbook)
- **程式碼範例**: `resources/Cookbook_Examples.md`
  - 當使用者要求實作特定功能 (如 ADSR, 音序器) 時，請務必先查閱此檔。
- **常見問題**: `resources/Cookbook&FAQ.md`

## 💡 使用策略
- 撰寫程式碼時，請交叉比對 **Input** (控制) 與 **Output** (回饋) 的文件。
- 優先參考 **Cookbook** 中的寫法，以確保程式碼符合最佳實踐。