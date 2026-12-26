# Contributing to BrewCadence

## Change the coffee catalog

Edit [data/catalog.json](data/catalog.json) on GitHub and open a pull request. A new recipe, brewer, grinder or direct measurement curve needs no Dart changes. Copy a similar entry, give it a unique ID and increment the top-level `revision` once per update. Keep schema 1 and preserve existing IDs, since favorites use them. Append new records to keep the current defaults.

- **Recipes** use a brewer name, dose and maximum dose in grams, water-to-coffee ratio, temperature in Celsius, reference grinder ID and total clicks from calibrated zero. The brewer list is generated from the recipes. Check capacity across the full dose range.
- **Steps** start at zero elapsed seconds and increase strictly. Water is the cumulative fraction of the final weight. Use zero for a step without a pour. The final pour reaches 1. A valve change can be `open` or `closed`.
- **Attribution** requires the recipe creator in `author`, an HTTPS `source` and `notes` describing adaptations for published recipes. Use original wording. For a video, include the 11-character YouTube `videoId` and the channel in `videoAuthor`, even if it matches the recipe creator. Reserve `"origin": "house"` for original recipes.
- **Grinders** use a stable ID, model label, unit, input limit, travel in μm per step (up to one decimal), HTTPS citation and attribution. A dial is [numbers per turn, clicks per number]. Label estimates and revisions explicitly.
- **Profiles** pair total clicks with median particle size in μm. Cite the measurement method, provide an HTTPS source and use strictly increasing samples. The two C40 sieve estimates instead map standard clicks to K-Ultra clicks. Document any data adjustments in the README.
- **Third-party datasets** need project name, author, version or commit, source URL, license, affected models and required notices. Verify redistribution rights before submitting.

Keep the file under 1 MiB. GitHub Actions checks the catalog, revision and tests. Review the sources and check sample conversions before merging. Apps read the file from `main`. To undo a bad update, restore the previous content with a **higher** revision.

## Work on the app

Run `flutter pub get`, `dart tool/validate_catalog.dart`, `flutter analyze` and `flutter test`. For bug reports, include platform, steps, expected behavior and actual result. Remove personal details from screenshots.
