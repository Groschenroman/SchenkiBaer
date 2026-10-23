# App Store screenshots

`Screenshots/` holds the finished images: seven per language (`de-…`, `en-…`), 1320 × 2868 pixels (6.9" iPhone).

`Screenshots-1206x2622/` holds the same images at 1206 × 2622 (6.3" iPhone), the size App Store Connect's required "iPhone with Dynamic Island (medium display)" slot accepts. Make them from the large ones with:

```sh
for f in Design/AppStore/Screenshots/*.png; do sips -z 2622 1206 "$f" --out "Design/AppStore/Screenshots-1206x2622/$(basename "$f")"; done
```

To make them again, from the repository root:

```sh
S=/tmp/schenkibaer-store

# 1. Raw screenshots on the iPhone 18 Pro Max Simulator, with a clean status bar
xcrun simctl boot "iPhone 18 Pro Max"
xcrun simctl status_bar "iPhone 18 Pro Max" override --time "9:41" --wifiBars 3 --cellularBars 4 --batteryState charged --batteryLevel 100
TEST_RUNNER_STORE_SCREENSHOT_DIR=$S/raw xcodebuild test -project SchenkiBaer.xcodeproj -scheme SchenkiBaer \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro Max' -only-testing:SchenkiBaerUITests/AppStoreScreenshots

# 2. The bear art
swiftc -O Design/svg2png.swift -o $S/svg2png
python3 Design/make_bear.py bear > $S/bear.svg && $S/svg2png $S/bear.svg $S/art/bear.png 900
python3 Design/make_bear.py birthday > $S/birthday.svg && $S/svg2png $S/birthday.svg $S/art/birthday.png 900

# 3. Frame them: background, caption, phone, bear
swift Design/AppStore/compose.swift $S/raw $S/art Design/AppStore/Screenshots
```

Make the folders (`$S/raw`, `$S/art`) first.

Some sample gifts show real photos, read from `Design/AppStore/Photos/` (`monstera-plant.jpg`, `concert-tickets.jpg`, `pocket-book.jpg`, `escape-room.jpg`, `playing-cards.jpg`, JPEGs at most 1200 pixels wide). They are third-party pictures, so they are kept out of the repository (see `.gitignore`); without them those gifts show their status icon instead. The captions are in `compose.swift`; the UI test launches the app with `-showcase`, whose sample data (in `SchenkiBaer/Shared/ShowcaseData.swift`) follows the app's language.
