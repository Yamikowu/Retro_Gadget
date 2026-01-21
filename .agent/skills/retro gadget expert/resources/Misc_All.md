

# ===== AudioChip.md =====

# Audio Chip

<img src="https://docs.retrogadgets.game/api/modules/AudioChip.png" width="200" align="right">

The AudioChip is used to play audio. AudioChips do not currently need to be connected to speakers.

**⚠️ This page is incomplete and unverified.**

## Properties

### ChannelsCount - `number` **[Read only]**

Number of available channels for this AudioChip. Each channel can independently play an audio sample. If you play a sound on a channel that is already being utilized, it with cut out and be replaced with the new sound.

The number of channels available depends on the size of the chip. These values may change in the full release.

|   Size | Channels |
|-------:|:---------|
|  Small | 4        |
| Medium | 16       |
|  Large | 32       |

```lua
local audio:AudioChip = gdt.AudioChip0

print(audio.ChannelsCount) -- Returns the appropriate number from the table above
```

### Volume - `number`
The global AudioChip volume.


## Methods

### GetSpectrumData(channel `number`) `number[]`
Returns the audio spectrum values of a **channel**. Contains a table of 64 different number values, each one expressing the value of a different frequency.

### GetDspTime() `number`
Returns the current internal AudioChip's DSP time. It is meant to be used in combination with the PlayScheduled method. The returned number is expressed in seconds.

### Play(audioSample `AudioSample`, channel `number`)
Immediately plays an `AudioSample` on a specific **channel**.

### PlayScheduled(audioSample `AudioSample`, channel `number`, dspTime `number`)
Schedule the play of an `AudioSample` at a specific DSP time, expressed in seconds, on the specific **channel**. See `GetDspTime()`.

### PlayLoop(audioSample `AudioSample`, channel `number`)
Immediately plays an `AudioSample` on a specific **channel**, looping it.

### PlayLoopScheduled(audioSample `AudioSample`, channel `number`, dspTime `number`)
Schedule the play of an `AudioSample` at a specific DSP time, expressed in seconds, on the specific channel, looping it.

### Stop(channel `number`)
Stops any audio playing on a specific **channel**.

### Pause(channel `number`)
Pause the audio on a specific **channel**.

### UnPause(channel `number`)
Resumes the audio on a specific **channel**.

### IsPlaying(channel `number`) `boolean`
Returns `true` if the **channel** is currently playing audio.

### IsPaused(channel `number` ) `boolean`
Returns `true` if the **channel** is currently paused.

### GetPlayTime(channel `number` ) `number`
Returns the current play time of the **channel**, expressed in seconds.

### SeekPlayTime(time `number`, channel `number`)
Sets the current position of the play head, for the specific **channel**, expressed in seconds.

### SetChannelVolume(volume `number`, channel `number`)
Sets the current volume for a **channel**, 0-100 range.

### GetChannelVolume(channel `number`) `number`
Gets the current volume for a **channel**, 0-100 range.

### SetChannelPitch(pitch `number`, channel `number`)

Sets the pitch for a **channel**. Acts as a multiplier. A value of 1 means the default pitch for a sample, a value of 2 plays the sample one octave higher.

### GetChannelPitch(channel `number`) `number`
Gets the current pitch of a **channel**.


# ===== CPU.md =====

# CPU

<img src="https://docs.retrogadgets.game/api/modules/CPU.png" width="200" align="right">

The CPU is responsible for most gadget interactivity and runs Lua asset files. CPUs (currently) do not need to be connected to or on the board of any part of the gadget they interact with. They can currently load a single Lua asset.

## Properties

### Source - `Code` **[Read only]**
Source defines what "file" the CPU will run, and is typically set with the multitool inspector. You can set it to any Lua asset. Upon creating a CPU, a code file is created automatically titled CPU0.lua, and it is automatically connected to said CPU.

### Time - `number` **[Read only]**
The time since the gadget is turned on, expressed in seconds.

```lua
local cpu:CPU = gdt.CPU0
function update()
	print(cpu.Time) -- 0.521000027656552 (This will vary)
end
```

### DeltaTime - `number` **[Read only]**
The time elapsed since the last tick, expressed in seconds. Essentially, this is the difference (or _delta_) between the last `update()` call. This is useful to update animations and timers without relying on remembering `Time`, as well as interpolate values smoothly (see "Creating consistent interpolation").

```lua
local cpu:CPU = gdt.CPU0
function update()
	print(cpu.DeltaTime) -- At 60/60 tps, this is roughly 0.01666 repeating.
	-- An example real value is: 0.01600000075995922
end
```

