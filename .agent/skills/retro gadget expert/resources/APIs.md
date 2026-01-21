

# ===== Code structure.md =====

# Code structure

## [Setting up your gadget](https://docs.retrogadgets.game/interfaces/structure.html#setting-up-your-gadget)

The CPU will run your entire Lua code from top to bottom, once. Statements will run in the order you write them in, and you can only reference what has already been declared. For example, if you have a method that uses a value stored in the variable `player_x`, the following example code in isolation will not work:

```lua

drawMyPlayer(player_x, player_y)

local player_x = 10
local player_y = 10

```

Before you can use those variables, their declaration needs to come first:

```lua

local player_x = 10
local player_y = 10

drawMyPlayer(player_x, player_y)

```

Note also that this is only a simplified code example and the method `drawMyPlayer` is illustrative and not a global that already exists in Retro Gadgets.

Since everything on the root of the Lua script is run through once, you can place all of your gadget's setup statements there. They will run on the first tick of the gadget only.

## [Update function](https://docs.retrogadgets.game/interfaces/structure.html#update-function)

To make your code repeat for every tick that your gadget is powered on, Retro Gadgets expects a specially named `update` function like so:

```lua

local player_x = 10
local player_y = 10

function update()
    drawMyPlayer(player_x, player_y)
end

```

In this case, `player_x` and `player_y` are set up only at the power up of the gadget and then are not set again. Meanwhile at every single tick of the gadget, the method `drawMyPlayer` is called to run.

You can declare your `update` function anywhere in your script, as long as you follow the rule that anything it uses must be declared before it as explained above.

## [Other special functions](https://docs.retrogadgets.game/interfaces/structure.html#other-special-functions)

