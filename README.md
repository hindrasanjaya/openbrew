![BrewCadence — A pocket guide to better coffee](docs/brewcadence.svg)

<p align="center">
  <strong>Android &amp; iOS</strong> · Flutter · Works offline · Apache 2.0
</p>
<p align="center">
  <a href="#first-cup">First cup</a> ·
  <a href="#recipe-library">Recipes</a> ·
  <a href="#grinder-guide">Grinders &amp; sources</a> ·
  <a href="#run-locally">Run locally</a> ·
  <a href="CONTRIBUTING.md">Contribute</a>
</p>

## First cup

**BrewCadence** scales a coffee recipe to your dose, estimates a setting for your grinder and walks you through each pour. Your starred grinders stay on your device. No sign-in required.

| ① Pick your grinder | ② Scale the recipe | ③ Follow the timer |
| --- | --- | --- |
| Star your gear in **Grinders**. | Choose a brewer, recipe and coffee weight in **Recipes**. | Open **Start brewing**, tare your scale and tap **Start timer**. |

> **Try it with the Hario Switch** · Choose *Coffee Chronicler · Half & half* and set the dose to **15 g**. At 1:16, you'll use **240 g** of water. Pour to 120 g with the switch open. At 0:45, close it and pour until the scale reads 240 g. Open at 2:00 and let it drain.

## Guided brewing

Tap **Start brewing** for a countdown to the next step. The ring tracks the entire brew. For example, when the scale reads 150 g and the next target is 240 g, add 90 g. Switch recipes also show the valve position.

The timer runs offline. Sound and vibration can be toggled separately and follow device settings. Keep the timer visible for cues. Switching apps releases the screen lock override and suppresses cues until you return. Elapsed time catches up when the app resumes. Pause freezes the countdown. **Reset** returns the timer to 00:00 on the first step. Back returns to recipe setup.

## Recipe library

**27 recipes · 6 brewers**

Pour targets are cumulative. Choose a vessel that fits the full dose and allow extra time for drawdown if needed.

| Brewer | Recipes |
| --- | --- |
| AeroPress | Morning press, Short & strong, Long steep |
| [Hario Switch](docs/hario-switch.md) | 12 recipes including Sherry Hsu, The Coffee Chronicler, Ryan Wibawa and Tetsu Kasuya |
| V60 | Three pours, Steady pour, Five equal pours |
| French press | Classic steep, Quiet settle, Rich cup |
| Clever Dripper | Easy immersion, Split steep, Gentle bloom |
| Kalita Wave | Low pulses, Slow spiral, Three equal pours |

### [Explore the Hario Switch recipes →](docs/hario-switch.md)