### EventChannels - `{module}` **[Read only]**
Events are a way to run a function when notified by a module, instead of checking values in a loop in `function update()`. This can grant major performance benefits, and is the only way to use some modules.

Each module set in the `EventChannels` array will run the corresponding `eventChannel` function on this CPU when it triggers its event.  
For example, when a module set in `EventChannels[1]` triggers, it will run the `eventChannel1` function.

Each `eventFunction` should have two parameters. The first one is the module that triggered the event (e.g. for `eventChannel1` this would be `EventChannels[1]`). The second paramater is the `Event` itself, provided by the module.

The length of `EventChannels`, and thus the amount of unique modules you can listen to events from, is determined by the CPU size.
|   Size | Channels |
|-------:|:---------|
|  Small | 4        |
| Medium | 16       |
|  Large | 64       |

```lua
-- Example button event, assuming EventChannels[1] = gdt.LedButton0
function eventChannel1(sender:LedButton, arg:LedButtonEvent)
	print(arg.ButtonDown)
end
```

## Remarks

### Creating consistent interpolation

<!-- not sure if retro gadgets handles deltatime already? remove this section if that's the case -->

Making sure the movement of something stays consistent is incredibly important when doing anything relating to such. If you are moving a square at 60 FPS, you want to move it the same distance in 5 FPS as well. However, in most general cases, this does not happen. If you transition from a value of 0 to 100, incrementing by 1 each frame:
```lua
local myNumber:number = 0

-- update() is called each frame
function update()
  myNumber = myNumber + 1
end
```

This would work well in most cases, as long as the framerate is consistent. However, in the case that it isn't, the time it would take for `myNumber` to reach 100 would vary between different framerates. This can present issues in scenarios where you need the incrementation of a variable to be consistent (such as the movement of a character), so it's important to find a way to sync it to the FPS. This practice is applied in most circumstances when it comes to data interpolation that must be consistent, and only involves a few extra characters:

```lua
local myNumber:number = 0
local cpu:CPU = gdt.CPU0 -- Replace this with your CPU

function update()
	myNumber = myNumber + (1 * cpu.DeltaTime)
end
```

Because we multiplied the incrementation value by the DeltaTime, no matter the framerate, in the long run, it will still take the same amount of time for `myNumber` to reach 100.


# ===== Decoration.md =====

# Decoration

<img src="https://docs.retrogadgets.game/api/modules/Decoration.png" width="200" align="right">

Decoration is, well, decoration. They're grip-like indentations in your gadget used for aesthetic purposes. There's also a screw.

Decoration components show up in the gadget, but do not have any methods or properties.

```lua
local decor:Decoration = gdt.Decoration0
-- decor.? ¯\_(ツ)_/¯
```

# ===== FlashMemory.md =====

# Flash Memory
<img src="https://docs.retrogadgets.game/api/modules/FlashMemory.png" width="200" align="right">

Flash Memory persistently stores up to **250KiB** (at the largest variant) of table data. Data saved to Flash Memory is retained when the gadget is switched off or the game is closed.

## Properties

### Usage - `number` **[Read only]**
How much data is being used up in bytes. Never exceeds `Size`.

### Size - `number` **[Read only]**
The total storage in bytes. It varies per chip and remains constant. 
The sizes, in order from the shortest to the longest chip are:

- 4  KiB
- 32 KiB
- 250 KiB (256 KB)

## Methods

### Save(table `{}`) `boolean`
**⚠️ The functionality of this method has not yet been tested.**

Saves table data to memory, **overwriting the previous memory on the chip.** Returns `false` if the remaining memory is insufficient to fit the new data.

```lua
local memory:FlashMemory = gdt.FlashMemory0

memory:Save({"foo", "bar", "baz"})
log( memory:Load()[1] ) -- "foo"
```

### Load() `{}`

Returns everything that is currently loaded in the chip. This is a new copy of the data, meaning modifications to it will not be saved. For example, `memory:Load()[3] = "baz"` would not work.


# ===== GamepadChip.md =====

# GamepadChip

<img src="https://docs.retrogadgets.game/api/modules/GamepadChip.png" width="200" align="right">

The GamepadChip is used to get input from a connected gamepad or controller.

***❔ I don't know how this thing works and it has no official documentation.***

## Properties

### GamepadIndex - `number` **[Read only]**

## Methods

### GetButton(name `InputName`) `InputSource`

