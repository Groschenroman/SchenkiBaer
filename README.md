<p align="center">
  <img src="Design/AppIcon-rounded.png" width="128" alt="SchenkiBär app icon: a bear holding a present">
</p>

# SchenkiBär

An iPhone app for collecting gift ideas: note them down the moment they come to mind, and keep track of who gets what, for which occasion and how far each gift has come, from the first idea to the day it's given.

The app is in German and English. All data stays on the device.

## Features

- **Gifts** with photo, link, price, quantity, notes and occasion. Sixteen built-in occasions, from birthdays to Hanukkah and Eid, plus your own, in an order you choose.
- **Dates by themselves:** a holiday gift falls on the holiday's next day (Christmas Eve, Western Easter Sunday, the first day of Hanukkah, Purim and the Eids, Newroz), a birthday gift on its recipient's next birthday, unless it has a date of its own.
- **Reminders** of every birthday and of dated occasions with gifts still open, from the day itself to four weeks ahead, at a time of your choice (10 a.m. at first), switchable per occasion.
- **A status for every gift:** Idee, Bestellt, In Arbeit, Bereit, Verschenkt (idea, ordered, in progress, ready, given). Swipe a gift to the right to change it; each status icon has its own small animation.
- **People** with birthday, address and notes, entered by hand or taken from Contacts. A person's page lists their gift ideas and what they received, year by year.
- **Gifts given together:** a gift has one recipient and any number of people chipping in.
- **Search** with suggestions, a filter for any mix of statuses, sorting by date added, next date, person or occasion, and a list or grid of tiles for gifts and people; all are kept.
- **A bear** that lives in the app: it breathes and blinks on empty screens, giggles when tapped, cheers new gifts, hands over given ones, shrugs at searches without results, and wears a party hat for upcoming birthdays. Gifts without a photo show it in their status's pose; at the end of the lists it wraps a present, or sits in a café with an alpaca.
- **What's new:** a short slideshow on the first launch of a new version, for people who used the app before.
- **Dark and light appearance**, Dynamic Type up to the largest sizes, VoiceOver support, and calmer fades instead of motion when Reduce Motion is on.

## Requirements

- Xcode 27.1 or later
- iOS 18 or later
- No third-party dependencies

## Getting started

1. Clone the repository and open `SchenkiBaer.xcodeproj`.
2. Choose the **SchenkiBaer** scheme and an iPhone Simulator.
3. Run.

To start with sample gifts and people in an empty Simulator, add the launch argument `-sampleData` (Product → Scheme → Edit Scheme → Run → Arguments). It only fills a store that has no gifts yet.

## Tests

The scheme runs two test targets:

- **SchenkiBaerTests** — unit tests for the data model, drafts, birthdays, sorting, search suggestions and localization.
- **SchenkiBaerUITests** — swipe interactions and Apple's accessibility audit on every screen, at normal and at the largest text size. They launch the app with in-memory sample data, so they never touch your own gifts.

```sh
xcodebuild test -project SchenkiBaer.xcodeproj -scheme SchenkiBaer \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
```

The full run takes about four minutes. For a quick check, add `-only-testing:SchenkiBaerTests`.

The UI tests also contain a **screenshot tour** that photographs every screen in dark and light mode. It is skipped unless you give it a folder:

```sh
TEST_RUNNER_SCREENSHOT_DIR=/path/to/folder xcodebuild test … -only-testing:SchenkiBaerUITests/ScreenshotTour
```

## Project structure

```
SchenkiBaer/
  App/          app entry point and tabs
  Models/       SwiftData models: Gift, Person, statuses and occasions
  Features/     Gifts, People and Settings screens
  Shared/       shared views, the theme, status icons, and the bear (Shared/Bear)
  Resources/    String Catalogs (German source, English translation)
SchenkiBaerTests/     unit tests (Swift Testing)
SchenkiBaerUITests/   UI tests, accessibility audits, screenshot tour
Design/               the script that draws the bear and the app icon
```

The data model is kept compatible with CloudKit, so iCloud sync can be added later.

## The bear

The bear is drawn by `Design/make_bear.py`, which writes it as vector images: separate layers (body, head, eyes, paws, present and so on) that the app stacks and animates, and the app icon. `Design/make_scenes.py` draws the scenes at the end of the lists in the same style: the present being wrapped, and the café with the alpaca. The fur has one palette for light and dark mode. After changing the drawing, regenerate the assets from the repository root; the commands are at the top of the script.

## License

SchenkiBär, including its code, the bear and the app icon, is vibe-coded 2026 by [Groschenroman](https://github.com/Groschenroman) using Anthropic's CLAUDE CODE model "Opus 5.5" and licensed under [Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International](https://creativecommons.org/licenses/by-nc-sa/4.0/). You may share and adapt it for non-commercial purposes, as long as you credit the author and share your changes under the same license. See [LICENSE](LICENSE) for the full text.
