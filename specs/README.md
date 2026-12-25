# Pandarin – UI handover

A mobile app for learning Chinese vocabulary and characters. It is built for one person (my girlfriend) as a hands-on alternative to reading from self-written cards.

This package contains a clickable UI prototype (7 screens) and this document, which describes the intended functionality and usage flows. Use it as the specification for implementing the real app.

## Language scope: Simplified Chinese only

**This app works exclusively with Simplified Chinese (简体中文).**

- "Hanzi" always means **Simplified** characters (e.g. 谢谢, 对不起, 再见). Traditional characters (謝謝, 對不起, 再見) are out of scope: no toggle, no conversion, no support in input or display.
- "Pinyin" is the standard romanization **with tone marks** (nǐ hǎo, xièxie, zàijiàn).
- The third language is **German**.
- Fonts: use a Simplified-Chinese-capable font for all hanzi (the prototype uses Noto Sans SC, and Noto Serif SC for the large hanzi on the learning card). Make sure the text is tagged/rendered as Simplified Chinese (e.g. locale `zh-Hans` / `zh-CN`) so the platform does not pick Japanese or Traditional glyph variants.
- Sample data in the prototype is Simplified Chinese throughout.

## Package contents

```
README.md                 this file
design/canvas.json        layout of the screens and the flow notes from the design canvas
screens/Main.dc.html            Home
screens/Learn.dc.html           Learning screen
screens/Summary.dc.html         Session summary
screens/Settings.dc.html        Settings
screens/Lectures.dc.html        Organize lectures
screens/LectureDetail.dc.html   Lecture words (list, edit, add, remove)
screens/LectureNew.dc.html      Adding a lecture
```

The `.dc.html` files are the prototype source: plain HTML with inline styles plus a small script block per screen. Read them for exact layout, spacing, colors, copy and interaction logic. They are a design reference, not production code. They need the design canvas runtime to render (`support.js` is not included), so open the original canvas to see them live, or read the markup directly. Screens link to each other with relative `href`s, which show the navigation structure.

The prototype has a fixed 390 x 844 phone frame per screen. The real app should be responsive to the actual device size.

## Core concepts

- **Card**: one vocabulary item with three fields: German, Pinyin, Hanzi (Simplified).
- **Lecture**: a named deck of cards.
- **Learning direction**: the three languages form a triangle (Pinyin, German, Hanzi). A direction goes from exactly one language to exactly one other. All six directed pairs are allowed (e.g. Hanzi to German, German to Pinyin). Chained directions over all three are not allowed.
- **Hint**: the third language, the one that is neither the question nor the answer.

## Screens and workflows

Overall navigation:

```
Home --Start--> Learning --(deck finished)--> Summary --> Home
Home --gear--> Settings --Organize lectures--> Organize lectures
Organize lectures --tap lecture--> Lecture words
Organize lectures --New lecture--> Adding a lecture
Home --Cards bubble--> Browse setup --Start--> Cards --Finish / X--> Home
```

### 1. Home

The screen the user starts on. Kept simple for now.

- In the center: a button to start learning.
- Below it: configuration options for the learning session.
  - **Learning direction**: a triangle diagram of Pinyin, German and Hanzi with an arrow showing the chosen direction, plus a "From" and a "To" selector. Both selectors can never hold the same language. Picking the language that is already on the other side swaps the two.
  - **Session summary card**: e.g. "20 cards from 2 lectures". Tapping it opens the selection (see 1a).
  - **Memory** switch (off by default): asks the cards that are not memorised first. A card is memorised in the chosen direction once it has at least the "Minimum answers" there and its share of correct answers is above the memory threshold.
- A small "Cards" bubble at the bottom left of the area around the start button opens card browsing (see 8).
- Top right: a gear icon that opens Settings.

### 1a. Choose lectures

A list of all lectures with checkboxes ("Select all" / "Clear"), a "Number of cards" field and "Done". Going back discards changes. The default is all lectures and 20 cards; the choice is not saved across restarts.

### Picking the cards

On Start, up to the chosen number of cards is drawn by chance from the chosen lectures, without repeats, and shuffled.

- Each card has the weight `110 - s`, where `s` is its percentage of correct answers in the chosen direction (never practised: 0). So a card that is always wrong is 11 times as likely as one that is always right, and no card is ruled out.
- With Memory on, memorised cards are only drawn (by the same weights) for the places the other cards leave free.

### 2. Learning screen

Entered when a session starts, using the settings from Home.

- About 70% of the screen is a card.
  - Top, large font: the word in question.
  - Middle: the hint area. A small, non-invasive button reveals a hint (the third language: Pinyin or Hanzi, or German if that is the third). The hint is shown between the question word and the input; tapping it hides it again.
  - Below that, medium font: the answer input field.
  - Bottom of the card: the submit button.
- The card can be swiped to either side to skip it. A skipped card goes to the **end of the deck**. (The prototype also has a small "Skip" button as a non-gesture alternative.)
- At the bottom of the screen, statistics: how many cards are done out of how many cards, and the lecture name (plus a progress bar).
- **No idea**: while the input field is empty and nothing was tried yet, a small "I don't know · show answer" link sits below it. It reveals the answer at once; the card is marked as wrong, as with any reveal. Submitting an empty field does nothing.
- Submitting an answer:
  - **Correct**: a quick, randomized emoji animation plays, then the next card appears automatically.
  - **Wrong**: the user can rethink and try again, or press the button again to reveal the answer. A revealed card is marked as wrong, and the button then moves on to the next card.