### GetAxis(name `InputName`) `InputSource`

### GetButtonAxis(name `InputName`) `InputSource`

## Input Names **[Read only]**
Input names can be accessed by `GamepadChip.`nameOfInput, and are listed below.
 - `LeftStickX`
 - `LeftStickY`
 - `RightStickX`
 - `RightStickY`
 - `ActionBottomRow1`
 - `a`
 - `ActionBottomRow2`
 - `b`
 - `ActionBottomRow3`
 - `c`
 - `ActionTopRow1`
 - `x`
 - `ActionTopRow2`
 - `y`
 - `ActionTopRow3`
 - `z`
 - `LeftShoulder1`
 - `LeftBumper`
 - `LeftShoulder2`
 - `LeftTrigger`
 - `RightShoulder1`
 - `RightBumper`
 - `RightShoulder2`
 - `RightTrigger`
 - `Center1`
 - `Back`
 - `Center2`
 - `Start`
 - `Center3`
 - `Guide`
 - `LeftStickButton`
 - `RightStickButton`
 - `DPadUp`
 - `DPadRight`
 - `DPadDown`
 - `DPadLeft`

# ===== KeyboardChip.md =====

# KeyboardChip

<img src="https://docs.retrogadgets.game/api/modules/KeyboardChip.png" width="200" align="right">

The KeyboardChip is used to get input from a connected keyboard. When connected to something that is interactable, it can allow the component to be controlled via the keyboard.

**_❔ This component is still in the process of being elaborated on._**

## Methods

<!-- TODO: Explain these methods. -->
### GetButton(name `InputName`) `InputSource`

### GetButtonAxis(name `InputName`) `InputSource`

## Event - `KeyboardChipEvent`
The event emitted as part of the [CPU](./CPU.md) event system.

Sent when a key is pressed or released.

### ButtonDown `boolean`
True when a button is down
### ButtonUp `boolean`
True when a button gets releaed
### InputName `InputName`
Name of the key being pressed/released

## Input Names **[Read only]**
Input names can be accessed by `KeyboardChip.`nameOfInput, and are listed below.
- `Return`
- `Space`
- `LeftArrow`
- `RightArrow`
- `DownArrow`
- `UpArrow`
- `Backspace`
- `Escape`
- `Tab`
- `Clear`
- `Pause`
- `Exclaim`
- `DoubleQuote`
- `Hash`
- `Dollar`
- `Percent`
- `Ampersand`
- `Quote`
- `LeftParen`
- `RightParen`
- `Asterisk`
- `Plus`
- `Comma`
- `Minus`
- `Period`
- `Slash`
- `Alpha0`
- `Alpha1`
- `Alpha2`
- `Alpha3`
- `Alpha4`
- `Alpha5`
- `Alpha6`
- `Alpha7`
- `Alpha8`
- `Alpha9`
- `Colon`
- `Semicolon`
- `Less`
- `Equals`
- `Greater`
- `Question`
- `At`
- `LeftBracket`
- `Backslash`
- `RightBracket`
- `Caret`
- `Underscore`
- `BackQuote`
- `A`
- `B`
- `C`
- `D`
- `E`
- `F`
- `G`
- `H`
- `I`
- `J`
- `K`
- `L`
- `M`
- `N`
- `O`
- `P`
- `Q`
- `R`
- `S`
- `T`
- `U`
- `V`
- `W`
- `X`
- `Y`
- `Z`
- `LeftCurlyBracket`
- `Pipe`
- `RightCurlyBracket`
- `Tilde`
- `Delete`
- `Keypad0`
- `Keypad1`
- `Keypad2`
- `Keypad3`
- `Keypad4`
- `Keypad5`
- `Keypad6`
- `Keypad7`
- `Keypad8`
- `Keypad9`
- `KeypadPeriod`
- `KeypadDivide`
- `KeypadMultiply`
- `KeypadMinus`
- `KeypadPlus`
- `KeypadEnter`
- `KeypadEquals`
- `Insert`
- `Home`
- `End`
- `PageUp`
- `PageDown`
- `F1`
- `F2`
- `F3`
- `F4`
- `F5`
- `F6`
- `F7`
- `F8`
- `F9`
- `F10`
- `F11`
- `F12`
- `F13`
- `F14`
- `F15`
- `Numlock`
- `CapsLock`
- `ScrollLock`
- `RightShift`
- `LeftShift`
- `RightControl`
- `LeftControl`
- `RightAlt`
- `LeftAlt`
- `RightCommand`
- `LeftCommand`
- `AltGr`
- `Help`
- `Print`
- `SysReq`
- `Break`
- `Menu`

