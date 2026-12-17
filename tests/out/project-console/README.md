# 15-realistic

An iPhone app (iOS 16 or later), made from C# by cs2swift. You need a Windows PC, a cable, a free GitHub account and an Apple ID. You do not need a Mac.

## 1. Let GitHub build it

1. On github.com choose **New repository**. Give it a name and choose **Private**.
2. Click **uploading an existing file** and drag in everything from this folder, including the `.github` folder. Click **Commit changes**.
3. Open the **Actions** tab, choose **Build iPhone app**, then **Run workflow**.
4. When it is green, open the run and download `App15realistic-ipa` at the bottom. Unzip it: inside is `App15realistic.ipa`, the app.

A red cross means that the Swift has an error. Open the run to see the file and the line.

A private repository has a limited number of free build minutes each month, and a Mac uses them up about ten times as fast as other machines. That is why a build only starts when you start it. GitHub shows what is left under Settings, Billing.

### Or let Codemagic build it

GitHub's free minutes give about 200 Mac minutes a month. Codemagic gives 500, from the same repository, so it is the place to build once GitHub says the minutes are used up.

1. On codemagic.io choose **Sign up** and sign in with GitHub, as a personal account (not a team). Let it see your repository.
2. Choose **Add application**, pick the repository, and as the project type choose **Other**. It finds `codemagic.yaml` in the repository.
3. Click **Start new build**, choose the workflow **Build iPhone app** and the branch `main`, and start it.
4. When it is done, download `App15realistic.ipa` from the build's **Artifacts**.

Like on GitHub, it only builds when you start it.

## 2. Put it on the iPhone

Use Sideloadly (sideloadly.io) or AltStore (altstore.io). Both sign the app with your own Apple ID. With Sideloadly:

1. Install Sideloadly, and iTunes and iCloud from Apple's website (not the ones from the Microsoft Store).
2. Connect the iPhone with the cable and tap **Trust** on it.
3. Drag `App15realistic.ipa` into Sideloadly, enter your Apple ID and click **Start**.
4. On the iPhone, open Settings, General, VPN & Device Management, tap your Apple ID and trust it.
5. If the iPhone asks for Developer Mode, turn it on in Settings, Privacy & Security, and restart.

**With a free Apple ID the app stops opening after 7 days.** Install the same `.ipa` again and it works for another 7; what the app saved stays on the phone if you do not delete it first. AltStore can do this by itself while the PC is on the same Wi-Fi. A free Apple ID can have 3 of these apps on a phone at once. A paid Apple developer account makes it a year.

## Files

- `Sources/Converted.swift`: your program. Search it for `TODO` to find what could not be converted.
- `Sources/App.swift`: starts the program and shows its screen. For a program without windows that is its text, with a box to type in when it asks for something.
- `project.yml`: name, version and settings of the app. `Info.plist` is made from it during the build.

## Without a Mac: xtool

Package.swift, xtool.yml and xtool-Info.plist are for [xtool](https://github.com/xtool-org/xtool), which builds the app on
Linux, or on Windows inside WSL. Set it up once (Swift, xtool, and `xtool sdk install Xcode_27.3.xip`), then in this folder:

    xtool dev build --configuration release --ipa

The app is in the folder xtool. `--ipa` needs the program `zip` (`sudo apt-get install zip`). No Apple sign-in is needed
to build; AltStore signs the app when it installs it.
