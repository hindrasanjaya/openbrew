![BrewCadence — A pocket guide to better coffee](docs/brewcadence.svg)

<p align="center">
  <strong>Android &amp; iOS</strong> · Works offline · No account required
</p>
<p align="center">
  <a href="https://github.com/hindrasanjaya/brewcadence/releases/latest"><strong>Download Android APK</strong></a> ·
  <a href="#recipe-library">Recipes</a> ·
  <a href="#grinder-guide">Grinders</a> ·
  <a href="#run-locally">Run locally</a> ·
  <a href="CONTRIBUTING.md">Contribute</a>
</p>

BrewCadence scales a recipe to your coffee dose, suggests a grind setting and guides you through each pour.

## First cup

1. Star your gear in **Grinders**.
2. In **Recipes**, choose a brewer, recipe and grinder. Set your coffee weight to update the water targets.
3. Tap **Start brewing** to preview the first step. Tare your scale and tap **Start timer** when you’re ready.

**Pour to the target on your scale.** If it reads 150 g and the next target is 240 g, add 90 g. Keep the timer visible for sound and vibration cues. **Reset** returns to 00:00 on the same recipe.

## Recipe library

Choose from **27 recipes across 6 brewers**. Select a brewer below to see all its recipes, doses and brew times.

| Brewer | Recipes | Try first | Time |
| --- | ---: | --- | ---: |
| [AeroPress](docs/recipes.md#aeropress) | 3 | Morning press | 2:00 |
| [Hario Switch](docs/recipes.md#hario-switch) | 12 | Half & half | 3:00 |
| [V60](docs/recipes.md#v60) | 3 | Three pours | 3:00 |
| [French press](docs/recipes.md#french-press) | 3 | Classic steep | 4:30 |
| [Clever Dripper](docs/recipes.md#clever-dripper) | 3 | Easy immersion | 3:15 |
| [Kalita Wave](docs/recipes.md#kalita-wave) | 3 | Low pulses | 3:00 |

Below the brew steps, you’ll find the recipe creator, notes and original source. Available videos appear inline with a separate credit for the channel. The player loads from YouTube when shown and waits for you to press play.

## Grinder guide

Star any of the **31 grinder configurations** from 1Zpresso, Comandante, KINGrinder, Kinu and Timemore. In **Convert**, select your grinders and count clicks from calibrated zero.

| Mode | When to use it |
| --- | --- |
| **Mechanical** | Start here for any supported grinder. It compares how far the burrs move. |
| **Particle size** | Match the estimated size of the grounds across six supported configurations. Results stay within the available data. |

Use the result as a starting point and adjust by taste. [See supported models, dial examples and sources →](docs/grinders.md)

## Catalog updates

Recipes, timers and conversions work offline. Builds after 1.3.0 check the [GitHub catalog](https://raw.githubusercontent.com/hindrasanjaya/brewcadence/main/data/catalog.json) at launch, every five minutes while open, and when you return if at least a minute has passed since the last check. New recipes appear automatically. If you’re brewing or choosing a recipe, the update waits until you return to the main screen. Your favorites stay on your device.

## Run locally

Install [Flutter](https://docs.flutter.dev/get-started/install) and set up Android tooling or Xcode for iOS. Connect a device and run the following commands.

```sh
git clone https://github.com/hindrasanjaya/brewcadence.git
cd brewcadence
flutter pub get
flutter run
```

## Contribute

[Add a recipe or grinder](CONTRIBUTING.md) by editing the [coffee catalog](data/catalog.json). For code changes, run `flutter analyze` and `flutter test`.

[Apache 2.0](LICENSE) · [Manrope](https://github.com/google/fonts/tree/main/ofl/manrope) · [Font license](assets/fonts/OFL.txt)