## Remarks

### How to use the event
The keyboard chip takes advantage of [CPU](.CPU.md) events, which can be hard to wrap your head around at first. The following is a brief tutorial on how to log the name of the key that's currently being pressed or released.

First, place a keyboard chip and a CPU on your gadget and select the CPU with the Multitool:

![Selecting the CPU](./../../../assets/docs/KeyboardChip/SelectingCPU.png)

Then, select `EventChannels` and set the first channel to the keyboard chip.

![Setting the event channel](../../../assets/docs/KeyboardChip/EventChannel.png)

Now go into your CPU's code and add the following function:

```lua
function eventChannel1(sender:KeyboardChip, arg:KeyboardChipEvent)
end
```
Remember that it **must** be global! Prepending the `local` keyword will prevent the CPU from recognizing it. Adding this kind of function will cause the CPU to automatically run it whenever the user presses or released a key.

Now, insert code inside of the function to print whether a key is being pressed or no longer being pressed:

```lua
if arg.ButtonDown then
    log(tostring(arg.InputName) .. " is pressed")
elseif arg.ButtonUp then
    log(tostring(arg.InputName) .. " is not pressed anymore")
end
```

![Multitool output](./../../../assets/docs/KeyboardChip/output.png)

### Multitool configuration

Sometimes, components can be given direct control from the keyboard chip without having to specify the intricacies in code.

<img src="../../../assets/docs/KeyboardChip/KeyboardInput.png">

By using the Multitool, you can provide components such as Sticks with an InputSourceX and an InputSourceY that will control how a keyboard button manipulates the axes it moves upon. When selecting a _NEGATIVE_ and _POSITIVE_ input, NEGATIVE should be the one that moves the stick down or left; in a negative direction, basically. POSITIVE is the opposite. By mapping S to NEGATIVE and W to POSITIVE, we can move the stick up and down with the W (up) and S (down) keys. This method is an abstraction of the manual technique used in code via the KeyboardChip's own methods, and is usually much easier and faster. However, it may not provide the extensibility you need, may be too limited, or may not apply to an object. In that case, manually doing it in a Lua file is the better option.


# ===== MagneticConnector.md =====

# MagneticConnector

<img src="https://docs.retrogadgets.game/api/modules/MagneticConnector.png" width="200" align="right">

Magnetic Connectors allow separated boards to connect and disconnect at set points. Boards connected to each other with a powered magnet (light green, toggleable with the button) will be picked up as one.

## Properties

### AttachedConnector - `MagneticConnector` **[Read only]**
The `MagneticConnector` connected to this one.

### ButtonState - `boolean` **[Read only]**
The state of the physical button on the connector. `true` if the button is being held.

### IsConnected - `boolean` **[Read only]**
`true` if the connector is connected to another one.

## Event - `MagneticConnectorEvent`
The event emitted as part of the [CPU](./CPU.md) event system.

Sent when a `MagneticConnector` is connected to another.

### IsConnected - `boolean`
`true` if the connector is connected to another one.


# ===== PowerButton.md =====

# PowerButton

<img src="https://docs.retrogadgets.game/api/modules/PowerButton.png" width="200" align="right">

The Power Button is the main entrypoint to your gadget. Pressing it toggles "play mode" on and off. During play mode CPUs run and the gadget cannot be edited. Pressing it again will end play mode and return the gadget to its initial state.

The tabs at the end of the power buttons cannot collide with other components and are used to both differentiate between the three types, as well as aid in moving them with the mouse. The different power buttons are:

- Square with a red tab that must be placed on the edge of a straight surface.
- Round with a smaller red tab containing a single ridge. It is the exact same as the red one, except that it is around half as short and lies on the ridges of the gadget.
- Round with a blue tab that is similar to default, however it is able to be placed anywhere that is not an edge, as long as it does not collide with any components.

You can remove the power button (unlike the multitool connector), but you can only have one.

## Properties

### ButtonState - `boolean` **[Read only]**
This is always `false`.
```lua
local button:PowerButton = gdt.PowerButton0
function update()
	print(button.ButtonState) -- "false", always
end
```

# ===== RealityChip.md =====

# RealityChip

<img src="https://docs.retrogadgets.game/api/modules/RealityChip.png" width="200" align="right">

The Reality Chip provides values from the real state of the device, and may do more in the future.

