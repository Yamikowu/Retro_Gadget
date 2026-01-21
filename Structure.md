# Retro Gadget Hardware Control Specification

> [!NOTE]
> **Sample 規劃 (待實作)**
> - **Pad 0-11**: 單擊音色 (Kick, Snare, HiHat, Clack, 等)
> - **Pad 12-15**: 長 Sample / Loop (別人打好的鼓、樂器 Loop 等)
> - 每個 Bank (A/B/C/D) 都會有各自的 Pad 12-15 長 Sample 配置

## 1) Global Rules (Active in any Mode)

### 1.1 Mode Switching (Toggle)

| LedButton | Behavior |
| :--- | :--- |
| **24 KEYS** | `currentMode = KEYS` (原本是 MAIN，現在交換) |
| **22 MAIN** | `currentMode = MAIN` (原本是 KEYS，現在交換) |
| **26 SAMPLE** | `currentMode = SAMPLE` |
| **23 SOUND** | `currentMode = SOUND` |
| **25 TEMPO** | `currentMode = TEMPO` |
| **27 STEP** | `currentMode = STEP` |
| **28 FX** | **Short Press**: Switch to FX Mode; **Hold**: Temporary FX (Release returns to previous Mode) |

> **Note**: FX "Short Press/Hold" details are in section 1.4.

### 1.2 SHIFT (Modifier)

| LedButton | Behavior |
| :--- | :--- |
| **20 SHIFT** (LeftControl) | **Hold**: `shiftHeld=true`; **Release**: `shiftHeld=false` |

### 1.3 SHIFT + -/+ : Pattern ± (Global Shortcut)

| Combination | Behavior |
| :--- | :--- |
| **SHIFT + Minus (16)** | Pattern - |
| **SHIFT + Plus (17)** | Pattern + |

> ✅ You can change Patterns in any Mode.

### 1.4 FX : Short Press / Hold

| Operation | Behavior |
| :--- | :--- |
| **Short Press FX (28)** | Switch to FX Mode (`currentMode=FX`) |
| **Hold FX (28)** | Temporarily enter FX: `prevMode = currentMode` -> `currentMode=FX` |
| **Release FX (28)** | If entered via "Hold": return to `prevMode` |

### 1.5 Transport (Play / Record)

| Key | Behavior (Recommended Default) |
| :--- | :--- |
| **Play** (19 / Space) | Play/Stop toggle |
| **Record** (18 / Return) | Record toggle (Actual recording type depends on Mode: e.g., STEP is step record, KEYS is live input or disabled) |

### 1.6 Erase

| Key | Behavior (General) |
| :--- | :--- |
| **Erase** (29) | Destructive action only in non-STEP Modes (see individual mode tables). **STEP Mode does not use Erase.** |

---

## 2) Pad Behaviors per Mode (0–15)

**General Rule for all tables:**

*   **Pad**: Primary behavior
*   **SHIFT + Pad**: Secondary layer
*   **ERASE + Pad**: Effective only if defined for that Mode (Not used in STEP Mode)

### 2.1 MAIN Mode (LedButton 22) <!-- 原本是 24，現在交換 -->

*   **Purpose**: Overview, Pattern/Group selection, Basic playback control

| Input | Behavior |
| :--- | :--- |
| **Pad 0–15** | (Recommended) Pattern Quick Select (e.g., 16 pattern slots) |
| **SHIFT + Pad 0–15** | (Optional) Scene/Chain Quick Select (future feature) or Pattern Copy/Save |
| **Minus/Plus (16/17)** | Up/Down Item (Recommended: Group -/+ or Pattern -/+ ; choose one) |
| **Erase (29)** | (Optional) Clear current Pattern (Dangerous, recommend confirmation: e.g., SHIFT+ERASE to clear) |

> **Note**: MAIN is the most flexible page. The configuration above mimics hardware intuition.

### 2.2 KEYS Mode (LedButton 24) <!-- 原本是 22，現在交換 -->

*   **Purpose**: Performance / Sample Triggering (Drumming)

| Input | Behavior |
| :--- | :--- |
| **Pad 0–15** | Trigger: Group (Current) / Pad N corresponding sample |
| **SHIFT + Pad 0–15** | Select Pad (Target for SOUND/SAMPLE editing) or Toggle Pad PlayMode (oneshot/gate/loop) |
| **Erase + Pad 0–15** | Stop that Pad's sound (or clear all step events for that Pad in the current Pattern) |
| **Minus/Plus (16/17)** | Bank -/+ |
| **SHIFT + -/+** | Pattern -/+ (Global Rule) |