Try [Sherry Hsu’s three pours](https://www.youtube.com/watch?v=wCNxPYyGWoo) for a two-minute brew or compare [The Coffee Chronicler’s standard and sweet versions](https://coffeechronicler.com/hario-switch/). Both use two equal pours. Closing at 0:25 instead of 0:45 gives the coffee longer to steep.

Open **Recipe notes & source** in the app for the original link and any adjustments. Tap **Watch video** on Half & half, Sweet, Sherrycipe or Devil to load a YouTube player. Videos, source links and catalog updates use the internet. The guide includes ten sourced methods with step-by-step timers, alongside the app’s two other Switch recipes.

## Grinder guide

**31 settings · 5 brands** · Open a brand below for specifications and citations. In the app, tap ⓘ beside a grinder to open its sources. Long-press a link to copy it.

### Reading a 1Zpresso dial

Use **Turns**, **Number** and **Clicks** in Convert. Count from calibrated zero. The last column shows the extra clicks past a printed number. On a K-Ultra, dial **6.5** means 0 turns, number 6 and 5 more clicks, or **65 total**. On a JX-Pro, **1 turn + 6 numbers + 2 clicks** gives **66 total**. Check the [1Zpresso adjustment chart](https://1zpresso.coffee/grind-setting/) for examples and calibration.

| Models | Numbers per turn | Clicks per number |
| --- | ---: | ---: |
| Q2, JX | 10 | 3 |
| JX-Pro | 10 | 4 |
| X-Pro, X-Ultra | 6 | 10 |
| J-Max, K-Pro, K-Plus, K-Max, ZP6 Special | 9 | 10 |
| K-Ultra, J-Ultra | 10 | 10 |

### How conversion works

In **Convert**, count from calibrated zero and choose a mode. Both work offline.

**Mechanical** is the default for all 31 settings and for recipe suggestions. BrewCadence multiplies the source setting by its nominal adjustment per step, divides by the target adjustment and rounds to a whole step. For example, **24 standard C40 clicks ≈ 48 Red Clix clicks**.

> [!NOTE]
> Micrometers (μm) here describe adjustment increments. Actual particle size depends on the burrs, alignment and coffee. Manufacturers may measure increments differently. Treat conversions and untested recipe settings as starting points. Check your grinder's physical limits before adjusting. Slider bounds are input limits, not physical stops.

### Particle size

**Particle size** matches the estimated median size of the grounds (D50). Choose **Try C40 → K-Ultra** if your current pair lacks data, or select a supported pair. Open **Data & sources** under the result for the relevant charts. Switch back to **Mechanical** to compare the same setting.

| Grinder | Total clicks supported | Evidence |
| --- | ---: | --- |
| 1Zpresso K-Ultra | 10–130 | [9 Bar Benchmark · K-Ultra](https://www.9barbenchmark.com/grinders/1zpresso-k-ultra-review) |
| 1Zpresso J-Ultra | 100–450 | [9 Bar Benchmark · J-Ultra](https://www.9barbenchmark.com/grinders/1zpresso-j-ultra-review) |
| KINGrinder K6 | 20–120 | [9 Bar Benchmark · K6](https://www.9barbenchmark.com/grinders/kingrinder-k6-review) |
| Timemore C5 ESP Pro | 20–150 | [9 Bar Benchmark · C5 ESP Pro](https://www.9barbenchmark.com/grinders/timemore-c5-esp-pro-review) |
| Comandante C40 | 21–26 | Indirect estimate from [八嘎手冲’s sieve comparison via How It Fared](https://howitfared.com/reviews/1zpresso-k-ultra-c40-sieve-grind-settings/) |
| Comandante Red Clix | 41–52 | Same sieve estimate with [Comandante’s doubled click count](https://comandantegrinder.com/products/red-clix-drivetrain-set) |

The [offline profiles](data/catalog.json) average five DiFluid Omni D50 readings per tested setting. BrewCadence draws straight lines between those averages, looks up the same size on the target curve and rounds to a whole click. For example, 65 K-Ultra clicks gives about 750 μm, or 70 K6 clicks. If the size falls outside the target curve, the app shows a warning and leaves the result blank.

- The K6 averages reversed slightly at 90 and 100 clicks. We combined those points at 95 clicks and 939.08 μm to keep the curve increasing. The J-Ultra profile stops at the app’s 450-click limit.
- The C40 comparison comes from one sieve test. We mapped 20.5 (midpoint of 20–21), 22 and 26 standard clicks to 74, 77 and 91 K-Ultra clicks, then used the K-Ultra curve to estimate D50. The original test did not specify the C40 generation. We assume the standard adjustment thread. These are indirect estimates with greater uncertainty.
- Even an equal median can hide different amounts of fine particles. Dial in by taste for your beans and zero point.

### How the estimates compare

All results below are total clicks from zero. The [1Zpresso dial guide](https://1zpresso.coffee/grind-setting/) gives 10 clicks per K-Ultra number, so 85 clicks reads **8.5**.

| Starting point | Target | Mechanical | Particle size | Independent reference |
| --- | --- | ---: | ---: | --- |
| C40 · 26 clicks | Red Clix | 52 | 52 | 52 using [Comandante’s 2× ratio](https://comandantegrinder.com/products/red-clix-drivetrain-set) |
| C40 · 26 clicks | K-Ultra | 75 | 91 | 85 on [Mikron](https://mikron.coffee/grinders/1zpresso-k-ultra), 92 on [CuppaData](https://cuppadata.com/grind/comandante-c40-mk4-to-1zpresso-k-ultra) |
| C40 · 21 clicks | K-Ultra | 61 | 75 | 74 on [CuppaData](https://cuppadata.com/grind/comandante-c40-mk4-to-1zpresso-k-ultra) |
| C40 · 26 clicks | K6 | 94 | Outside range | [Mikron](https://mikron.coffee/grinders/kingrinder-k6) gives 1 turn + 45, or [105 clicks](https://www.kingrinder.com/blog/comparison) |

Why the spread? Mechanical mode uses estimated movement per click (26 × 58 ÷ 20 = 75.4 for the K-Ultra). [Mikron’s C40 chart](https://mikron.coffee/grinders/comandante-c40-mk4) puts 26 clicks around 775 μm for pour-over. CuppaData fits brew-method charts and places 26 clicks around 700 μm for Chemex. These are different estimates. For a specific recipe, prefer the author’s setting for your exact grinder when available.

<details>
<summary><strong>Timemore</strong> · 5 settings</summary>

| Model | μm per click | Source |
| --- | ---: | --- |
| C3 Classic | 83.3 | [Timemore C3 Classic](https://www.timemore.com/collections/manual-grinders/products/c3-series) |
| C3 ESP | 23.3 | [Timemore C3 ESP](https://www.timemore.com/collections/manual-grinders/products/c3-series) |
| C5 Pro | 31 | [Timemore C5 Pro](https://www.timemore.com/collections/manual-grinders/products/timemore-manual-coffee-grinder-chestnut-c5-series) |
| C5 ESP Pro | 15 | [Timemore C5 ESP Pro](https://www.timemore.com/collections/manual-grinders/products/timemore-manual-coffee-grinder-chestnut-c5-series) |
| S5 Pro | 15 | [Timemore S5 Pro](https://www.timemore.com/products/timemore-manual-coffee-grinder-chestnut-s5-pro) |

</details>

<details>
<summary><strong>Comandante</strong> · 2 settings</summary>

The standard C40 value is a community estimate of vertical movement. Comandante confirms that Red Clix doubles the click count. We divide the estimated movement by two.

| Model | μm per click | Source |
| --- | ---: | --- |
| C40 | 58 | [Community estimate](https://www.reddit.com/r/1zpresso/comments/14f3qrk/) |
| C40 Red Clix | 29 | [Red Clix ratio](https://comandantegrinder.com/products/red-clix-drivetrain-set) |

</details>

<details>
<summary><strong>Kinu</strong> · 2 settings</summary>

The M47 is stepless. BrewCadence rounds to whole dial divisions. Intermediate positions are possible.

| Model | μm per division | Source |
| --- | ---: | --- |
| M47 Traveler | 10 | [Kinu M47 Traveler](https://kinugrinders.com/products/m47-traveler) |
| M47 Rebel | 10 | [Kinu M47 Rebel](https://kinugrinders.com/products/m47-rebel) |

</details>

<details>
<summary><strong>1Zpresso</strong> · 12 settings</summary>

| Model | μm per click | Source |
| --- | ---: | --- |
| Q2 | 25 | [1Zpresso Q2](https://1zpresso.coffee/manual-q-jp/) |
| X-Pro | 12.5 | [1Zpresso X-Pro](https://1zpresso.coffee/wp-content/uploads/2022/08/X-Pro-User-Manual.pdf) |
| JX | 25 | [1Zpresso JX](https://1zpresso.coffee/jx-vs-jxpro/) |
| JX-Pro | 12.5 | [1Zpresso JX-Pro](https://1zpresso.coffee/jx-vs-jxpro/) |
| J-Max | 8.8 | [1Zpresso J-Max](https://1zpresso.coffee/wp-content/uploads/2021/08/J-Max-User-Manual-20210819.pdf) |
| J-Ultra | 8 | [1Zpresso J-Ultra](https://1zpresso.coffee/j-ultra/) |
| K-Ultra | 20 | [1Zpresso K-Ultra](https://1zpresso.coffee/manual-kultra-en/) |
| X-Ultra | 12.5 | [1Zpresso X-Ultra](https://1zpresso.coffee/manual-xultra-en/) |
| ZP6 Special | 22 | [1Zpresso ZP6 Special](https://1zpresso.coffee/product/zp6-special/) |
| K-Pro | 22 | [1Zpresso K-Pro](https://1zpresso.coffee/k/) |
| K-Max | 22 | [1Zpresso K-Max](https://1zpresso.coffee/k/) |
| K-Plus | 22 | [1Zpresso K-Plus](https://1zpresso.coffee/k/) |

</details>

<details>
<summary><strong>KINGrinder</strong> · 10 settings</summary>

| Model | μm per click | Source |
| --- | ---: | --- |
| K0 | 18 | [KINGrinder K0](https://www.kingrinder.com/blog/comparison) |
| K1 | 18 | [KINGrinder K1](https://www.kingrinder.com/blog/comparison) |
| K2 | 18 | [KINGrinder K2](https://www.kingrinder.com/blog/comparison) |
| K3 | 18 | [KINGrinder K3](https://www.kingrinder.com/blog/comparison) |
| K4 | 16 | [KINGrinder K4](https://www.kingrinder.com/blog/comparison) |
| K5 | 18 | [KINGrinder K5](https://www.kingrinder.com/blog/comparison) |
| K6 | 16 | [KINGrinder K6](https://www.kingrinder.com/blog/comparison) |
| P0 | 33.3 | [KINGrinder P0](https://www.kingrinder.com/p) |
| P1 | 33.3 | [KINGrinder P1](https://www.kingrinder.com/p) |
| P2 | 33.3 | [KINGrinder P2](https://www.kingrinder.com/p) |

</details>

### Credits

BrewCadence uses published specifications and the community estimate credited above. No third-party open-source dataset was imported. Linked manuals, product pages and community posts belong to their respective authors.

## Catalog updates

[Browse the catalog](data/catalog.json) · [Submit a correction](CONTRIBUTING.md) · [Latest Android release](https://github.com/hindrasanjaya/brewcadence/releases/latest)

The app bundles every recipe, grinder and particle curve for offline use. On launch, new builds check the [public catalog on GitHub](https://raw.githubusercontent.com/hindrasanjaya/brewcadence/main/data/catalog.json) in the background if the previous successful check was at least 24 hours ago. GitHub receives a standard file request. Favorites, doses and app settings stay on your device.

A newer valid revision takes effect on the next cold start. Failed checks leave the current catalog in place. An unreadable cache falls back to the bundled copy. Version 1.2.0 and earlier contain a fixed catalog and need an app update to use this feature.

## Run locally

Install [Flutter stable](https://docs.flutter.dev/get-started/install) and set up Android tooling or Xcode on macOS. Start an emulator, simulator or connected device.

```sh
git clone https://github.com/hindrasanjaya/brewcadence.git
cd brewcadence
flutter pub get
flutter run
```

Run `flutter analyze` and `flutter test` for local checks. GitHub Actions also builds a debug Android APK and iOS simulator app.

## Contribute

See [CONTRIBUTING.md](CONTRIBUTING.md) for adding equipment and recipes. Licensed under [Apache 2.0](LICENSE).

Typography uses [Manrope](https://github.com/google/fonts/tree/main/ofl/manrope) under the [SIL Open Font License](assets/fonts/OFL.txt).
