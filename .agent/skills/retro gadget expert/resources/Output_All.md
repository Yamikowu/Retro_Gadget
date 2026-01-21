

# ===== Gauge.md =====

# Gauge

<img src="https://docs.retrogadgets.game/api/modules/Gauge.png" width="200" align="right">

**The Gauge module's API is exposed as `AnalogGauge`.**

The Gauge is an aesthetic output device that roughly displays a fractional value.

**The needle has momentum and will ease and bounce to new values,** even when the gadget is turned off or initially turned on.

## Properties

### Value - `number`
A position from 0 to 100, with 0 being the very left side of the range (labeled - ) and 100 being the right side (labeled + )

![The extremes of the Gauge](../../../assets/docs/Gauge/Gauge.png)


## Examples

### Controlling a Gauge with a Knob
```lua
local gauge:AnalogGauge = gdt.Gauge0
local knob:Knob = gdt.Knob0

function update()
	gauge.Value = (knob.Value + 100) / 2
end
```


# ===== Lcd.md =====

# Lcd

<img src="https://docs.retrogadgets.game/api/modules/Lcd.png" width="200" align="right">

**The Lcd module's API is exposed as `LcdDisplay`.**

The Lcd can display a string of up to 32 characters, with a customizable foreground and background color.

The Lcd's display is 16x2. The **Lcd will not perform any word wrapping**, and will split words when moving to the next line.

## Properties

### Text - `string`
The text to display. It will be displayed starting at the top left and wrapping after 16 characters. Text that cannot fit will be clipped.
```lua
local display:LcdDisplay = gdt.Lcd0
display.Text = "Hello! How are  you today?"
--Extra space between are and you to avoid splitting word
```
![Text on an Lcd](../../../assets/docs/Lcd/Lcd.png)

#### Formatting lines automatically

You can use Lua's built-in function [`string.format`](https://www.lua.org/manual/5.3/manual.html#pdf-string.format) to organize each line independently from each other, assuming they both are no longer than 16 characters.

```lua
LCD.Text = string.format("%- 16s%- 16s",line1, line2)
```
If these lines can be longer, you can crop them either to keep the first or last characters : 
```lua
-- this will crop from the start of the string:
line1 = string.sub(line1, 1, 16)
-- this will crop from the end of the string:
line1 = string.sub(line1, math.max(1,string.len(line1)-15))
```

### BgColor - `color`
Background color for the Lcd.

### TextColor - `color`
The color for the displayed text.


# ===== Led.md =====

# Led

<img src="https://docs.retrogadgets.game/api/modules/Led.png" width="200" align="right">

The Led is a basic output device capable of displaying a color. Light emitted by the Led is physical and will light nearby modules and objects.

## Properties

### State - `boolean`
Whether the Led should be on. If `true`, the Led emits light of `Color`. If `false`, the Led does not emit light. The initial value can be set with the multitool inspector.

Not emitting light is similar to trying to emit light with the color black.

### Color - `color`
The color of the Led, which will be emitted when `State` is `true`. This can be set programmatically at any time. The initial value can be set with the multitool inspector.

# ===== LedMatrix.md =====

# LedMatrix

<img src="https://docs.retrogadgets.game/api/modules/LedMatrix.png" width="200" align="right">

An LedMatrix is an 8x8 matrix of [Led](./Led.md)s. It is recommended you read the Led API for information on how individual Leds function, this module is simply a composite.

## Properties

### States - `{{boolean}}`
A 2D table of [Led](./Led.md) states. Addressed with [column][row].

### Colors - `{{color}}`
A 2D table of [Led](./Led.md) colors. Addressed with [column][row].

# ===== LedStrip.md =====

# LedStrip

<img src="https://docs.retrogadgets.game/api/modules/LedStrip.png" width="200" align="right">

An LedStrip is a row of [Led](./Led.md)s. It is recommended you read the Led API for information on how individual Leds function, this module is simply a composite.

There are multiple variants of the Led Strip, with **different row length** and aesthetics.

## Properties

### States - `{boolean}`
A 1D table of [Led](./Led.md) states.

### Colors - `{color}`
A 1D table of [Led](./Led.md) colors.

# ===== Screen.md =====

# Screen

<img src="https://docs.retrogadgets.game/api/modules/Screen.png" width="200" align="right">

The Screen module displays the visuals of a [VideoChip](../misc/VideoChip.md). **Screens can be seamlessly placed next to each other** and assigned to the same VideoChip to make larger screens. **Screen composites do not need to be square.**

## Properties

### VideoChip - `VideoChip`
The VideoChip this screen belongs to. Multiple screens can be assigned to the same VideoChip to make a larger screen. _This can be set dynamically, but is usually set with the multitool inspector._

### Offset - `vec2`
The difference between this screen's top-left corner and the top-left corner of the VideoChip canvas.
### Width - `number`
### Height - `number`

# ===== SegmentDisplay.md =====

# SegmentDisplay

<img src="https://docs.retrogadgets.game/api/modules/SegmentDisplay.png" width="200" align="right">

## Properties 

### States - `{{boolean}}`
A table that maps the lit/unlit state of all the Leds in the display.

Each segment can be accessed in the table starting from the top of the display to the period in the display in a clockwise fashion as shown in the image below.

<img src="../../../assets/docs/SegmentDisplay/ReferenceSegmentDisplay.png">

<!-- So if you wanted to display 2 for example, you would need to turn on 1, 2, 4, 5, and 7.

<img src="../../../assets/docs/SegmentDisplay/ExampleSegmentDisplay.png" width="300"> -->

### Colors - `{{color}}`
A table that maps the color of all the Leds in the display.


## Methods

### ShowDigit(groupIndex `number`, digit `number`)
Show a digit automatically. Can only display 0-9, and **will not automatically write larger numbers.**

`groupIndex` is used on larger SegmentDisplays to determine which digit to write to, starting at 1 from the left.

```lua
gdt.SegmentDisplay0:ShowDigit(2,5)
```
![An example of the digit 5 being printed in the second index from the left.](../../../assets/docs/SegmentDisplay/ExampleDisplayDigit.png)

### SetDigitColor(groupIndex `number`, color `color`)
Like `ShowDigit`, but will set the color for all segments responsible for a digit.

# ===== Speaker.md =====

# Speaker

<img src="https://docs.retrogadgets.game/api/modules/Speaker.png" width="200" align="right">

**❔The behavior of this component is currently being investigated.**

Speakers possibly enable [AudioChip](../misc/AudioChip.md)s to be heard. They come in various shapes and sizes.

## Properties

### State - `boolean`
This does not appear to do anything.