### Task 1b

| Command | Prediction: pass or fail? Why? | What you saw | Same? |
|---|---|---|---|
| `flutter analyze --fatal-infos` | Pass, I don't think this change will affect analysis. | Warning: `file` is unused. | No |
| `flutter test` (the unit and widget tests) | Pass, I doubt these tests check database persistence. | 140 passed; 2 existing lecture golden tests failed. | No |
| Your integration test on the device | Fail, the note might disappear after restarting. | Failed: couldn't find the note after restarting. | Yes |

- Without deleting the note, repeated runs could leave old notes in the database and affect later tests. A unique title helps avoid duplicates, but it doesn't remove the notes left behind by previous runs.

### Task 3a — Golden test predictions

| Image | Prediction: what might look different? |
|---|---|
| Light theme | I think this will show the normal card colours and layout. |
| Dark theme | The background and text colours will probably look different. |
| Long title (320 px) | The title might wrap or get cut off because the card is narrower. |
| Large text (1.6x) | Some text might take more space and affect the card layout. |

### Task 3b — Golden test filtering predictions

| Step | Prediction | What you saw | Same? |
|---|---|---|---|
| `flutter test -t golden`: which tests fail? | I think the golden tests might fail after changing the colour. | All six golden tests failed: two lecture goldens and four EventCard goldens. | Yes |
| `flutter test -x golden`: which tests fail? | I think the non-golden tests will run, while the golden tests are skipped. | All 139 non-golden tests passed. | Yes |
| Which files does Flutter write into `test/goldens/failures/`, and what does each one show? | I'm not sure of the exact files, but I expect some kind of comparison images showing the differences. | Flutter created four images per test: masterImage (original), testImage (new rendering), isolatedDiff (changed pixels), and maskedDiff (differences against the original). | Yes |

### Task 4b — CI failure predictions

| Commit | Prediction: which step fails, and what will the message say? | Step that failed, and the message (quote it) | Same? |
|---|---|---|---|
| Change the body of a `@riverpod` function without running `build_runner` | I think the generated-file check will fail because the generated code won't match the changed function. | | |
| Add two spaces at the start of a line in a file you wrote | I think the formatting check will fail because the file won't follow Dart formatting. | | |
| Add an unused import | I think analysis will fail because the import isn't being used. | | |