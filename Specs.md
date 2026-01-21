裡面的actual function(ko2上的實際按鍵)是可以變動的 我只是照著ko2的去設計 目前大致上是這樣
==========================================================
with keybind:
led button number = keyboard keybind = actual function
會發光的只有0-15(燈顏色我已經在硬體設定好了)
0 = c = 0
1 = s = 1
2 = d = 2
3 = f = 3
4 = w = 4
5 = e = 5
6 = r = 6
7 = 2 = 7
8 = 3 = 8
9 = 4 = 9
10 = x = .
11 = v = enter
12 = 1 = A
13 = q = B
14 = a = C
15 = z = D
---------
16 = Minus = -
17 = Equals = +
18 = Return = record
19 = Space = play
20 = LeftControl = shift
21 = none = fader
22 = none = keys
23 = none = sound
24 = none = main
25 = none = tempo
26 = none = sample
27 = none = timing
28 = none = fx
29 = none = erase
====================
no keybind: 
knob number = actual function
0 = volume 
1 = bpm
2 = metronome
------------------------------
slider0
---------------------
led 0-15 對應按鍵順序(目前還不確定功能)
---------------------
screen 0-2 = middle 64*64
screen 3-6 = right 16*16
screen 7-10 = left 16*16
---------------------
speaker
----------
cpu0
flashmemory0 (large256kb)
audiochip0
keyboardchip0
videochip0
rom
realitychip0
======================================================================================
以下為整理：

Group = Bank（A/B/C/D）

Step Mode = 你原本 timing mode

Step 永遠是綁在 Pattern 裡（Pattern 裡有 4 個 Group，每個 Group 有 16 pads 的 step 資料）
--------------------------------------------------------------------------------------
0) 硬體與按鍵總覽
會發光 Pad（LedButton0–15）

0..15 對應鍵盤：C,S,D,F,W,E,R,2,3,4,X,V,1,Q,A,Z

Pad 在不同 Mode 會做不同事（這是整台機器核心）

全域功能鍵（你目前的 keybind）

16 = -：Minus

17 = =：Plus

18 = Return：Record

19 = Space：Play

20 = LeftControl：Shift（Modifier）

29 = Erase（不一定有 keybind，但它是功能鍵）

Mode 鍵（LedButton22–28 + 23/24/25/26/27）

22 = MAIN （原本是 KEYS，現在交換）

23 = SOUND

24 = KEYS （原本是 MAIN，現在交換）

25 = TEMPO

26 = SAMPLE

27 = STEP（原 timing）

28 = FX

旋鈕 / 推桿（功能依 Mode 不同）

Knob0：Selected Group Volume

Knob1：KEYS Mode = 選中 Pad 的音量 / 其他 Mode = BPM （原本固定為 BPM）

Knob2：Metronome Level

Slider0：Sidechain Depth （待實作）

Slider1：Master Volume

======================================================================================================

<!-- Layer 0：你現在有哪些「控制元件」
會發光的 LedButton（16 顆）

LedButton0~15（對應鍵盤：C,S,D,F,W,E,R,Alpha2,Alpha3,Alpha4,X,V,Alpha1,Q,A,Z）

你已經把 LED 顏色做在硬體設定（讚，程式只管亮不亮）

不發光的功能鍵（目前用 KeyboardChip 來模擬）

Minus（-）

Equals（+）

Return（record）

Space（play）

LeftControl（shift）

以及你列的「沒有 keybind 的」：fader / keys / sound / main / tempo / sample / timing / fx / erase

旋鈕 / Slider

Knob0 = volume

Knob1 = bpm

Knob2 = metronome

Slider0 =（尚未指定或你已經有想法）

這些是最適合拿來做「連續值」控制的（音量、BPM、swing、FX 深度等）

螢幕拼接

Screen0~2：middle 64×64（3 片）

Screen3~6：right 16×16（4 片）

Screen7~10：left 16×16（4 片）

VideoChip0：作為整張大畫布（可用 VideoChip.Width/Height 取得拼接後總解析度） -->



