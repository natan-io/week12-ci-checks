# Test Levels

| Lost-and-found behaviour | Test level | Reason |
|---|---|---|
| A LostItem stores its title, description and status correctly. | unit | The model's data and rules can be tested without a screen or database. |
| The post form validates required fields before saving. | widget | A widget test can enter values and check the form's response. |
| A signed-in user can create a post, see it on the board, and have it saved in Firestore. | integration | This needs the real Firebase SDK and Firestore security rules. |
| The lost-and-found board displays posts without clipped text at large font sizes. | golden | Comparing the rendered image can reveal visual clipping. |