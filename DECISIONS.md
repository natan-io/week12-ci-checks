### Task 3c — Golden tests and CI

We chose option 2. CI will use `flutter test -x golden` because our golden images are generated on macOS, while the CI runner uses Linux. One teammate will run the golden tests on the same computer that generated the images before each merge. This helps avoid failures caused by small differences between operating systems.