### 2.3 SAMPLE Mode (LedButton 26)

*   **Purpose**: Select sample / Assign sample to pad / Slice start point (Simulate trim/chop)

| Input | Behavior |
| :--- | :--- |
| **Pad 0–15** | Select sample slot (or select slice index) |
| **SHIFT + Pad 0–15** | Assign "Currently Selected Sample" to "Pad N of Selected Group" |
| **Erase + Pad 0–15** | Unassign (Clear mapping, does not delete asset) |
| **Minus/Plus (16/17)** | Sample/Page -/+ (Page flip or switch sample bank) |
| **SHIFT + -/+** | Pattern -/+ (Global Rule) |

### 2.4 SOUND Mode (LedButton 23)

*   **Purpose**: Adjust sound parameters for "Selected Pad / Selected Group" (Knobs/Sliders preferred over gestures)

| Input | Behavior |
| :--- | :--- |
| **Pad 0–15** | Select "Parameter Tab" or "Parameter Preset" (e.g., Pitch / Env / PlayMode / MuteGroup…) |
| **SHIFT + Pad 0–15** | Secondary layer for that tab (e.g., Toggle Attack/Release in Env, or finer step resolution) |
| **Erase + Pad 0–15** | Reset parameter / Reset tab to default |
| **Minus/Plus (16/17)** | Parameter -/+ (If button fine-tuning is desired; otherwise leave to knobs/sliders) |
| **SHIFT + -/+** | Pattern -/+ (Global Rule) |

### 2.5 TEMPO Mode (LedButton 25)

*   **Purpose**: Time and Groove settings (BPM / Swing / Quantize / Note Repeat)

| Input | Behavior (Recommended Default) |
| :--- | :--- |
| **Pad 0–3** | **Quantize**: Off / 1/4 / 1/8 / 1/16 |
| **Pad 4–7** | **Swing**: 0 / 25 / 50 / 75 (Four levels) |
| **Pad 8–11** | **Note Repeat Rate**: 1/4 / 1/8 / 1/16 / 1/32 |
| **Pad 12–15** | **Metronome**: Off / Low / Mid / High |
| **SHIFT + Any Pad** | Advanced options for the corresponding item (triplet, pattern length... future) |
| **Minus/Plus (16/17)** | Parameter Prev/Next (or Page -/+) |
| **SHIFT + -/+** | Pattern -/+ (Global Rule) |

### 2.6 STEP Mode (LedButton 27)

*   **Purpose**: Step Editing (Confirmed: No Erase needed)

| Input | Behavior |
| :--- | :--- |
| **Pad 0–15** | Toggle step on/off (Current step page) |
| **SHIFT + Pad 0–15** | Accent (or Secondary Step Attribute; MVP can start with Accent) |
| **Erase + Pad** | **No Effect** (Intentional) |
| **Minus/Plus (16/17)** | StepPage -/+ (No effect if Pages=1; Enable when expanded to 64 steps) |
| **SHIFT + -/+** | Pattern -/+ (Global Rule) |

### 2.7 FX Mode (LedButton 28)

*   **Purpose**: Punch-in FX (Performance), supports "Hold FX" temporary entry.

| Input | Behavior (Recommended Initial Set) |
| :--- | :--- |
| **Pad 0** | Stutter 1/8 |
| **Pad 1** | Stutter 1/16 |
| **Pad 2** | Gate |
| **Pad 3** | Tremolo |
| **Pad 4** | Pitch Up (preset) |
| **Pad 5** | Pitch Down (preset) |
| **Pad 6** | Reverse (using pre-prepared reverse sample) |
| **Pad 7** | Duck Trigger (Manual Sidechain Trigger) |
| **Pad 8–15** | Reserved (Future) |
| **SHIFT + Pad** | Secondary layer for corresponding FX (e.g., finer rate or intensity) |
| **Erase (29)** | Cancel/Reset FX State (Only needed if "Latch" FX are implemented) |
| **Slider 0** | Sidechain Depth (Fixed) |
| **Slider 1** | Master Volume (Fixed) |

---

## 3) Continuous Control (Mode-dependent)

| Control | Behavior |
| :--- | :--- |
| **Knob 0** | Selected Group Volume |\n| **Knob 1** | KEYS Mode: 選中 Pad 的獨立音量 (`padVol`) / 其他 Mode: BPM |\n| **Knob 2** | Metronome Level |\n| **Slider 0** | Sidechain Depth (待實作) |\n| **Slider 1** | ~~Master Volume~~ (暫時停用，音量改用 `groupVol × padVol` 計算) |