# Golden baselines

The EN light 1x and UR dark 2x baselines are reviewed screenshots for the
shared component catalogue. The harness loads the bundled Latin and Nastaliq
fonts plus Material Icons, disables motion through `MediaQuery`, and advances
finite frames with bounded pumps. To intentionally review changes, run each
named golden separately with `flutter test --update-goldens --plain-name ...`;
inspect the resulting PNG before accepting it.
