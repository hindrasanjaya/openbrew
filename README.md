# OpenBrew

An offline coffee brewing companion for Android and iOS. Built with Flutter. No account or backend required.

## Brew your first cup

1. Open **Grinders** and star your equipment. Favorites are saved locally.
2. In **Recipes**, choose AeroPress, Hario Switch or V60. Adjust the coffee dose and select a grinder. Water and cumulative pour targets scale with your dose. Use a brewer with enough capacity.
3. Fit and rinse the filter, add your coffee, tare the scale and tap **Start brewing**. Follow the timer. Keep the app visible for step changes.
4. Use **Convert** to estimate settings between grinders.

## How conversion works

Count clicks from calibrated zero. OpenBrew multiplies the source clicks by the axial burr movement per click, divides by the target movement and rounds to a whole click. For example, 45 JX clicks correspond to 90 JX-Pro clicks of mechanical travel.

| Model | Travel per click | Manufacturer reference |
| --- | ---: | --- |
| 1Zpresso Q2 | 25 μm | [Q series manual](https://1zpresso.coffee/manual-q-jp/) |
| 1Zpresso X-Pro | 12.5 μm | [X-Pro manual](https://1zpresso.coffee/wp-content/uploads/2022/08/X-Pro-User-Manual.pdf) |
| 1Zpresso JX | 25 μm | [JX comparison](https://1zpresso.coffee/jx-vs-jxpro/) |
| 1Zpresso JX-Pro | 12.5 μm | [JX comparison](https://1zpresso.coffee/jx-vs-jxpro/) |

Burr geometry, alignment and coffee affect the grounds. These are starting estimates. Check the usable adjustment range in your manual and dial in by taste. Recipe settings have yet to be validated by tasting.

## Run locally

Install [Flutter stable](https://docs.flutter.dev/get-started/install) and set up Android tooling or Xcode on macOS. Start an emulator, simulator or connected device.

```sh
git clone https://github.com/nsEytgXm/openbrew.git
cd openbrew
flutter pub get
flutter run
```

Run `flutter analyze` and `flutter test` for local checks. GitHub Actions also builds a debug Android APK and iOS simulator app.

## Contribute

See [CONTRIBUTING.md](CONTRIBUTING.md) for adding equipment and recipes. Licensed under [Apache 2.0](LICENSE).
