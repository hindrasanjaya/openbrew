# Contributing to BrewCadence

Start with a small pull request. Keep the brewing flow available offline.

- For a grinder, add a model to `lib/brew.dart`, cite the adjustment per click or dial division in the app and README, label community estimates and derived values explicitly, and add a conversion test. Distinguish models and revisions.
- For a recipe, include original instructions, the dose in grams, water ratio, temperature in Celsius, and a starting setting in Q2 clicks. Steps use elapsed seconds and cumulative water fractions. Zero marks a step without a pour. Check the brewer capacity across the full dose range.
- For a bug, include the platform, steps, expected behavior and actual result. Remove personal details from screenshots.

Run `dart format lib test`, `flutter analyze` and `flutter test` before submitting.

For any future open-source data import, document the project, author, version or commit, source URL, license and affected models in the README. Include required notices and verify redistribution rights before submitting.