It is curiously labeled "RB", presumably because it is internally called the "Reality Bridge".

## Properties
All current properties refresh every second.

### Cpu.TotalUsage - `number` **[Read only]**
The total CPU usage of the system 0-100. This value is usually not what you would see in Task Manager, as task manager uses a different metric that only it has access to. This may also be a bug with windows.

### Cpu.CoresUsage - `{number}` **[Read only]**
An array that contains the cpu usage of each logical CPU core 0-100.

### Ram.Available - `number` **[Read only]**
Available RAM expressed in MB. This is not the total size, this is remaining memory.

### Ram.Used - `number` **[Read only]**
Used RAM expressed in MB.

You can combine the two RAM metrics into percentage.
```lua
local reality:RealityChip = gdt.RealityChip0

function update()
	local percent = reality.Ram.Used/(reality.Ram.Available + reality.Ram.Used)
	print(percent*100) -- 70.83448438808485 (This will vary)
end
```

### Network.TotalSent - `number` **[Read only]**
Total sent by network interfaces expressed in Mbps.

### Network.TotalReceived - `number` **[Read only]**
Total received from network interfaces expressed in Mbps

# ===== ROM.md =====

# ROM
<img src="https://docs.retrogadgets.game/api/modules/ROM.png" width="200" align="right">

A ROM is used to access user and system assets. It contains the assets placed in a gadget from the assets list, as well as built-in assets.

It is primarily used to load images and audio for use with the [VideoChip](./VideoChip.md) and [AudioChip](./AudioChip.md).

Only one ROM can be in a gadget. Expectedly, it is *read only*.

## Usage
Assets in ROM are accessed by specifying the **namespace** followed by the **type of data**, (plural) and return `{string, (data type)}`. For example:

```lua
---- All spritesheets
gdt.ROM.User.SpriteSheets
---- Get spritesheet named "font"
gdt.ROM.User.SpriteSheets.font
-- OR
gdt.ROM.User.SpriteSheets["font"]
```

The **User** namespace corresponds to files imported into the gadget. These are the files that appear in the **asset list**:

![The asset list](../../../assets/docs/ROM/assets.png)

The **System** namespace corresponds to built-in files, such as the default font.

There are four data types you can query the ROM for:
- `Assets`: Every asset loaded regardless of type.
- `SpriteSheets`: Images, for use with the [VideoChip](./VideoChip.md).
- `Codes`: Lua assets, for use with the [CPU](./CPU.md).
- `AudioSamples`: Sound files, for use with the [AudioChip](./AudioChip.md).


<br>

-------------------------------------------------
<small>💡 ROM stands for Read Only Memory.</small>

# ===== SecurityChip.md =====

# Security Chip
<img src="https://docs.retrogadgets.game/api/modules/SecurityChip.png" width="200" align="right">

The Security Chip has no methods or properties directly, but modifies how your gadget is allowed to be shared and inspected after publishing.

Adding it to your gadget will prevent users from duplicating it on the workshop.

Additionally, you will be able to select which assets are available for inspection. This allows you to, for example, keep your code open-source but hide your sprites. Or, you can hide Lua files with your level data (to prevent spoilers) but keep your engine open-source.

![The asset list, showing an example of locking an image](../../../assets/docs/SecurityChip/Demonstration.png)


<br>

-----------------------------------------------------------------------------------------------------------
<small>Open source gadgets help the whole community learn. Please consider leaving code visible, or opting to forgo a Security Chip altogether. ❤️</small>

# ===== VideoChip.md =====

# VideoChip

<img src="https://docs.retrogadgets.game/api/modules/VideoChip.png" width="200" align="right">

The Video Chip represents the canvas of its connected screens, and is used to draw to them.

## Properties

### Mode - `VideoChipMode`
The buffer mode, which can either be `SingleBuffer` or `DoubleBuffer`. 

A single buffer allows you to work on a single screen buffer that is always changing as new commands are sent. If you were to draw a circle, for example, it would be sent straight to the buffer and get displayed immediately. However, with DoubleBuffer, you are dealing with two different video buffers that alternate regularly. Every frame, the buffer that you are editing alternates; you could be editing buffer A, while buffer B is being projected to the screens the chip is connected to. The next frame, the changes in buffer A would be presented to the screen(s) while any other changes for that frame would be made to buffer B. Generally, this won't make a difference in the way the video is displayed, but if you are experiencing flickering, lag, or stuttering while using SingleBuffer, you should switch to DoubleBuffer.

