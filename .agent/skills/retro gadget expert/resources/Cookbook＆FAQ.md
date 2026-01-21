

# ===== Cookbook 2e3b399bc0408087a873d9527d07dfcb.md =====

# Cookbook

Retro Gadgets comes with a few example gadgets that you can take apart and learn how they work, just look in the **Tutorial** section of the main menu. However, if you want some ideas on where to begin making your own gadgets from scratch, we've prepared a few guides to follow along:

- [Sound Board](https://docs.retrogadgets.game/cookbook/01-soundboard.html) - Learn how to build a gadget from scratch, using button inputs to trigger sound samples
    
    [Sound board](Sound%20board%202e3b399bc04080699b73e277453c1062.md)
    
- [Collect The Dot](https://docs.retrogadgets.game/cookbook/02-collect-the-dot.html) - Use a LED matrix to move around a dot to collect other dots
    
    [Collect The Dot](Collect%20The%20Dot%202e3b399bc04080eb806ee0d8e8072766.md)
    
- [Moving Mike](https://docs.retrogadgets.game/cookbook/03-moving-mike.html) - Move a sprite around a screen with the D-Pad
    
    [Moving Mike](Moving%20Mike%202e3b399bc04080598caee34af7a048f6.md)
    

## [Useful snippets](https://docs.retrogadgets.game/cookbook.html#useful-snippets)

Here are some functions that can help with frequent use cases in your gadgets:

### [Mapping knob and slider values](https://docs.retrogadgets.game/cookbook.html#mapping-knob-and-slider-values)

```lua

-- a function that maps "value"
-- from a scale of "src_from" to "src_to"
-- into a scale of "tgt_from" to "tgt_to"
function map(value:number, src_from:number, src_to:number, tgt_from:number, tgt_to:number)
    return ((value - src_from) / (src_to - src_from) * (tgt_to - tgt_from)) + tgt_from
end

```

For example:

```lua

log(tostring(map(50, 0, 100, 0, 360))) -- displays "180"

```

### [Turning modules into lists](https://docs.retrogadgets.game/cookbook.html#turning-modules-into-lists)

```lua

function getCompList(prefix:string, start:number, stop:number)
    list = {}
    for i = 1, stop - start + 1 do
        list[i] = gdt[prefix .. tostring(i + start - 1)]
    end
    return list
end

```

For example, if you have Led3, Led4 and Led5:

```lua

local myLeds = getCompList("Led", 3, 5)

myLeds[1].State = true -- turns on Led3
myLeds[2].State = true -- turns on Led4
myLeds[3].State = true -- turns on Led5

```

### [Turning notes into pitch values](https://docs.retrogadgets.game/cookbook.html#turning-notes-into-pitch-values)

This will turn notes in semitones relative to 1 into pitch values for [AudioChip's SetChannelPitch](https://docs.retrogadgets.game/modules/AudioChip.html#SetChannelPitch):

```lua

function noteToPitch(note:number)
    return 1.05946 ^ (note-1)
end

```

### [Wrapping a number back to 0 after it reaches a certain value](https://docs.retrogadgets.game/cookbook.html#wrapping-a-number-back-to-0-after-it-reaches-a-certain-value)

You can use the modulo function (`%`, AKA division remainder) to do this:

```lua

-- define variable outside update to retain value between ticks
local value = 0

function update()
    -- increase value by 1
    value += 1
    -- set value for the remainder by division of 100
    -- if value is 0-99 this will keep the value the same
    -- if value is 100 it will now be 0
    value = value % 100
end

```

In this case, every tick `value` will increase by one, and then be truncated by a modulo 100. If the value is 100, it will return to 0.

### [Generating random numbers](https://docs.retrogadgets.game/cookbook.html#generating-random-numbers)

This is done with the standard [Lua math library](http://lua-users.org/wiki/MathLibraryTutorial):

```lua

-- no arguments: floating point number between 0 and 1
log(tostring(math.random()))
-- one argument: integer number between 1 and argument, both inclusive
log(tostring(math.random(6)))
-- two arguments: integer number between lower and upper numbers, both inclusive
log(tostring(math.random(5,10)))

```

### [Delays and timers](https://docs.retrogadgets.game/cookbook.html#delays-and-timers)

Check the [FAQ answer about delays](https://docs.retrogadgets.game/guide/FAQ.html#how-do-i-make-a-code-delay-or-how-do-i-make-my-code-wait-some-time).

### [Collision between sprites](https://docs.retrogadgets.game/cookbook.html#collision-between-sprites)

Check the [FAQ answer about collisions](https://docs.retrogadgets.game/guide/FAQ.html#how-do-i-check-collision-between-two-sprites).

[FAQ](FAQ%202e3b399bc04080cdb1c9e500ada05f57.md)

# ===== FAQ 2e3b399bc04080cdb1c9e500ada05f57.md =====

# FAQ

# [Frequently Asked Questions](https://docs.retrogadgets.game/guide/FAQ.html#frequently-asked-questions)

Here are some of the more frequently asked questions we've received, linking to different parts of this document where you can get more information. Be sure to also check out the [cookbook examples](https://docs.retrogadgets.game/cookbook.html) if you haven't, as those can teach you some of the basic concepts of Retro Gadgets. If you still have any questions, feel free to ask in our [Discord server](https://discord.gg/np6FUDjt9E)!

### [How do I get started building a gadget?](https://docs.retrogadgets.game/guide/FAQ.html#how-do-i-get-started-building-a-gadget)

We show how to build a gadget from scratch that takes button inputs and outputs sound in our [Sound Board](https://docs.retrogadgets.game/cookbook/soundboard.html) cookbook example. It also serves as teaching you the very basics to follow later cookbook examples.

Additionally, you can look at the built-in gadgets under the **Tutorial** button in the main menu to see how they were made.

### [The camera or the wi-fi modules don't work!](https://docs.retrogadgets.game/guide/FAQ.html#the-camera-or-the-wi-fi-modules-dont-work)

Check that your [gadget permissions](https://docs.retrogadgets.game/guide/multitool.html#permissions) are set correctly. Additionally, there is currently no way to switch between camera sources in computers with multiple sources, so the game might not be detecting your webcam correctly.

### [I'm trying to use a function, but it seems to ask for the wrong number of arguments!](https://docs.retrogadgets.game/guide/FAQ.html#im-trying-to-use-a-function-but-it-seems-to-ask-for-the-wrong-number-of-arguments)

Check that you are using `:` (colon) for object methods, and `.` (period) for properties. Check out the [glossary](https://docs.retrogadgets.game/interfaces/glossary.html) for more information on methods and properties.

### [How do I load assets to use in my code? GetAudioSample and GetSpriteSheet don't work!](https://docs.retrogadgets.game/guide/FAQ.html#how-do-i-load-assets-to-use-in-my-code-getaudiosample-and-getspritesheet-dont-work)

Between the Next Fest demo and the Early Access release, some of the syntax was changed with new features and some supplemental material might not reflect that. To use assets currently, you must drag a [ROM chip](https://docs.retrogadgets.game/modules/ROM.html) onto your gadget from the Misc drawer, and replace calls such as:

```lua

local sprites:SpriteSheet = GetSpriteSheet("filename.png")

```

with:

```lua

local sprites:SpriteSheet = gdt.ROM.User.SpriteSheets["filename.png"]

```

For built-in assets such as `"StandardFont"`, replace **User** with **System**. For audio assets, replace **SpriteSheets** with **AudioSamples**. See the [ROM](https://docs.retrogadgets.game/modules/ROM.html) page for more information.

### [How can I protect my gadget's assets or code from copying when I publish it into the Workshop?](https://docs.retrogadgets.game/guide/FAQ.html#how-can-i-protect-my-gadgets-assets-or-code-from-copying-when-i-publish-it-into-the-workshop)

You can include a [SecurityChip](https://docs.retrogadgets.game/modules/SecurityChip.html) in your gadget to lock its assets. Check out the module page for more information.

### [How do I tell what size a screen is?](https://docs.retrogadgets.game/guide/FAQ.html#how-do-i-tell-what-size-a-screen-is)

A [Screen](https://docs.retrogadgets.game/modules/Screen.html) module will have `Width` and `Height` properties that you can read to get the size of each individual screen. If you connect multiple screens to the same [VideoChip](https://docs.retrogadgets.game/modules/VideoChip.html), the drawing buffer grows in order to accommodate all the connected screens, so you can use the `Width` and `Height` properties of the VideoChip instead to get the full resolution of your combined screen. If you want to know what size each screen in the drawer is, that information is also in the Screen module's page in this document.

### [How do I make a code delay, or how do I make my code wait some time?](https://docs.retrogadgets.game/guide/FAQ.html#how-do-i-make-a-code-delay-or-how-do-i-make-my-code-wait-some-time)

Since Retro Gadgets is aimed at being programmed like any other basic computer would need to be, you need to code everything from scratch. The [CPU](https://docs.retrogadgets.game/modules/CPU.html) gives you a couple of time properties that allow you to do this.

First, understand your code runs in ticks. That means for each tick, your entire [`update()` function](https://docs.retrogadgets.game/interfaces/structure.html#update-function) will have run through in its entirety. Retro Gadgets aims to run at 60 ticks per second, that is your `update()` will run 60 times every second. This is fine for logic and for parsing inputs.

Second, we need a way to determine how much time has passed. We can do this by reading [`gdt.CPU0.Time`](https://docs.retrogadgets.game/modules/CPU.html#Time) to get the total time in seconds since the gadget has turned on, or [`gdt.CPU0.DeltaTime`](https://docs.retrogadgets.game/modules/CPU.html#DeltaTime) to get the time in seconds that passed since the last tick.

Say we want something to happen 2 seconds after a trigger, like a button. You could write it like so:

```lua

-- we start with an unset timer as nil, meaning null or unset
local timeToTrigger = nil
function update()
    if gdt.LedButton0.ButtonDown then
        -- we set the timer for 2 seconds from the current time
        timeToTrigger = gdt.CPU0.Time + 2
    end

    -- this if first checks if the timer is set, then if the time is right
    if timeToTrigger and gdt.CPU.Time >= timeToTrigger then
        timeToTrigger = nil
        -- this will execute once when the time is right
        -- and will not execute again since we unset the timer
        -- you can put your code to be triggered here
    end
end

```

There are other ways to keep track of time than individual timers however. If you want something to happen every half second, for example:

```lua

-- let's call our repeating timer "frames", meaning every half second we
-- advance one frame
local frameDuration = 0.5
-- this will keep track of DeltaTime
local deltaCounter = 0

function frame()
    -- this will get called every 0.5 seconds
end

function update()
    -- increase the counter by the CPU's DeltaTime
    deltaCounter += gdt.CPU0.DeltaTime

    -- we run a while loop for however many times the delta counter is greater
    -- than the duration of one frame, such that if for some reason the counter
    -- has gone past over one frame duration, we run our frame loop however many
    -- times necessary to keep the logic tied to the timer.
    while (deltaCounter >= frameDuration) do
        deltaCounter -= frameDuration
        frame()
    end
end

```

This last method is useful for repeating timers such as one to run a drum machine or a game's animation logic cycle.

### [How do I check collision between two sprites?](https://docs.retrogadgets.game/guide/FAQ.html#how-do-i-check-collision-between-two-sprites)

Like the delay question above, there is no built-in simple way to do this, and you have to make your own from scratch. The simplest type of collision checking you can write is called AABB collision, which checks if 2 rectangles are overlapping.

![AABB collision between two boxes](https://docs.retrogadgets.game/guide/images/aabb.png)

To tell if the two boxes are overlapping, you need to know the position of each box (X and Y), and their sizes (Width and Height). However you store these values depends on your own code. Then, it's a matter of comparing those values like such:

```lua

function is_colliding(x1, y1, w1, h1, x2, y2, w2, h2)
    return x1 < x2 + w2 and x1 + w1 > x2 and
        y1 < y2 + h2 and y1 + h1 > y2
end

```

...where `x1` and `y1` are the top-left coordinates of the first box, `w1` and `h1` are the width and height of the first box, `x2` and `y2` are the top-left coordinates of the second box, and `w2` and `h2` are the width and height of the second box. The function will return `true` if there is a collision between those coordinates, or `false` otherwise.