- When the deck is empty, the session ends and the Session summary is shown.
- The X in the top bar (and the system's back gesture) asks how to end the session:
  - **Finish session**: shows the Session summary for the cards done so far. Leftover cards are not counted. Not available before the first card is done.
  - **Abort session**: returns to Home without a summary. Answers already given stay in the statistics.
  - **Cancel**: continues the session.
  - Once every card is done, the X returns to Home without asking.

### 3. Session summary

Shown at the end of a learning session, or when it is finished early. It covers the cards that were answered or revealed.

- Statistics: number of cards, right, wrong, and accuracy in percent.
- A table of **all words** done in the session, with a marker in the last column showing whether the word was right or wrong (check mark vs cross, not color alone).
- After the summary, the user goes back to the Home screen.

### 4. Settings

- A button "Organize lectures" that leads to the Organize lectures screen.
- "Memory threshold": a slider (0-95%, default 80%) for the colour of the word statistics and for the Memory switch on Home.
- "Minimum answers": a slider (1-10, default 3), the answers a card needs before it can count as memorised.
- At the bottom, in small muted text: the app version, taken from `pubspec.yaml`.

### 5. Organize lectures

Every list of lectures is in alphanumerical order: case is ignored and "Lesson 2" comes before "Lesson 10".

- A list of all lectures. Each lecture can be opened, renamed or deleted.
  - Tap a lecture: opens the Lecture words screen.
  - Pencil icon: rename, in a dialog. The dialog also has a "Delete lecture" button.
  - Hold a row: selects it (see "Deleting").
- An action button ("New lecture", floating, bottom right) creates a new lecture and opens the Adding a lecture screen.

### 6. Lecture words

Opened by tapping a lecture. Shows the list of vocabulary of that lecture (hanzi, pinyin, German per row).

- Tap a row: edit the word in a modal dialog (German, Pinyin, Hanzi). Save is only possible when all three fields are filled.
- The edit dialog also has a "Delete word" button.
- Hold a row: selects it (see "Deleting").
- At the end of the row: the share of correct answers over all directions, once the word was practised. Green if above the memory threshold, otherwise red.
- Floating action button ("Add word", bottom right): opens the same dialog, empty, to add a new card to this lecture.

#### Deleting (lectures and words)

- Rows have no delete button, to prevent accidents. Deleting always asks for confirmation; for lectures the dialog says how many words will be removed.
- Holding a row starts a selection; tapping rows adds or removes them. The top bar shows the count and a button to cancel; going back also cancels.
- While something is selected, a floating "Delete" button replaces the usual one. Lists scroll far enough that no row stays under it.

### 7. Adding a lecture

- At the top: lecture name input.
- Below: the list of the lecture's cards as a table with three columns (German, Pinyin, Hanzi).
- Below the table: a medium-sized card with three input fields (German, Pinyin, Hanzi) and a submit button. Submitting adds this card to the lecture's table. All three fields are required.
- A "Save" action in the top bar saves the lecture and returns to Organize lectures.

### 8. Browsing cards

Leafing through cards without being asked. Nothing is counted in the statistics.

- **Setup**: lectures with checkboxes ("Select all" / "Clear"; nothing ticked at first), a "Card front" choice (Hanzi + Pinyin, the default, or German) and "Start". The choice is kept until the app is closed.
- **Cards**: all cards of the ticked lectures, lecture by lecture in alphanumerical order, each in the order added; not shuffled.
  - A card sits in the center. Tapping it or "Turn" flips it between front and back; the back shows what the front does not. Every newly shown card is on its front.
  - "Next" or swiping left goes forward, swiping right goes back. On the last card the button is "Finish" and returns to Home, as does the X in the top bar.
  - Keyboard: Space turns, the arrow keys move.

## Decisions made while building the prototype

These were not in the original description. Confirm or change them:

- UI text is in English.
- **Right/wrong rule**: a card counts as right if the answer is eventually typed correctly (including after a retry) and as wrong only if the answer was revealed. A hint does not affect the result.
- **Answer checking** (Pinyin and German answers): case-insensitive, ignores spaces, apostrophes and basic punctuation, and ignores tone marks and diacritics (so `ni hao` matches `nǐ hǎo`). Hanzi answers are compared exactly (Simplified characters).
- **Alternatives**: a field with several translations separated by slashes, commas or semicolons (e.g. `Mitschüler/Kommilitone`) accepts any one of them, or all of them as written. Notes in parentheses are optional.
- A card that has already been answered or revealed cannot be skipped.
- **Statistics** are stored per card and direction: a correct answer is positive; a reveal or a skip is negative; a wrong try alone does not count.
- Skipping moves the card to the end of the deck and does not count as done.

## Design tokens (from the prototype)

| Use | Value |
| --- | --- |
| Background | `#F2F3F5` |
| Surface (cards, dialogs) | `#FFFFFF` |
| Text | `#14181F` |
| Muted text | `#5A6371` |
| Borders | `#E3E5E9`, inputs `#D5D9E0` |
| Primary (blue) | `#1F4E9E`, tint `#E6EDF8` |
| Right / success | `#1E7F5C` (text `#176B4D`, tint `#E3F3EC`) |
| Wrong / error | `#C23B2B` (text `#A12D1F`, tint `#FBE4E0`), delete button `#B3322A` |
| UI font | Inter |
| Hanzi font | Noto Sans SC (large card prompt: Noto Serif SC, weight 600) |
| Corner radii | cards 24-28, buttons 12-16, chips 12 |
| Touch targets | at least 44 px |

## Prototype limits and open items

- In the prototype each screen keeps its own state. In the real app, the direction and lecture chosen on Home must be passed into the learning session.
- The summary in the prototype shows sample numbers; the real one must show the actual session results.
- Not decided yet: tech stack, how data is persisted (lectures and cards need to be stored on the device), and the contents of Settings beyond "Organize lectures".
- Suggested data model (not final): `Lecture { id, name }`, `Card { id, lectureId, german, pinyin, hanzi }`.