### Height - `number` **[Read only]**
Height in pixels of the rendering buffer. The area takes in account all the displays connected to this VideoChip.

### Width - `number` **[Read only]**
WIdth in pixels of the rendering buffer. The area takes in account all the displays connected to this VideoChip.

## Methods

### Clear(color `color`)
Clears all the render area with the specified **color**. Usually used before drawing each frame.
```lua
local video:VideoChip = gdt.VideoChip0

function update()
	video:Clear(color.white)
	-- <...>
end
```

### SetPixel(position `vec2`, color `color`)
Sets the pixel at the specified position to the specified **color**.

### SetPixelData(PixelData `PixelData`)
⚠️ **This feature is new and undocumented as of Retro Gadgets 0.1.5, things might change in the future.**  
Draws PixelData to the screen. **Provided PixelData must to be the same size as the VideoChip.**

### BlitPixelData(pos `vec2`, PixelData `PixelData`)
⚠️ **This feature is new and undocumented as of Retro Gadgets 0.1.5, things might change in the future.**  
Draws PixelData to the screen on the specified coordinates. Provided PixelData doesn't have to be the same size as the VideoChip.

<img src="../../../assets/docs/VideoChip/PixelGrid.png" width="200" align="right">


### DrawPointGrid(gridOffset `vec2`, dotsDistance `number`, color `color`)
Draws a dotted grid on the **entire display area**, with an offset. The dotsDistance parameter express the distance in pixels, on both axis, between dots. This is a strange function, but can be uses for backgrounds.
```lua
local video:VideoChip = gdt.VideoChip0

function update()
	video:Clear(color.blue)
	video:DrawPointGrid(vec2(0,3), 3, color.white)
end
```

### DrawLine(start `vec2`, end `vec2`, color `color`)
Draws a line from position start to position end, using the specified color.

### DrawCircle(position `vec2`, radius `number`, color `color`)
Draws an empty circle at the specified position, with the specified radius, in the specified color.

### FillCircle(position `vec2`, radius `number`, color `color`)
Draws a filled circle at the specified position, with the specified radius, in the specified color.

### DrawRect(position1 `vec2`, position2 `vec2`, color `color`)
Draws an empty rect from position1 to position2, in the specified color.

### FillRect(position1 `vec2`, position2 `vec2`, color `color`)
Draws a filled rect from position1 to position2, in the specified color.

### DrawTriangle(position1 `vec2`, position2 `vec2`, position3 `vec2`, color `color`)
Draws an empty triangle with vertices in position1, position2 and position3, in the specified color.

### FillTriangle(position1 `vec2`, position2 `vec2`, position3 `vec2`, color `color`)
Draws a filled triangle with vertices in position1, position2 and position3, in the specified color.

<img src="../../../assets/docs/VideoChip/ExampleImageDrawing.png" width="200" align="right">

### DrawSprite(position `vec2`, spriteSheet `SpriteSheet`, spriteX `number`, spriteY `number`, tintColor `color`, backgroundColor `color`)
Draws a specific sprite frame from the spriteSheet. **Position** is for the position on the screen. **SpriteSheet** is a `SpriteSheet` loaded from assets. **SpriteX** and **Y** determine the offset for which sprite to draw, based on the zoom grid in the editor **(not pixels)**. **TintColor** allows you to multiply the sprite color (set to `color.white` to draw the sprite as-is). **BackgroundColor** can be set to transparent (`color.clear`) to keep transparency.
```lua
-- Assets
local spriteSheet:SpriteSheet = gdt.ROM.User.SpriteSheets.ExampleImageAsset

-- Hardware
local video:VideoChip = gdt.VideoChip0

-- Update
function update()
	video:Clear(color.white)
	video:DrawSprite(vec2(5,5), spriteSheet, 0, 0, color.white, color.clear)
end
```
<img src="../../../assets/docs/VideoChip/ExampleImageAsset.png" style="max-width: 400px">

### DrawCustomSprite(position `vec2`, spriteSheet `SpriteSheet`, spriteOffset `vec2`, spriteSize `vec2`, tintColor `color`, backgroundColor `color`)
⚠️ **This feature is new, as of Retro Gadgets 0.1.3, and not fully tested yet.**  
Draws **a portion** of the spritesheet, `SpriteSheet` (defined by **spriteOffset** and **spriteSize**), without taking the standard grid into account, with **spriteX** and **spriteY** being replaced with **spriteOffset** and **spriteSize**.

<img src="../../../assets/docs/VideoChip/SpriteFont.png" width="200" align="right">

