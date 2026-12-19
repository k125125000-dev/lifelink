# Golden baselines

No PNG baselines are committed yet because Flutter/Skia and the target font assets were unavailable in the F0 authoring environment. After installing Flutter and obtaining the approved font assets, generate with `flutter test --update-goldens`, inspect each PNG against the Design Bible, and commit only approved baselines. The golden test source remains explicitly skipped until that review step.
