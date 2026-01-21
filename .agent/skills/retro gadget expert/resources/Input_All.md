

# ===== DPad.md =====

# DPad

<img src="https://docs.retrogadgets.game/api/modules/DPad.png" width="200" align="right">

DPads are similar to [Sticks](Stick.md), except that they can only output one extreme at a time.

## Properties

### X - `number` **[Read only]**
-100 when the DPad is being pressed to the left, 100 when being pressed to the right. 0 otherwise.

### Y - `number` **[Read only]**
100 when the DPad is being pressed upwards, -100 when being pressed downwards. 0 otherwise.

## Input sources
Properties for use with the [GamepadChip](../misc/GamepadChip.md) or [KeyboardChip](../misc/KeyboardChip.md).

### InputSourceX - `InputSource`
### InputSourceY - `InputSource`

## Event - `DPadValueChangeEvent`
The event emitted as part of the [CPU](../misc/CPU.md) event system.

Sent when the value is changed.

### X - `number`
### Y - `number`





# ===== Keypad.md =====

# Keypad

<img src="https://docs.retrogadgets.game/api/modules/Keypad.png" width="200" align="right">

Keypads are a grid of buttons, which report state in several 4x4 tables. They can be given symbols with the multitool, but unlike most buttons are not LEDs.

## Properties

### ButtonsState - `{{boolean}}` **[Read only]**
A multi-dimensional table mapping the state of each button to a boolean value.
The table must be addressed with [column][row]. Each table cell returns `true` if the corresponding button is being held down, otherwise `false`.

### ButtonsDown - `{{boolean}}` **[Read only]**
Like `ButtonsState`, but only `true` for the frame the corresponding button is initially held down.

### ButtonsUp - `{{boolean}}` **[Read only]**
Like `ButtonsState`, but only `true` for the frame the corresponding button is released.

## Event - `KeypadButtonEvent`
The event emitted as part of the [CPU](../misc/CPU.md) event system.

Sent when a button state is changed.

### X - `number`
The X index of the button that has changed.
### Y - `number`
The Y index of the button that has changed.
### ButtonDown - `boolean`
### ButtonUp - `boolean`

## Hardware
These properties can be set with the multitool inspector, but cannot be set in software.

### Symbols - `{{Symbol}}` *(hardware)*
A table of symbols to display on the corresponding buttons. Symbols can be painted with the paint tool to be a different color than the background, but all symbols in a Keypad will be the same color.


# ===== Knob.md =====

# Knob

<img src="https://docs.retrogadgets.game/api/modules/Knob.png" width="200" align="right">

Knobs are 1D input devices which angle from pointing all the way to the left (a value of -100) to pointing all the way to the right (a value of 100). Knobs are adjusted by dragging the mouse left and right. Currently, Knobs act like [sliders](Slider.md), and only represent a 1D axis, **they cannot point downward**.

## Properties

### Value - `number` 
The position of the knob, ranging from -100 (pointing fully left), between 0 (pointing fully up), to 100 (pointing fully right). You can set this from software to programmatically move the Knob. For realism, it is recommended you animate any changes to the Knob, as otherwise it will simply snap to new values.

### IsMoving - `boolean` **[Read only]**
`true` if the user currently is holding the Knob with the mouse. This should not be used to detect changes, as it is not set when a value is changed with the scrollwheel. This can instead be used to, for example, avoid trying to set the knob to a specific value while it is still being interacted with.

## Event - `KnobValueChangeEvent`
The event emitted as part of the [CPU](../misc/CPU.md) event system.

Sent when the value is changed.

### Value - `number`

# ===== LedButton.md =====

# LedButton

<img src="https://docs.retrogadgets.game/api/modules/LedButton.png" width="200" align="right">

The most abundant input component. Almost all buttons are actually LedButtons, for versatility. They come in many shapes and sizes, none of which are the image used in this article. They are simple on/off inputs, typically held with the mouse, which double as output devices for a single color value.

Light cast by LedButtons is physical and will light unlit LedButtons and other components.

## Properties

### ButtonState - `boolean` **[Read only]**
`true` if the button is currently held down, `false` otherwise.

### ButtonDown - `boolean` **[Read only]**
`true` for the first tick the button starts being held. Useful for performing actions only one time per hold.

### ButtonUp - `boolean` **[Read only]**
`true` for the first tick the button stops being held. 

### LedState - `boolean`
Whether the Led should be on. If `true`, the button emits light of `LedColor`. If `false`, the button does not emit light. The initial value can be set with the multitool inspector.

Not emitting light is similar to trying to emit light with the color black.

### LedColor - `color`
The color of the Led, which will be emitted when `LedState` is `true`. This can be set programmatically at any time. The initial value can be set with the multitool inspector.


## Input sources
Properties for use with the [GamepadChip](../misc/GamepadChip.md) or [KeyboardChip](../misc/KeyboardChip.md).

### InputSource - `InputSource`

## Event - `LedButtonEvent`
The event emitted as part of the [CPU](../misc/CPU.md) event system.

Sent when the button is pressed or released.

### ButtonDown - `boolean`
True if this event is for a button beginning to be held.
### ButtonUp - `boolean`
True if this event is for when a button stops being held.

## Hardware
These properties can be set with the multitool inspector, but cannot be set in software.

### Symbol - `Symbol` *(hardware)* ⚠️ Not available in all variants.
A symbol to display on the button. Symbols can be painted with the paint tool to be a different color than the background. **Smaller LedButtons do not have this property.**