### DrawText(position `vec2`, fontSprite `SpriteSheet`, text `string`, textColor `color`, backgroundColor `color`)
Writes **text** to the canvas, using **fontSprite** as the font to be displayed. **fontSprite** is a special kind of SpriteSheet representing a textual font that can be created inside of the sprite editor.
```lua
-- Assets
local spriteFont = gdt.ROM.System.SpriteSheets.StandardFont

-- Hardware
local video:VideoChip = gdt.VideoChip0

-- Update
function update()
	video:Clear(color.black)
	video:DrawText(vec2(5,5), spriteFont, "Hello!", color.yellow, color.clear)
end
```


### RasterSprite(position1 `vec2`, position2 `vec2`, position3 `vec2`, position4 `vec2`, spriteSheet `SpriteSheet`, spriteX `number`, spriteY `number`, tintColor `color`, backgroundColor `color` )
Draws a specific sprite frame from the spriteSheet mapping it on a quad identified by position1, position2, position3, and position4. The locations of `position1`, `position2`, `position3` and `position4` are the top-left, top-right, bottom-right and bottom-left respectively. 

### RasterCustomSprite(position1 `vec2`, position2 `vec2`, position3 `vec2`, position4 `vec2`, spriteSheet `SpriteSheet`, spriteOffset `vec2`, spriteSize `vec2`, tintColor `color`, backgroundColor `color`)
⚠️ **This feature is new, as of Retro Gadgets 0.1.3, and not fully tested yet.**  
Draws a portion of the spritesheet, `SpriteSheet` (defined by `spriteOffset` and `spriteSize`), without taking the standard grid into account, onto a quad defined by `position1`, `position2`, `position3`, and `position4`. The locations of `position1`, `position2`, `position3` and `position4` are the top-left, top-right, bottom-right and bottom-left respectively, as with `RasterSprite`.

### DrawRenderBuffer(position `vec2`, renderBuffer `RenderBuffer`, width `number`, height `number`)
Draws a render buffer (supposedly coming from **Webcam** component) at the desired position, width and height.


# PixelData
⚠️ **This feature is new and undocumented as of Retro Gadgets 0.1.5, things might change in the future.**

`PixelData` are buffers you can draw to, similar to the VideoChip itself.  
As PixelData lives entirely in Lua, draw calls on it (such as `SetPixel`) are much faster the same call on the VideoChip. You can later draw the entire PixelData to a VideoChip at once.

## Properties

### Height - `number` **[Read only]**
<!-- Making it readonly because when you try to write to the variable, it demands `userdata` instead of number -->
Height of the PixelData.

### Width - `number` **[Read only]**
<!-- Same as above-->
Width of the PixelData.

## Constructors

### new(width `number`, height `number`, color `color`) `PixelData`
Creates a new instance of PixelData. `color` defines the color every pixel will be when initialized.

## Methods

### Clear(color `color`)
Clears the PixelData to a specified color.

### SetPixel(x `number`, y `number`, color `color`)
Sets the specified pixel to the color provided.

### GetPixel(x `number`, y `number`) `color`
Returns the color of a pixel on the `x` and `y` axis specified.

## Example usage
<img src="./../../../assets/docs/VideoChip/PixelData.gif" width="250" align="right">

```lua
local vc = gdt.VideoChip0
local pixelData = PixelData.new(128, 128, color.clear)
local z = 0

function update()
	z += 0.01
	for y = 1, 128 do
 		for x = 1, 128 do
			-- Get perlin noise value
			local noise = math.noise((x + 0.5) / 16, (y + 0.5) / 16, z)
			-- Convert to color
			local color_value = math.floor((noise + 1) / 2 * 255)
			local col = Color(color_value, color_value, color_value)
			pixelData:SetPixel(x, y, col)
		end
	end
	--[[
		Here the PixelData *has* to be the same size as the
		VideoChip because we're using `SetPixelData`
		instead of `BlitPixelData`.
	--]]
	vc:SetPixelData(pixelData)
end
```



# Related types

## `vec2`
vec2 is a two dimensional vector, usually used to point to screen coordinates. Basically a single value that represents two numbers. You can make a new vec2 easily, and then access its properties with `x` and `y`.
```lua
local pos:vec2 = vec2(20,10)
print(pos.X) -- 20
print(pos.Y) -- 10
```
`vec2(0,0)` is the top left corner of the canvas.

There is also vec3, but it is not usually used for screens. You may use it for organization.