Just like how Retro Gadgets expects a function specifically named `update` to run it at every tick, it also expects specifically named functions to work with [events](https://docs.retrogadgets.game/interfaces/glossary.html#events). Your CPU will have a number of [event channels](https://docs.retrogadgets.game/modules/CPU.html#EventChannels) it supports, and for each one of them you can define a function that will be run when each of those channels gets triggered. The function must be named `eventChannelN` where `N` is replaced by the number of the channel you're expecting events on.

For example, if you have a [KeyboardChip](https://docs.retrogadgets.game/modules/KeyboardChip.html) connected to your CPU's event channel **2**:

```lua

function eventChannel2(sender, event)
    if (event.ButtonDown) then
        log("user pressed " .. event.InputName)
    end
end

```

This will run, and print on the [Multitool debug screen](https://docs.retrogadgets.game/interfaces/multitool.html), only each time the user presses down a key (which is when the event is triggered).

## [Using `require()`](https://docs.retrogadgets.game/interfaces/structure.html#using-require)

Retro Gadgets supports the `require` function built into Lua to make it easier to modularize your source code into separate files. To use the `require` function, the file you're trying to import must also be present [in your gadget's assets](https://docs.retrogadgets.game/guide/multitool.html#asset-list), and it must return a table with values you want to use in your main file. For example:

`utils.lua`:

```lua

utils = {}

function utils.min(a, b)
    if (a < b) then return a end
    return b
end

function utils.max(a, b)
    if (a > b) then return a end
    return b
end

return utils

```

This file, named `utils.lua` returns a table which has been populated with two functions, `min`and `max` which return the smallest and the largest of two numbers respectively.

`CPU0.lua`:

```lua

local utils = require("utils.lua")

log(tostring(utils.min(2,4)))

```

The `CPU0.lua` file, which is what will run in our CPU, first imports the table returned by the file `utils.lua` into its own local variable named `utils`, then uses the `min` function from there to print out the smallest number between 2 and 4.

# ===== Desk methods.md =====

# Desk methods

## [Lamp](https://docs.retrogadgets.game/interfaces/desk.html#lamp)

These methods control the desk lamp on your workbench.

> desk.GetLampState( ) boolean
> 
> 
> Returns `true` if the lamp is on, `false` otherwise.
> 

> desk.SetLampState( state boolean )
> 
> 
> Passing `true` to `state` will set the lamp on, and `false` will turn it off.
> 

> desk.SetLampColor( color color )
> 
> 
> Sets the lamp's color to `color`.
> 

## [Minitool](https://docs.retrogadgets.game/interfaces/desk.html#minitool)

These methods control the [Minitool status screen](https://docs.retrogadgets.game/guide/getting-started.html#minitool) on your desk.

In all methods containing the argument `persistent`, this argument tells whether to keep the message forever or if it should disappear after a few seconds.

> desk.ShowMessage( message string, persistent boolean )
> 
> 
> Displays a message `message` with a blue background.
> 

> desk.ShowWarning( message string, persistent boolean )
> 
> 
> Displays a message `message` with a flashing yellow background.
> 

> desk.ShowError( message string, persistent boolean )
> 
> 
> Displays a message `message` with a flashing red background.
> 

> desk.HideMessage( )
> 
> 
> If there is currently a persistent message being displayed, this will clear the Minitool.
>

# ===== Glossary.md =====

# Glossary

Here is a basic understanding of some of the terms used in RetroGadgets for handling modules and other functions. For a more in-depth overview, check out the [official Lua document on Object-Oriented programming](https://www.lua.org/pil/16.html).

## [Objects](https://docs.retrogadgets.game/interfaces/glossary.html#objects)

An object is an instantiation of a class. Each module in your gadget is an instance of their type of module, therefore they're objects. For example, [`LcdDisplay`](https://docs.retrogadgets.game/modules/LcdDisplay.html) is a type of module for text LCD displays, but to refer to the first LCD display in your gadget specifically you use `gdt.Lcd0`. The name of each individual object on your gadget can be checked using the [Multitool](https://docs.retrogadgets.game/guide/multitool.html#bottom-screen). All of your gadget's modules can be found inside `gdt` as a [table](https://docs.retrogadgets.game/types/Builtin.html#table).

Note that modules which can only appear once in your gadget, such as [ROM](https://docs.retrogadgets.game/modules/ROM.html) and [PowerButton](https://docs.retrogadgets.game/modules/PowerButton.html) won't have a number at the end of their names in the `gdt` table, for example `gdt.ROM` and `gdt.PowerButton`.

## [Properties](https://docs.retrogadgets.game/interfaces/glossary.html#properties)

A property is a value that can be read or set in an object. For example, it can be used to check the current condition of a module, or modify it.

It should be called with `object.property`.

Examples:

```lua

gdt.Led0.State = gdt.LedButton0.ButtonState

```

This sets the state of a [LED](https://docs.retrogadgets.game/modules/Led.html) `Led0` to be the same as the incoming state of the [button](https://docs.retrogadgets.game/modules/LedButton.html) `LedButton0`. What will happen is that the LED will turn on as long as the button is pressed down.

```lua

gdt.Lcd0.Text = "Hello world!"

```

This will set the text property of an [LCD screen](https://docs.retrogadgets.game/modules/LcdDisplay.html) `Lcd0` to the [string](https://docs.retrogadgets.game/types/Builtin.html#string) "Hello world!", displaying it.

In this document:

> property typeread only
> 
> 
> description of the property
> 

The name of the property is highlighted in bold. The [type](https://docs.retrogadgets.game/types.html) of that property is marked in red and links to an overview of the type. If the property can only be read, and not set, it will be marked as such to indicate it. If a type is surrounded by one of more {curly brackets}, that means that it's a [table](https://docs.retrogadgets.game/types/Builtin.html#table).

## [Methods](https://docs.retrogadgets.game/interfaces/glossary.html#methods)

A method is a function which receives additional arguments to carry out a task.

Unless a method is determined to be a global method, it needs to be called in relation to a specific object. In order to do so, you must call it with `object:method(argument)`. This way, with `:`, you are telling the function that what it expects to be the `self` argument is `object`.

Example:

```lua

gdt.AudioChip0:Play(sample, 1)

```

This will tell the [AudioChip](https://docs.retrogadgets.game/modules/AudioChip.html) `AudioChip0` to play a previously loaded [sample](https://docs.retrogadgets.game/assets/AudioSample.html) `sample` on channel `1`.

If a method is global, it can be called by itself, or if is static and part of a generic class, with a `.` like so: `class.method(argument)`.

Example:

```lua

desk.SetLampState(true)

```

This will turn on the [desk lamp](https://docs.retrogadgets.game/interfaces/desk.html#lamp).

In this document:

> method( argument1 type, argument2 type ) type
> 
> 
> description of the method
> 

The name of the method is highlighted in bold. The arguments are shown between parentheses and each of them has a respective type they expect. If the method returns a value, the type it returns is marked at the end. If a type is surrounded by one of more {curly brackets}, that means that it's a [table](https://docs.retrogadgets.game/types/Builtin.html#table).

## [Events](https://docs.retrogadgets.game/interfaces/glossary.html#events)

An event is triggered by a module external to the CPU. For example the [Wifi module](https://docs.retrogadgets.game/modules/Wifi.html) triggers an event when a web request returns a response. To handle events, you must select the module that raises the event on [your CPU's EventChannels](https://docs.retrogadgets.game/modules/CPU.html#EventChannels) and a specially named function `eventChannelN`, where `N` must be replaced by the number of your channel, will run when the event is triggered. The event channel function receives the module that triggered the event, and a table containing values pertaining to that event.

Example:

```lua

function eventChannel1(sender, event)
    log("got event " .. tostring(event) .. " from module " .. tostring(sender))
end

```

This function will handle incoming events on channel 1, once the module connected to that channel sends the CPU an event, it will print out to the [Multitool debug console](https://docs.retrogadgets.game/interfaces/multitool.html) the string representation of the event table `event` and the name of the module `sender` that sent it.

In this document:

> eventType : { value1 type, value2 type }
> 
> 
> description of the event
> 

The type associated with the event's table is highlighted in bold. The contents of the table are shown between curly brackets, each one with its associated type.

# ===== Multitool debug methods.md =====

# Multitool debug methods

![Multitool debug screen](https://docs.retrogadgets.game/interfaces/images/multitool_debug.png)

The Multitool debug screen, at the bottom of your [Multitool](https://docs.retrogadgets.game/guide/multitool.html), works like a terminal window. These **global** methods allow you to display information on it, providing an easy output to make sure your code is working right.

> log( message string )
> 
> 
> This will print a message on the screen using the current settings. The method `print(message)` is an alias to this method.Keep in mind that to log numerical values, they must first be converted into string with `tostring(value)`.
> 

> logWarning( message string )
> 
> 
> This will print a message on the screen, automatically colored yellow.
> 

> logError( message string )
> 
> 
> This will print a message on the screen, automatically colored red.
> 

> write( text string )
> 
> 
> This will print a message on the screen without automatically adding a line break. Calling this method repeatedly will always print on the same line.
> 

> writeln( text string )
> 
> 
> This will print a message on the screen adding a line break at the end. Functionally the same as `log(message)`.
> 

> setFgColor( colorId number )
> 
> 
> Sets the foreground color of the text to be printed. Uses the numbers on the [ANSI colors table](https://docs.retrogadgets.game/interfaces/multitool.html#ansi-colors) for Foreground.
> 

> setBgColor( colorId number )
> 
> 
> Sets the background color of the text to be printed. Uses the numbers on the [ANSI colors table](https://docs.retrogadgets.game/interfaces/multitool.html#ansi-colors) for Background.
> 

> resetFgColor( )
> 
> 
> Resets the text foreground color to the default bright white.
> 

> resetBgColor( )
> 
> 
> Resets the text background color to the default black.
> 

> resetColors( )
> 
> 
> Resets both background and foreground colors for the text to their defaults.
> 

> setCursorPos( column number, line number )
> 
> 
> Sets the absolute position of the cursor, that is, where text is going to be printed. Takes both `column` and `line` at once.
> 

> setCursorX( column number )
> 
> 
> Sets only the absolute horizontal position of the cursor to `column`.
> 

> setCursorY( line number )
> 
> 
> Sets only the absolute vertical position of the cursor to `line`.
> 

> moveCursorX( deltaColumn number )
> 
> 
> Moves the cursor relative to its current position, horizontally by an amount of `deltaColumn` characters.
> 

> moveCursorY( deltaLine number )
> 
> 
> Moves the cursor relative to its current position, vertically by an amount of `deltaLine` characters.
> 

> saveCursorPos( )
> 
> 
> Saves the current position of the cursor to memory.
> 

> restoreCursorPos( )
> 
> 
> Moves the cursor to the position previously saved with `saveCursorPos()`.
> 

> clear( )
> 
> 
> Clears the entire screen.
> 

> clearToEndLine( )
> 
> 
> Clears only the line where the cursor currently is.
> 

## [ANSI colors](https://docs.retrogadgets.game/interfaces/multitool.html#ansi-colors)

| Foreground | Background | Name | Color |
| --- | --- | --- | --- |
| 30 | 40 | Black | 0, 0, 0 |
| 31 | 41 | Red | 255, 0, 0 |
| 32 | 42 | Green | 0, 255, 0 |
| 33 | 43 | Yellow | 255, 255, 0 |
| 34 | 44 | Blue | 0, 0, 255 |
| 35 | 45 | Magenta | 255, 0, 255 |
| 36 | 46 | Cyan | 0, 255, 255 |
| 37 | 47 | White | 176, 174, 165 |
| 90 | 100 | Bright Black (Gray) | 24, 22, 13 |
| 91 | 101 | Bright Red | 255, 158, 144 |
| 92 | 102 | Bright Green | 193, 255, 177 |
| 93 | 103 | Bright Yellow | 255, 255, 177 |
| 94 | 104 | Bright Blue | 0, 40, 255 |
| 95 | 105 | Bright Magenta | 255, 159, 255 |
| 96 | 106 | Bright Cyan | 194, 255, 255 |
| 97 | 107 | Bright White | 255, 255, 255 |

# ===== Types_and_classes.md =====



# ===== Built-in Lua types.md =====

# Built-in Lua types

For more information on how these types are handled, please check the [official Lua 5.1 Reference Manual](https://www.lua.org/manual/5.1/).

In the API reference, types surrounded by {curly brackets} means a [table](https://docs.retrogadgets.game/types/builtin.html#table) of said type.

## [boolean](https://docs.retrogadgets.game/types/builtin.html#boolean)

A `boolean` is a logical value that can be either `true` or `false`. This can be used to evaluate logic, for example using comparators between two values returns a boolean. In module states, `true` means "on", "active" or "pressed", while `false` means the opposite.

```lua

local playerCanMove = false
-- sets a boolean called "playerCanMove" to false
gdt.Led0.State = true
-- sets the "State" of a LED to true, turning it on

```

## [number](https://docs.retrogadgets.game/types/builtin.html#number)

A `number` refers to any sort of numerical value, integer or floating point.

```lua

local pi = 3.14159
-- sets a number called "pi" to 3.14159
local knobValue = gdt.Knob0.Value
-- sets a number called "knobValue" to the "Value" property of a knob

```

## [string](https://docs.retrogadgets.game/types/builtin.html#string)

A `string` is a type that holds a text value (a string of characters). See the Lua documentation for various built-in functions to manipulate strings.

```lua

local message = "Hello world!"
-- sets a string called "message"
log(message)
-- displays the string "message"

```

## [table](https://docs.retrogadgets.game/types/builtin.html#table)

In Lua, a table is a group of values of a certain type. Tables are described in typing with curly brackets such as `{number}` for a one-dimensional array, or `{{number}}` for a two-dimensional matrix.

Tables in Lua are 1-indexed meaning that the first element is numbered 1 and so forth. An example of a two-dimensional table can be manipulated like such:

`variable[column][row]`

where `variable` is your table, `column` and `row` are the indices you want to manipulate.

```lua

local primes = {1, 3, 5, 7, 9}
-- sets an array called "primes"
log(tostring(primes[2]))
-- displays the second entry of "primes"

```

You can get the size of a table by using `#` before the name of the table:

```lua

local mytable = {"a", "b", "c", "d"}
log(tostring(#mytable)) -- returns 4

```

If a table is two-dimensional, you need to use one of the inner tables to measure both dimensions:

```lua

local mytable = {
    {"a", "b"},
    {"c", "d"},
    {"e", "f"}
}

log(tostring(#mytable)) -- returns 3, number of rows
log(tostring(#mytable[1])) -- returns 2, length of row 1, which tells us the columns
```

# ===== Color.md =====

# Color

Color is a class that describes the values used to make up colors for screens and lights.

## [Global Methods](https://docs.retrogadgets.game/types/color.html#global-methods)

> Color( r number, g number, b number ) color
> 
> 
> Compose and returns a RGB Color object. Values for the 3 channels are always expressed in the range 0-255.
> 

> ColorRGBA( r number, g number, b number, a number ) color
> 
> 
> Compose and returns a RGB Color object, with Alpha. Values for the 4 channels are always expressed in the range 0-255. Alpha 0 is transparent
> 

> ColorHSV( h number, s number, v number ) color
> 
> 
> Compose and returns a RGB Color Object, expressing it in HSV values.Hue [0-360]Saturation [0-100]Value [0-100]
> 

## [Built-in colors](https://docs.retrogadgets.game/types/color.html#built-in-colors)

- `color.black`
- `color.blue`
- `color.clear`
- `color.cyan`
- `color.gray`
- `color.green`
- `color.magenta`
- `color.red`
- `color.white`
- `color.yellow`

# ===== GlobalMethods.md =====

# Global Methods
The following is a list of methods that can be called anywhere in your program.

## ~~Assets~~
**❌ These methods have been removed in favor of ROM. Only use these for compatibility purposes.**

### GetSpriteSheet(name `string`) `SpriteSheet`
Provides a SpriteSheet from the MultiTool asset list.

### GetPalette(name `string`) `Palette`
**❌ This method is deprecated.**

**⚠️ The functionality of this method has not yet been tested.**

### GetAudioSample(name `string`) `AudioSample`
Provides an AudioSample from the MuliTool asset list. Supports mp3 and wav.

### GetCode(name `string`) `Code`
Provides a Lua file from the MuliTool asset list, which can be dynamically assigned to a CPU.

## Color

### Color(r `number`, g `number`, b `number`) `color`
Composes and returns a color object out of RGB values. The three parameters should be in the range of 0 - 255.

### ColorRGBA(r `number`, g `number`, b `number`, a `number`) `color`
Composes and returns a color object out of RGB values, along with an alpha channel. The four parameters should be in the range of 0 - 255. For the alpha channel, 0 is completely transparent and 255 is opaque.

### ColorHSV(h `number`, s `number`, v `number`) `color`
Composes and returns a color object out of HSV values. The ranges for the hue should be 0 - 360 and the range for the saturation and value should be  0 - 100.

## Console

### log(message `string`)
Prints a message to the MultiTool console. Unlike Lua's builtin `print` function which accepts all data types, this method requires you to use a single string. To use other data types, use `tostring()`.

### logWarning(message `string`)
Prints yellow text to the MultiTool console indicating some sort of precaution or advisement; a warning.

### logError(message `string`)
Prints red text to the MultiTool console indicating some sort of error or exception. This does not stop the program like other errors.

### write(text `string`)
Prints a message to the MultiTool console without adding a new line. Functions identically to `log()` otherwise.

### writeln(text `string`)
Does the same thing as `write()`, except appends a new line to the end of the text. Functions identically to `log()`.


### setFgColor(colorId `number`)
**⚠️ The functionality of this method has not yet been tested.**

Sets the text color in the MultiTool console.

### setBgColor(colorId `number`)
**⚠️ The functionality of this method has not yet been tested.**

Sets the background color in the MultiTool console.

### resetFgColor()
**⚠️ The functionality of this method has not yet been tested.**

Resets the text color in the MultiTool console.

### resetBgColor()
**⚠️ The functionality of this method has not yet been tested.**

Resets the background color in the MultiTool console.

### resetColors()
**⚠️ The functionality of this method has not yet been tested.**

Resets the colors in the MultiTool console.

### setCursorPos(column `number`, line `number`)
Sets the cursor position in the MultiTool console, where new text is added.

<img src="../../assets/docs/Global/CursorPos.png" width="300" />

### setCursorX(column `number`)
Sets the cursor's X position in the MultiTool console. The console can display a maximum of 28 characters before wrapping.

### setCursorY(line `number`)
Sets the cursor's Y position in the MultiTool console. The console can display a maximum of 8 lines before overflowing.

### moveCursorX(deltaColumn `number`)
**⚠️ The functionality of this method has not yet been tested.**

Changes the MultiTool's cursor's X position by `deltaColumn`.

### moveCursorY(deltaLine `number`)
**⚠️ The functionality of this method has not yet been tested.**

Changes the MultiTool's cursor's Y position by `deltaLine`.

### saveCursorPos()
**⚠️ The functionality of this method has not yet been tested.**

Saves the position of the console cursor to memory.

### restoreCursorPos()
**⚠️ The functionality of this method has not yet been tested.**

Restores the cursor position saved by `saveCursorPos()` and sets it to the result.

### clear()
Clears the MultiTool console.

### clearToEndLine()
**⚠️ The functionality of this method has not yet been tested.**

# ===== InputSource.md =====

# InputSource

InputSource is a type in Retro Gadgets which describes a hardware real-world input that can be mapped onto a virtual input on your gadget.

For example, you can use the [Keyboard chip](https://docs.retrogadgets.game/modules/KeyboardChip.html) to map a specific key to press a [Button](https://docs.retrogadgets.game/modules/LedButton.html), or use the [Gamepad chip](https://docs.retrogadgets.game/modules/GamepadChip.html) to map an axis of a physical controller's analog stick to one of the axes of an [Analog Stick](https://docs.retrogadgets.game/modules/AnalogStick.html).

## [Examples](https://docs.retrogadgets.game/types/InputSource.html#examples)

The cookbook examples [Sound Board](https://docs.retrogadgets.game/cookbook/01-soundboard.html) and [Collect the Dot](https://docs.retrogadgets.game/cookbook/02-collect-the-dot.html) show how to set up different types of input sources for single buttons and axes, respectively.

# ===== PixelData.md =====

# PixelData

Data structure containing video data.

This structure is used to provide lua with an optimized way to do GetPixel and SetPixel, the buffer is kept on the lua side minimizing read and write overhead.

## [Static Methods](https://docs.retrogadgets.game/types/PixelData.html#static-methods)

> PixelData.new( width number, height number, color color ) PixelData
> 
> 
> Constructor used to create a PixelData.`width` and `height` represent its size while `color` defines the `color` with which it is initialized.
> 

## [Properties](https://docs.retrogadgets.game/types/PixelData.html#properties)

> Width numberread only
> 
> 
> Width in pixels of the buffer.
> 

> Height numberread only
> 
> 
> Height in pixels of the buffer.
> 

## [Methods](https://docs.retrogadgets.game/types/PixelData.html#methods)

> GetPixel( x number, y number ) color
> 
> 
> Returns the color of the pixel at the coordinate specified by `x` and `y`.
> 

> SetPixel( x number, y number, color color )
> 
> 
> Sets the `color` of the pixel at the coordinate specified by `x` and `y`.
>

# ===== Vectors.md =====

# Vectors

Retro Gadgets has `vec2` and `vec3` vector object types which are used for coordinate systems such as drawing images in a [VideoChip](https://docs.retrogadgets.game/modules/VideoChip.html).

The individual components of each of these types cannot be modified (e.g. setting `X` or `Y` individually), they can only be created or read. It can be more useful to store your values separately and only turn them into vector types when necessary.

However, it's useful to note you can apply certain matrix operations to these types like so:

```lua

vec2(1,2) * 2 -- returns vec2(2,4)
vec2(1,2) * vec2(2,1) -- returns vec2(2,2)

vec2(1,2) - vec2(1,0) -- returns vec2(0,2)
vec2(1,2) - 1 -- causes RuntimeException

```

## [vec2](https://docs.retrogadgets.game/types/vectors.html#vec2)

### [Global methods](https://docs.retrogadgets.game/types/vectors.html#global-methods)

> vec2( x number, y number ) vec2
> 
> 
> Creates and returns a `vec2` vector.
> 

### [Properties](https://docs.retrogadgets.game/types/vectors.html#properties)

> X numberread only
> 
> 
> The `X` component of this `vec2` object.
> 

> Y numberread only
> 
> 
> The `Y` component of this `vec2` object.
> 

## [vec3](https://docs.retrogadgets.game/types/vectors.html#vec3)

### [Global methods](https://docs.retrogadgets.game/types/vectors.html#global-methods-1)

> vec3( x number, y number, z number ) vec3
> 
> 
> Creates and returns a `vec3` vector.
> 

### [Properties](https://docs.retrogadgets.game/types/vectors.html#properties-1)

> X numberread only
> 
> 
> The `X` component of this `vec3` object.
> 

> Y numberread only
> 
> 
> The `Y` component of this `vec3` object.
> 

> Z numberread only
> 
> 
> The `Z` component of this `vec3` object.
>