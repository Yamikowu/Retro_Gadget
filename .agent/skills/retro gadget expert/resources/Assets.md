# SpriteSheet

A SpriteSheet asset contains images to be used in a gadget, which can be displayed with the VideoChip and Screen, or printed as stickers to decorate the shell of the gadget. You can import PNG images as SpriteSheets in the Multitool or edit them in-game with the Sprite Editor.

To import a SpriteSheet from your computer, the image must be at most 256 x 64 pixels in size, with best results when using "PNG-8" or "Indexed PNG" modes.

## Properties

> **Name** string read only
>
> The name of the asset.

> **Type** string read only
>
> String containing "SpriteSheet"

> **Palette** Palette read only
>
> Returns the palette used in the sprite sheet, which can be seen in the Sprite Editor. Currently, there's no code that can be used with this.

## Methods

> **IsValid**() boolean
>
> Returns true if the asset reference is still valid.
> References can become invalid if the asset is unloaded.

> **GetPixelData**() PixelData
>
> Returns a PixelData object containing the SpriteSheet data.

> **GetSpritePixelData**( spriteX number, spriteY number ) PixelData
>
> Returns a PixelData object containing the data of a specific sprite. The sprite is identified by `spriteX` and `spriteY` which represent its coordinate on the grid.

---

# RenderBuffer

A RenderBuffer is similar to a PixelData, however it can't be modified directly from code.

VideoChips have an array of child RenderBuffers, with the VideoChip.RenderOnBuffer method you can set one as render target allowing you to use draw methods on the selected RenderBuffer.

A RenderBuffer can also be obtained with the Webcam module, to be displayed with VideoChip methods.

## Properties

> **Name** string read only
>
> The name of the asset.

> **Type** string read only
>
> String containing "RenderBuffer"

> **Width** number read only
>
> Width in pixels.

> **Height** number read only
>
> Height in pixels.

## Methods

> **IsValid**() boolean
>
> Returns true if the asset reference is still valid.
> References can become invalid if the asset is unloaded.

> **GetPixelData**() PixelData
>
> Returns a PixelData object containing the RenderBuffer data.

---

# AudioSample

An AudioSample is a piece of audio that can be played back from your gadget with the AudioChip module.

To import an AudioSample, you must use OGG, WAV or MP3 files, and for best results they must be 44.1kHz and 16bit.

Currently, there's no way to create an AudioSample purely in-game, but audio generation is planned for the future.

## Properties

> **Name** string read only
>
> The name of the asset.

> **Type** string read only
>
> String containing "AudioSample"

> **SamplesCount** number read only
>
>

> **Channels** number read only
>
>

> **Frequency** number read only
>
>

> **Length** number read only
>
> Length of the AudioSample in seconds

> **Metadata** {} read only
>
> Table that contains the AudioSample's metadata, it can contain the following values:
> * `LongDescription`
> * `Date`
> * `Year`
> * `TrackNumber`
> * `TrackTotal`
> * `DiscNumber`
> * `DiscTotal`
> * `Popularity`
> * `SeriesPart`
> * `Bitrate`
> * `BitDepth`
> * `SampleRate`
> * `IsVariableBitRate`
> * `Duration`
> * `SeriesTitle`
> * `SortTitle`
> * `Title`
> * `Artist`
> * `Composer`
> * `Comment`
> * `Genre`
> * `Album`
> * `Group`
> * `OriginalArtist`
> * `Copyright`
> * `OriginalAlbum`
> * `Publisher`
> * `PublishingDate`
> * `AlbumArtist`
> * `Conductor`
> * `ProductId`
> * `SortAlbum`
> * `SortAlbumArtist`
> * `SortArtist`
> * `Description`

## Methods

> **IsValid**() boolean
>
> Returns true if the asset reference is still valid.
> References can become invalid if the asset is unloaded.