## `color`
`color` represents a color, and is used for LEDs or for drawing to the screen. You may construct a color in a few ways.
```lua
Color(r, g, b) -- Values 0-255
ColorRGBA(r, g, b, a) -- Alpha is also 0-255, 0 is transparent
ColorHSV(h, s, v) -- Hue is 0-360, the other values are 0-100
```
There are a few built in colors, such as `color.blue` or `color.black`. In the future, these will be listed in a dedicated page for `color`.

You may access `R`, `G`, `B`, and `A` on a `color`.

## `SpriteSheet`
See `DrawSprite(...)`


# Additional resources
The built-in **RasterBoy** gadget is great to get a better understanding of how graphics work. 


# ===== Wifi.md =====

# Wifi
<img src="https://docs.retrogadgets.game/api/modules/Wifi.png" width="200" align="right">

Wifi is a chip that allows you to send and receive data other the internet. It can only be placed on the edge of a gadget and has two indicators. The one on the left activates when something is being uploaded, and the one on the right activates when something is being downloaded.

**⚠️ This page is incomplete and unverified.**

## Properties

### AccessDenied `boolean`
Is true when the Wifi chip is unable to function due to the gadget's permissions being improperly set. To remedy this, go into your gadget settings menu, click permissions, and then turn on the setting for data transmit.

## Methods
Requests sent by the chip return a `number` that represents its handler, which can be used to represent it later.

### WebGet(url `string`) `number`
Sends a GET request to the specified URL.

### WebPutData(url `string`, data `string`) `number`
Sends a PUT request to the specified URL.

### WebPostData(url `string`, data `string`) `number`
Sends a POST request to the specified URL.

### WebPostForm(url `string`, form `{}`) `number`

### WebCustomRequest(url `string`, method `string`, customHeaderFields `{}`, contentType `string`, contentData `string`) `number`
Sends a custom `method` request to `url`. Should only be used if you know your way around HTTP.

### WebAbort(handle `number`) `boolean`
Cancel any running transmissions. `handle` is the number returned by request functions. You'll need to save them to a variable if you want to control them later.

```lua
local req = gdt.Wifi0:WebGet("http://example.com")
-- ...
gdt.Wifi0:WebAbort(req)
```

### GetWebUploadProgress(handle `number`) `number`
Return the current upload progress of the request specified, from 0 to 100.

### GetWebDownloadProgress(handle `number`) `number`
Return the current download progress of the request specified, from 0 to 100.

### ClearCookieCache()
Clear cookies from all websites.

### ClearUrlCookieCache(url `string`)
Clear cookies from a specific website.


## Event - `WifiWebResponseEvent`
The event emitted as part of the [CPU](./CPU.md) event system.

Sent when a web request is completed.

⚠️ This section requires further investigation.

### RequestHandle - `number`
### ResponseCode - `number`
The [HTML response code](https://developer.mozilla.org/en-US/docs/Web/HTTP/Status) provided by the request. Ideally, it should be `200`,"OK".
### IsError - `boolean`
Returns true if an error was encountered.
### ErrorType - `string`
### ErrorMessage - `string`
If an error was encountered, displays its information.
### ContentType - `string`
Displays the [content type](https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/Content-Type) of the information returned. For example, an HTML document would have the ContentType of `text/html`.
### Text - `string`
Text contains the body of the result, represented as a single string. What this means will depend on the content type of the page. A normal HTML page will return its source, whereas a RESTful API will return stringified JSON data.


## Remarks

### How to use
The wifi chip takes advantage of [CPU](./CPU.md) events, which can be hard to wrap your head around at first. The following is a brief tutorial on how to send a simple GET request.

First, place a Wifi chip and a CPU on your gadget and select your CPU with your Multitool:

![Selecting the CPU](../../../assets/docs/Wifi/SelectCPU.png)

Then, select EventChannels and set the first event channel to be your Wifi chip.

![Setting the event channel](../../../assets/docs/Wifi/EventChannel.gif)

Now go into your CPU's code and add the following function:

```lua
function eventChannel1(sender:Wifi, arg:WifiWebResponseEvent)
end
```

Remember that it MUST be global! Prepending the local keyword will prevent the CPU from recognizing it. Adding this kind of function will cause the CPU to automatically run it whenever the Wifi chip allocated to the first EventChannel finishes a request.

Now, insert code inside of the function to handle the request. You can use arg to access the data returned. For example, to print "OK" if the response code is 200, insert this into your function:

```lua
if arg.ResponseCode == 200 then
  log("OK")
end
```