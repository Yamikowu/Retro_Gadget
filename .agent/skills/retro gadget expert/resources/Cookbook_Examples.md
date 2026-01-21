

# ===== Collect The Dot 2e3b399bc04080eb806ee0d8e8072766.md =====

# Collect The Dot

This guide will show you how to move two single dots around a [LED matrix](https://docs.retrogadgets.game/modules/LedMatrix.html), with some simple logic to increase a counter whenever the "player" dot reaches a "target" dot.

## [Building the gadget](https://docs.retrogadgets.game/cookbook/02-collect-the-dot.html#building-the-gadget)

Since we already covered in greater detail how to build a gadget in [the previous example](https://docs.retrogadgets.game/cookbook/01-soundboard.html), we'll go over this part more succinctly. You'll need a [LED matrix](https://docs.retrogadgets.game/modules/LedMatrix.html), a 2-digit [segment display](https://docs.retrogadgets.game/modules/SegmentDisplay.html) for our counter, and a [D-Pad](https://docs.retrogadgets.game/modules/DPad.html) in the front of your gadget. For functionality, you'll need a [KeyboardChip](https://docs.retrogadgets.game/modules/KeyboardChip.html) and a [CPU](https://docs.retrogadgets.game/modules/CPU.html) somewhere in your gadget.

![the bare gadget with matrix, dpad and segment display](https://docs.retrogadgets.game/cookbook/images/collect-the-dot/1.png)

The segment display will be easier to read if you paint it a darker color with the [Airbrush](https://docs.retrogadgets.game/guide/airbrush.html).

## [Setting up the modules](https://docs.retrogadgets.game/cookbook/02-collect-the-dot.html#setting-up-the-modules)

Like we've done with the Sound Board before, we're going to set some [InputSources](https://docs.retrogadgets.game/types/InputSource.html) for our D-Pad control in the [Multitool](https://docs.retrogadgets.game/guide/multitool.html#bottom-screen). Since the D-Pad expects axes, not individual buttons, we need to tell it which keys of the KeyboardChip will control each axis.

Once you click to set **InputSourceX** and pick from **KeyboardChip0**, the input will look for an axis. Since the KeyboardChip does not have an axis (an analog input like a game pad has), your only option will be a **Buttons axis**, that is, a virtual axis that will be controlled by 2 keys instead of an actual analog input.

- For **InputSourceX**, the horizontal axis, set **Negative** to **LeftArrow** and **Positive** to **RightArrow**
- For **InputSourceY**, the vertical axis, set **Negative** to **DownArrow** and **Positive** to **UpArrow**

![dpad inputsources](https://docs.retrogadgets.game/cookbook/images/collect-the-dot/2.png)

At this point you can turn on the gadget to see that your keyboard's arrow keys will move the D-Pad. After you've done that, set the CPU's **EventChannel 1** to **DPad0**, this will make it so any movement on the D-Pad will trigger an [event](https://docs.retrogadgets.game/interfaces/glossary.html#events).

![cpu eventchannels](https://docs.retrogadgets.game/cookbook/images/collect-the-dot/3.png)

## [Writing our code](https://docs.retrogadgets.game/cookbook/02-collect-the-dot.html#writing-our-code)

Since we'll be starting from scratch, you can erase the initial boilerplate provided to us to start with an empty code file.

First, let's make some shorthands to make our life easier when referencing each one of our gadget's modules:

```lua

local pad:DPad = gdt.DPad0
local matrix:LedMatrix = gdt.LedMatrix0
local counter:SegmentDisplay = gdt.SegmentDisplay0

```

This means we can refer to our D-Pad by just `pad`, the LED matrix by just `matrix` and our segment display by just `counter` in the rest of our code. We are also setting each respective type after each variable's name with a `:`, so the [code editor](https://docs.retrogadgets.game/guide/code-editor.html) will know how to give us auto-complete suggestions.

Now, let's create some variables to store the information we need for our purposes:

```lua

local playerX = 1
local playerY = 1
local playerColor = color.yellow
local goalX = 0
local goalY = 0
local goalColor = color.red
local countValue = 0

```

`playerX` and `playerY` will store the player's starting position. You can change these, keeping in mind that the LED matrix has **8** columns and **8** rows, **starting from 1**. `playerColor` is the [color](https://docs.retrogadgets.game/types/color.html) the player's dot will light up in the matrix, which you can also change.

`goalX` and `goalY` will store the goal's position, and `goalColor` its color. We don't need to set this position right now since we'll make a function to do that for us.

`countValue` will be the number of times the player has reached the goal, to be displayed in the segment display.

With those values in mind, let's write a couple functions that will use them. The first is a function to randomize the goal's position:

```lua

function randomizeGoal()
    -- this code will repeat until we quit
    while true do
        -- place the goal in a random spot
        goalX = math.random(1, 8)
        goalY = math.random(1, 8)
        -- only quit if the goal is not where the player is
        if goalX ~= playerX or goalY ~= playerY then
            return
        end
    end
end

```

Every time this function is called, it will change `goalX` and `goalY` to a different position. We start with a forever `while` loop, so that the code only exits when it has reached a specific condition we want.

In that loop, we are using `math.random` to generate an integer number between **1** and **8**, to fit inside the LED matrix. We generate one such random number for the horizontal and the vertical positions of the goal respectively.

Next, we check if the goal's position is different (`~=`) from the player's position. Since we don't want the goal to be generated where the player is standing, we only quit this function (with `return`) if that is the case. Otherwise, the function will not quit, and the loop will start over again, generating new numbers until the condition is met.

Now, we'll write a function to use the values we have to update our matrix and segment display:

```lua

function updateDisplays()
    -- clear all the matrix
    for x = 1, 8 do
        for y = 1,8 do
            matrix.States[x][y] = false
        end
    end

    -- set player dot
    matrix.States[playerX][playerY] = true
    matrix.Colors[playerX][playerY] = playerColor

    -- set goal dot
    matrix.States[goalX][goalY] = true
    matrix.Colors[goalX][goalY] = goalColor

    -- set counter
    counter:ShowDigit(2, countValue % 10)
    counter:ShowDigit(1, (countValue/10) % 10)
end

```

First, we are using a different type of loop, the `for` loop to run through the entire matrix and clear it. The two nested `for` functions will run each time with the values `x` and `y` iterating from **1** to **8**. The nesting means that the inner loop will run 8 times for each of run the outer loop. Since both loops run 8 times, this means that the inner code will run **64** times, each single time with all permutations of `x` and `y` increasing from 1 to 8. The code inside the loop is using those values to set all of the LEDs in the matrix **off**, therefore we are clearing the entire matrix regardless of its current state.

Next, now that the matrix is cleared, we use `playerX` and `playerY` to set that particular LED in the matrix **on**, and then for it to be **the player's color**. Notice how in a LED matrix, we need to tell what **column** and **row** we want to set a State and a Color of.

The next part does the same thing, but for the **goal** dot.

Lastly, we make the counter segment display show our `countValue` using the [`ShowDigit` method](https://docs.retrogadgets.game/modules/SegmentDisplay.html#ShowDigit). We need to set each digit of the segment display individually, so we do that with some math. The **second** digit of the display shows the lower digit of our number, using **modulo** (`%`) to get the value's remainder from a division by 10. The **first** digit of the display shows the next higher digit, so we need to **divide by 10 first**, then take the same remainder from that number.

Once you have those two functions, call them at the end of your code so that they run once when your gadget is powered on:

```lua

randomizeGoal()
updateDisplays()

```

At this point you should be able to turn your gadget on and watch the red goal dot appear in a different position each time you power on your gadget. The segment display should read "00".

![gadget showing lit up matrix and numbers](https://docs.retrogadgets.game/cookbook/images/collect-the-dot/4.png)

Now we'll write a handler for the D-Pad's events to move our player.

```lua

function eventChannel1(sender, event)
    -- i only want to run if the dpad changed to pressed, not released
    if event.X ~= 0 or event.Y ~= 0 then
        -- move horizontally
        if event.X < 0 and playerX > 1 then
            playerX -= 1
        elseif event.X > 0 and playerX < 8 then
            playerX += 1
        end

        -- move vertically
        if event.Y > 0 and playerY > 1 then
            playerY -= 1
        elseif event.Y < 0 and playerY < 8 then
            playerY += 1
        end

        -- if player overlaps goal, count up
        if playerX == goalX and playerY == goalY then
            countValue += 1
            randomizeGoal()
        end

        updateDisplays()
    end
end

```

We start by checking if the D-Pad was pressed, not released. Since when the D-Pad is released, both X and Y axes will read **0**, we are checking if either one of them are **different from 0**.

To move the player horizontally, we check **if the X axis is negative**, and **if the player is to the right of the leftmost edge (1)**. If both conditions pass, we **decrease** the player's X value to move it left. We also check **if the X axis is positive** and **if the player is to the left of the rightmost edge (8)**. If those conditions pass instead, we move the player to the right.

The next part does the same for the vertical axis, however you must note that the D-Pad's Y axis is **positive when pressed up** and **negative when pressed down**, so those conditions are "reversed" when compared to the horizontal movement.

One last condition checks **if the players X and Y positions match the goal's X and Y positions**. This means that the player is overlapping the goal, and therefore has reached it. If that is true, then we **increase the `countValue`** and tell our program to **randomize the goal again**.

Finally, we **call for the displays to be updated** again. This means that each time we press a direction in the D-Pad we'll be able to see the LED matrix change.

You should be able to turn on your gadget, move your yellow player dot around and collect red dots to increase the number in the counter display.

## [Conclusion](https://docs.retrogadgets.game/cookbook/02-collect-the-dot.html#conclusion)

Now that you know how to take D-Pad inputs and set LEDs in a matrix, you should have enough knowledge to see how the **Mighty Cobra** game works! If you can't find this game in your **Archive** drawer, check the **Tutorial** button in the main menu for the built-in gadgets to print a copy.

![mighty cobra](https://docs.retrogadgets.game/cookbook/images/collect-the-dot/5.png)

# ===== Moving Mike 2e3b399bc04080598caee34af7a048f6.md =====

# Moving Mike

This example will show you how to make a [D-Pad](https://docs.retrogadgets.game/modules/DPad.html) control the position of a sprite being drawn on a [Screen](https://docs.retrogadgets.game/modules/Screen.html) with a [VideoChip](https://docs.retrogadgets.game/modules/VideoChip.html).

## [Building the gadget](https://docs.retrogadgets.game/cookbook/03-moving-mike.html#building-the-gadget)

We are going to place [screens](https://docs.retrogadgets.game/modules/Screen.html) and a [D-Pad](https://docs.retrogadgets.game/modules/DPad.html) on the front of the gadget. For this example, we're using one large **64x64** screen to the left, joined with two **32x32** screens to make it wider.

Note that with precise positioning you can slightly overlap the edges of several screens together to form a bigger screen. If done correctly, you will see one big screen without the edges in between. The example below shows the smaller screen at the top right correctly positioned, and the bottom right one needing adjustment to the left to join properly. You can hold the **left shift key** to zoom in on your desk for higher precision.

![joining screens together in the gadget](https://docs.retrogadgets.game/cookbook/images/moving-mike/1.png)

Once you have those modules ready, go ahead and add a [CPU](https://docs.retrogadgets.game/modules/CPU.html), a [KeyboardChip](https://docs.retrogadgets.game/modules/KeyboardChip.html), a [VideoChip](https://docs.retrogadgets.game/modules/VideoChip.html) and a [ROM](https://docs.retrogadgets.game/modules/ROM.html) to your gadget as well.

## [Setting up the modules](https://docs.retrogadgets.game/cookbook/03-moving-mike.html#setting-up-the-modules)

Despite being visually joined together, each screen still needs to be connected to a VideoChip. Since we want all of our screens to be part of the same display, we need to connect each one of them to the same VideoChip with the [Multitool](https://docs.retrogadgets.game/guide/multitool.html#bottom-screen).

![connecting screens to video chip](https://docs.retrogadgets.game/cookbook/images/moving-mike/2.png)

Once you have those done, you should set up the D-Pad to use KeyboardChip [InputSources](https://docs.retrogadgets.game/types/InputSource.html) and the CPU to take events from the D-Pad in channel one, exactly the same way we've done previously in the [Collect the Dot](https://docs.retrogadgets.game/cookbook/02-collect-the-dot.html) example.

## [Making our assets](https://docs.retrogadgets.game/cookbook/03-moving-mike.html#making-our-assets)

At the [Asset List](https://docs.retrogadgets.game/guide/multitool.html#asset-list), we can click the first button to create a new [SpriteSheet](https://docs.retrogadgets.game/assets/SpriteSheet.html) with the built-in [Sprite Editor](https://docs.retrogadgets.game/guide/sprite-editor.html). For this example we'll be naming the asset `mike` exactly.

By default the editor will be set up to draw **16x16** sprites, we can use that as it is. Draw 4 sprites for our main character Mike, facing left, right, up and down, respectively. Remember you can use the selection tool to copy and flip sprites to make your job easier.

![drawing sprites for mike](https://docs.retrogadgets.game/cookbook/images/moving-mike/3.png)

## [Writing our code](https://docs.retrogadgets.game/cookbook/03-moving-mike.html#writing-our-code)

The code part of this gadget will be very similar to the one in the previous example, Collect the Dot. First, our module shorthands:

```lua

local pad:DPad = gdt.DPad0
local video:VideoChip = gdt.VideoChip0
local mike:SpriteSheet = gdt.ROM.User.SpriteSheets["mike"]

```

Here we are loading the `mike` SpriteSheet into a variable called `mike` so we can easily use it later.

Then, we'll store some values for the player:

```lua

local playerX = 0
local playerY = 0
local direction = 0
local stepSize = 5

```

The `playerX` and `playerY` variables work the same as before, but since the VideoChip buffer **starts at 0**, we can use those values instead of 1.

The `direction` value will remember which way we want Mike to face, that is, which sprite in his SpriteSheet we need to display.

The `stepSize` value will be used as how many pixels we want our sprite to move each time we press a direction.

The next part of the code will update our display:

```lua

function updateDisplays()
    -- clear the screen with white
    video:Clear(color.white)

    -- display mike's sprite
    video:DrawSprite(vec2(playerX,playerY), mike, direction, 0, color.white, color.clear)
end

```

First thing when calling the display update, we are **clearing the video display** so we don't keep whatever was on it previously. We are clearing with `color.white` which means the entire screen will be filled with that [color](https://docs.retrogadgets.game/types/color.html).

The `DrawSprite` method might look daunting, but it can be easily broken down into each of its arguments:

- First, we are telling it we want the sprite to be put into the [`vec2`](https://docs.retrogadgets.game/types/Vectors.html) coordinate of **`playerX` and `playerY`**
- Then, we are telling that the SpriteSheet we want to use is **`mike`**
- The next two ones, **`direction` and `0`** tell which sprite within the SpriteSheet we want to display. These two values are the horizontal and vertical position in the grid we can see while in the Sprite Editor. In the starting values, this means to pick the very first sprite, which is Mike facing left.
- The next value is which color to tint the sprite with. We don't want to affect its color, so we use **`color.white`**.
- Last, this value is which color to replace the sprite's transparency with. We want it to be transparent, so we use **`color.clear`**.

Once you have that function in, add a call at the end of your script so that it runs once when your gadget is turned on:

```lua

updateDisplays()

```

At this point, you can turn on your gadget and see the display shows Mike on the top left corner, facing left.

Now, we'll be controlling the movement of the sprite with a D-Pad event handler very similar to the one used in Collect the Dot:

```lua

function eventChannel1(sender, event)
    -- i only want to run if the dpad changed to pressed, not released
    if event.X ~= 0 or event.Y ~= 0 then
        if event.X < 0 and playerX > 0 then
            -- moving left
            playerX -= stepSize
            direction = 0
        elseif event.X > 0 and playerX < video.Width - 16 then
            -- moving right
            playerX += stepSize
            direction = 1
        end

        -- move vertically
        if event.Y > 0 and playerY > 0 then
            -- moving up
            playerY -= stepSize
            direction = 2
        elseif event.Y < 0 and playerY < video.Height - 16 then
            -- moving down
            playerY += stepSize
            direction = 3
        end

        updateDisplays()
    end
end

```

The main differences in this code is that now for up and left movement we are checking if the player is above coordinate **0** in either way instead of 1, and for the other edges moving right and down we are checking against the **Width** and **Height** properties of the VideoChip. Those properties will return the size of the screen taking into account all of the screens connected to the same VideoChip, so we don't need to keep track of how big our screen is by hand. Also, we are **subtracting 16** from those values since that's the width and the height of our **sprite**, otherwise the sprite would be allowed to travel beyond the bottom right edge of the screen.

On each movement, we are increasing or decreasing the player's coordinates by a value of **`stepSize`**. This way if we decide to change by how much the sprite should move at each press of the button, we can change a single variable instead of having to change it each time it appears in our code.

And lastly, when moving our character, we are changing the **`direction`** value to correspond to each different sprite in our SpriteSheet, so that when the screen gets updated Mike will be facing the direction we are moving him in.

![gadget on with mike on display](https://docs.retrogadgets.game/cookbook/images/moving-mike/4.png)

Now you know the basics of how to move a sprite on the screen!

## [Conclusion](https://docs.retrogadgets.game/cookbook/03-moving-mike.html#conclusion)

A very similar built-in gadget you can look at is **Screen Coordinates**, which you can find in the **Tutorial** section in the main menu of the game. The method used to move the sprite is different, reading the D-Pad inside the [`update()` function](https://docs.retrogadgets.game/interfaces/structure.html#update-function) instead of events, so you might want to read the code and see how it works!

![screen coordinates gadget](https://docs.retrogadgets.game/cookbook/images/moving-mike/5.png)

# ===== Sound board 2e3b399bc04080699b73e277453c1062.md =====

# Sound board

In this example, we're going to show you how to make a gadget that can play sounds when you press buttons, or your computer's keys.

## [Building the gadget](https://docs.retrogadgets.game/cookbook/01-soundboard.html#building-the-gadget)

First, drag **boards** onto the cutting mat to form the shape of your gadget. Note that when boards are next to each other they have a slight snapping action that places them exactly in the right place to be soldered together.

![boards next to each other](https://docs.retrogadgets.game/cookbook/images/soundboard/1.png)

You don't have to follow this exact shape, as long as you have enough space in your gadget for all the components. Once they're all snapped together, you can use the **soldering iron** to join them.

Now, click the little indentation in your gadget's front to open it. From the module drawers, place a [Keypad](https://docs.retrogadgets.game/modules/Keypad.html) and a [Speaker](https://docs.retrogadgets.game/modules/Speaker.html) on the front of your board.

![keypad and speaker in gadget](https://docs.retrogadgets.game/cookbook/images/soundboard/2.png)

Once you've done that, click on the arrow where the indentation was on your board to flip it. On the back of the board, place a [ROM](https://docs.retrogadgets.game/modules/ROM.html), a [CPU](https://docs.retrogadgets.game/modules/CPU.html), a [KeyboardChip](https://docs.retrogadgets.game/modules/KeyboardChip.html) and an [AudioChip](https://docs.retrogadgets.game/modules/AudioChip.html). Make sure the AudioChip is at least the **medium size**.

![chips in the back of the board](https://docs.retrogadgets.game/cookbook/images/soundboard/3.png)

## [Setting up the modules](https://docs.retrogadgets.game/cookbook/01-soundboard.html#setting-up-the-modules)

Now that you have all the modules in your gadget, click the shell of your gadget at the top of your screen to close it again. Open the [Multitool](https://docs.retrogadgets.game/guide/multitool.html) and click the Keypad on your gadget. At the bottom of the Multitool you should see the module's properties.

In those properties, you can set the [ButtonsInputSource](https://docs.retrogadgets.game/types/InputSource.html) of your Keypad, meaning we can give an external input to each one of its buttons. For this example, we are going to set each entry for the following **KeyboardChip** inputs by clicking on the [bottom screen](https://docs.retrogadgets.game/guide/multitool.html#bottom-screen):

|  |  |
| --- | --- |
| `[1][1]` | `Alpha1` |
| `[2][1]` | `Alpha2` |
| `[3][1]` | `Alpha3` |
| `[4][1]` | `Alpha4` |
| `[1][2]` | `Q` |
| `[2][2]` | `W` |
| `[3][2]` | `E` |
| `[4][2]` | `R` |
| `[1][3]` | `A` |
| `[2][3]` | `S` |
| `[3][3]` | `D` |
| `[4][3]` | `F` |
| `[1][4]` | `Z` |
| `[2][4]` | `X` |
| `[3][4]` | `C` |
| `[4][4]` | `V` |

![keypad properties in multitool](https://docs.retrogadgets.game/cookbook/images/soundboard/4.png)

Now that those are set, you can try them out by clicking the [PowerButton](https://docs.retrogadgets.game/modules/PowerButton.html) to power on your gadget and pressing the corresponding keys on your computer's keyboard. You should notice that each one of the keys on the left hand side of your keyboard correspond to the same positions on the Keypad.

Turn off your gadget, open it back up and flip the board over. With the Multitool still open, click the CPU to set its [EventChannels](https://docs.retrogadgets.game/interfaces/glossary.html#events). You want the first EventChannel to point to your Keypad module. Since the Keypad has its inputs also tied to KeyboardChip keys, this event can be triggered both with your keyboard and by clicking the buttons of your gadget's Keypad.

![CPU properties in multitool](https://docs.retrogadgets.game/cookbook/images/soundboard/5.png)

## [Writing our code](https://docs.retrogadgets.game/cookbook/01-soundboard.html#writing-our-code)

You're now ready to add some code to your gadget! Open the [Code Editor](https://docs.retrogadgets.game/guide/code-editor.html) by double-clicking the **CPU0.lua** file in your [Asset List](https://docs.retrogadgets.game/guide/multitool.html#asset-list). The code is the part of the puzzle that will take inputs from the Keypad buttons, load corresponding samples, then play them through the speaker.

Since we'll be starting from scratch, you can erase the initial boilerplate provided to us to start with an empty code file.

First, we need a table to tell which sample we want to play at each button of the Keypad:

```lua

local sampleNames = {
    {"","","",""},
    {"","","",""},
    {"","","",""},
    {"","","",""}
}

```

This will make a two-dimensional table with the same size as the Keypad, 4 columns and 4 rows. Right now all our sample names are empty, but we'll change that soon. Then, we'll make a handler for EventChannel number 1, which will handle [events incoming from the Keypad](https://docs.retrogadgets.game/modules/Keypad.html#KeypadButtonEvent).

```lua

function eventChannel1(sender, event)

    if event.ButtonDown then -- was the event caused by a button being pressed?

        local sampleName = sampleNames[event.Y][event.X] -- get the name of the sample from our table
        local sample = gdt.ROM.User.AudioSamples[sampleName] -- load that sample from our assets

        if sample ~= nil then -- is the sample we tried to load anything but nil?
            gdt.AudioChip0:Play(sample, (event.X + event.Y * 4)) -- play the sample we loaded
        end

    end

end

```

In this handler, we are first checking **if the event was caused by a button being pressed**. The code inside that condition will only run if it's true.

Next, we look into the table we prepared earlier to find which sample name we're supposed to play for this button. **We use the X and Y values of the event for that**, since they correspond to the column and row of the button that was pressed.

Once we have the name of the sample, **we can use the ROM module to load the actual sample**.

Next, another condition checks **if the sample we tried to load actually exists**. If it doesn't, the ROM will return `nil`, so our condition asks for a value **different from that** with the `~=` logic operator.

After all that, we can **ask the AudioChip to play the sample we loaded**. Notice the bit of math in the place of a **channel**: `(event.X + event.Y * 4)`. This will calculate a channel number depending on the **column** and **row** of the button pressed, making sure that no two buttons try to use the same audio channel. For that to work, we need to use an AudioChip that supports at least **16** channels.

![code in the code editor](https://docs.retrogadgets.game/cookbook/images/soundboard/6.png)

## [Adding our assets](https://docs.retrogadgets.game/cookbook/01-soundboard.html#adding-our-assets)

The last step we need to do is [import](https://docs.retrogadgets.game/guide/multitool.html#asset-list) some [AudioSamples](https://docs.retrogadgets.game/assets/AudioSample.html) into our gadget so that our sound board has some sounds to play. You can choose any name for your samples when importing them into your gadget, just make sure to note the **exact names you give them**, including case sensitivity.

![assets list](https://docs.retrogadgets.game/cookbook/images/soundboard/7.png)

Once you've added those assets, go back to your gadget's CPU code to map them to the Keypad buttons using our table. Note how the table is structured in a way that the position of the sample names in it matches the position of the Keypad buttons. For this example, we used three samples like so:

```lua

local sampleNames = {
    {"kick","hat","",""},
    {"snare","","",""},
    {"","","",""},
    {"","","",""}
}

```

![code with samples in place](https://docs.retrogadgets.game/cookbook/images/soundboard/8.png)

With everything in place, you should be able to turn on your gadget and press those keys to make some noise. Huzzah!