# ===== ScreenButton.md =====

# ScreenButton

<img src="https://docs.retrogadgets.game/api/modules/ScreenButton.png" width="200" align="right">

The Screen Button is a combination of both a button and [Screen](../output/Screen.md). As such, it functions as both an input and output device. **It is sorted under Input.**


## Properties

### VideoChip - `VideoChip`
The [VideoChip](../misc/VideoChip.md) the [Screen](../output/Screen.md) part of this button is bound to.

### ButtonState - `boolean` **[Read only]**
`true` if the button is currently held down, `false` otherwise.

### ButtonDown - `boolean` **[Read only]**
`true` for the first tick the button starts being held. Useful for performing actions only one time per hold.

### ButtonUp - `boolean` **[Read only]**
`true` for the first tick the button stops being held. 


## Input sources
Properties for use with the [GamepadChip](../misc/GamepadChip.md) or [KeyboardChip](../misc/KeyboardChip.md).

### InputSource - `InputSource`


## Event - `ScreenButtonEvent`
The event emitted as part of the [CPU](../misc/CPU.md) event system.

Sent when the button is pressed or released. Identical to [LedButton](./LedButton.md)'s event.

### ButtonDown - `boolean`
True if this event is for a button beginning to be held.
### ButtonUp - `boolean`
True if this event is for when a button stops being held.

# ===== Slider.md =====

# Slider

<img src="https://docs.retrogadgets.game/api/modules/Slider.png" width="200" align="right">

The slider is a 1D draggable input device that can be oriented in several directions. It is similar to a [Knob](./Knob.md) in interaction.


## Properties

### Value - `number`
The positional value of the slider, ranging from 0 to 100.

### IsMoving - `boolean` **[Read only]**
`true` if the user currently is holding the Slider with the mouse. This should not be used to detect changes, as it is not set when a value is changed with the scrollwheel. This can instead be used to, for example, avoid trying to set the Slider to a specific value while it is still being interacted with.

## Event - `SliderValueChangeEvent`
The event emitted as part of the [CPU](../misc/CPU.md) event system.

Sent when the value is changed.

### Value - `number`


# ===== Stick.md =====

# Stick

<img src="https://docs.retrogadgets.game/api/modules/Stick.png" width="200" align="right">

**The Stick module's API is exposed as `AnalogStick`.**

Sticks are 2D input devices which report offset when dragged with a mouse, and reset to origin when not being interacted with. The maximum range of a stick is a circular shape, so at non cardinal angles the components will not be at their extremes, but the magnitude of their resultant vector will be 100.

## Properties

### X - `number` **[Read only]**
The position of the stick along the X axis, ranging from -100 to 100.

### Y - `number` **[Read only]**
The position of the stick along the Y axis, ranging from -100 to 100.

## Input sources
Properties for use with the [GamepadChip](../misc/GamepadChip.md) or [KeyboardChip](../misc/KeyboardChip.md).

### InputSourceX - `InputSource`
### InputSourceY - `InputSource`

## Event - `StickValueChangeEvent`
The event emitted as part of the [CPU](../misc/CPU.md) event system.

Sent when the value is changed.

### X - `boolean`
### Y - `boolean`

# ===== Switch.md =====

# Switch

<img src="https://docs.retrogadgets.game/api/modules/Switch.png" width="200" align="right">

Switches are boolean inputs which toggle state when clicked. They come in many shapes and sizes, and most are rotatable.


## Properties

### State - `boolean`
The state of the switch. Toggles between `true` and `false` every time the switch is clicked. The initial state can be set with the multitool inspector.


## Event - `SwitchStateChangeEvent`
The event emitted as part of the [CPU](../misc/CPU.md) event system.

Sent when the value is changed.

### State - `boolean`


## Hardware
These properties can be set with the multitool inspector, but cannot be set in software.

### Symbol - `Symbol` *(hardware)* ⚠️ Only available on a single variant.
A symbol to display on the switch. Symbols can be painted with the paint tool to be a different color than the background. **Only the side-mounded cassette toggle button has a symbol slot.**

# ===== Webcam.md =====

# Webcam

<img src="https://docs.retrogadgets.game/api/modules/Webcam.png" width="200" align="right">

The webcam allows you to get a `RenderBuffer` of the real webcam on the device running Retro Gadgets. You can use this to draw the camera feed to a screen with a [VideoChip](../misc/VideoChip.md).


## Properties

### RenderTarget - `VideoChip`
The [VideoChip](../misc/VideoChip.md) this camera is streaming contents to. Only this VideoChip can draw the `RenderBuffer` retrieved by this Webcam.

### AccessDenied - `boolean`
If this gadget has not been granted camera permission from the Permissions panel in the multitool.

### IsActive - `boolean`

### IsAvailable - `boolean`
If the host computer has a camera able to be used.


## Methods

### GetRenderBuffer() `RenderBuffer`
Gets the camera `RenderBuffer`. The render buffer obtained can then be fed to the `DrawRenderBuffer` method of the [VideoChip](../misc/VideoChip.md) module. **Only the VideoChip defined as `RenderTarget` can draw the buffer.**

## Event - `WebcamIsActiveEvent`
The event emitted as part of the [CPU](../misc/CPU.md) event system.

Sent when the Webcam active state is changed.

### IsActive - `boolean`
### IsAvailable - `boolean`
### AccessDenied - `boolean`