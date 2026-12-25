# OpenBrew

An offline coffee brewing companion for Android and iOS. Built with Flutter. No account or backend required.

## Brew your first cup

1. Open **Grinders** and star your equipment. Favorites are saved locally.
2. In **Recipes**, choose a brewer and one of its three recipes. Adjust the coffee dose and select a grinder. Water and cumulative pour targets scale with your dose. Use a brewer with enough capacity.
3. Fit and rinse the filter if needed, add your coffee, tare the scale and tap **Start brewing**. Follow the timer. Keep the app visible for step changes.
4. Use **Convert** to estimate settings between grinders.

## Recipe library

These 18 original OpenBrew recipes use cumulative water targets. Choose a vessel large enough for the full dose. Drain times are estimates.

| Brewer | Recipes |
| --- | --- |
| AeroPress | Morning press, Short & strong, Long steep |
| Hario Switch | Half & half, Full immersion, Bloom then steep |
| V60 | Three pours, Steady pour, Five equal pours |
| French press | Classic steep, Quiet settle, Rich cup |
| Clever Dripper | Easy immersion, Split steep, Gentle bloom |
| Kalita Wave | Low pulses, Slow spiral, Three equal pours |

## How conversion works

Count clicks from calibrated zero. OpenBrew multiplies the source clicks by the axial burr movement per click, divides by the target movement and rounds to a whole click. For example, 45 JX clicks correspond to 90 JX-Pro clicks of mechanical travel.

| Model | Travel per click | Manufacturer reference |
| --- | ---: | --- |
| 1Zpresso Q2 | 25 μm | [Manufacturer](https://1zpresso.coffee/manual-q-jp/) |
| 1Zpresso X-Pro | 12.5 μm | [Manufacturer](https://1zpresso.coffee/wp-content/uploads/2022/08/X-Pro-User-Manual.pdf) |
| 1Zpresso JX | 25 μm | [Manufacturer](https://1zpresso.coffee/jx-vs-jxpro/) |
| 1Zpresso JX-Pro | 12.5 μm | [Manufacturer](https://1zpresso.coffee/jx-vs-jxpro/) |
| 1Zpresso J-Max | 8.8 μm | [Manufacturer](https://1zpresso.coffee/wp-content/uploads/2021/08/J-Max-User-Manual-20210819.pdf) |
| 1Zpresso J-Ultra | 8 μm | [Manufacturer](https://1zpresso.coffee/j-ultra/) |
| 1Zpresso K-Ultra | 20 μm | [Manufacturer](https://1zpresso.coffee/manual-kultra-en/) |
| 1Zpresso X-Ultra | 12.5 μm | [Manufacturer](https://1zpresso.coffee/manual-xultra-en/) |
| 1Zpresso ZP6 Special | 22 μm | [Manufacturer](https://1zpresso.coffee/product/zp6-special/) |
| 1Zpresso K-Pro | 22 μm | [Manufacturer](https://1zpresso.coffee/k/) |
| 1Zpresso K-Max | 22 μm | [Manufacturer](https://1zpresso.coffee/k/) |
| 1Zpresso K-Plus | 22 μm | [Manufacturer](https://1zpresso.coffee/k/) |
| KINGrinder K0 | 18 μm | [Manufacturer](https://www.kingrinder.com/blog/comparison) |
| KINGrinder K1 | 18 μm | [Manufacturer](https://www.kingrinder.com/blog/comparison) |
| KINGrinder K2 | 18 μm | [Manufacturer](https://www.kingrinder.com/blog/comparison) |
| KINGrinder K3 | 18 μm | [Manufacturer](https://www.kingrinder.com/blog/comparison) |
| KINGrinder K4 | 16 μm | [Manufacturer](https://www.kingrinder.com/blog/comparison) |
| KINGrinder K5 | 18 μm | [Manufacturer](https://www.kingrinder.com/blog/comparison) |
| KINGrinder K6 | 16 μm | [Manufacturer](https://www.kingrinder.com/blog/comparison) |
| KINGrinder P0 | 33.3 μm | [Manufacturer](https://www.kingrinder.com/p) |
| KINGrinder P1 | 33.3 μm | [Manufacturer](https://www.kingrinder.com/p) |
| KINGrinder P2 | 33.3 μm | [Manufacturer](https://www.kingrinder.com/p) |

## Data sources and licensing

OpenBrew compiled these 22 entries directly from manufacturer specifications. No third-party open-source dataset was imported. Apache 2.0 covers OpenBrew's code. Linked manuals and product pages remain with their respective owners. Use the info button beside a grinder to view its citation offline and copy the URL.

The slider covers up to 2.25 mm of nominal movement. This interface limit does not describe a grinder's physical stops. Burr geometry, alignment and coffee affect the grounds. These are starting estimates. Check the usable adjustment range in your manual and dial in by taste. Recipe settings have yet to be validated by tasting.

## Run locally

Install [Flutter stable](https://docs.flutter.dev/get-started/install) and set up Android tooling or Xcode on macOS. Start an emulator, simulator or connected device.

```sh
git clone https://github.com/hindrasanjaya/openbrew.git
cd openbrew
flutter pub get
flutter run
```

Run `flutter analyze` and `flutter test` for local checks. GitHub Actions also builds a debug Android APK and iOS simulator app.

## Contribute

See [CONTRIBUTING.md](CONTRIBUTING.md) for adding equipment and recipes. Licensed under [Apache 2.0](LICENSE).
