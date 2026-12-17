# cs2swift: C# to Swift, offline

Converts C# to Swift 5 for iOS 16 or later. It reads the C# with Roslyn (Microsoft's own C# compiler) and looks everything up in the text files in `database`. It never uses the network.
It needs Windows and the .NET 10 Desktop Runtime (the .NET 10 SDK includes it; `build.cmd` needs the SDK). The programs need `database` next to them, or in a folder `Cs2Swift` next to them.

## Use

Open `Cs2SwiftWindow.exe` (you can keep it outside this folder, right beside it), paste or drop a .cs file, press F5. Or on the command line:

```
cs2swift file.cs                     writes file.swift
cs2swift file.cs --project folder    also makes an iPhone project (add --icon my.ico for an icon)
    --push [repository address]      and sends it to GitHub and starts the build (the address only the first time)
    --ipa                            or builds the .ipa on this computer, with xtool in WSL
cs2swift --text "int x = 5;"         converts one line
cs2swift --check file.cs             only reports what cannot be converted, and the notes
cs2swift --list [word]               lists the mappings in the database
```

- **Unsupported**: what has no Swift form, with the C# line, the reason and what to use instead. In the Swift there is a `// TODO:` at that spot. The app fails with an error if it gets there.
- **Notes**: what was converted but works differently, with the C# line.

**Copy unsupported** and **Copy notes** copy one panel, **Copy report** copies both.

Open the main file as a file (not as pasted text) and the other .cs files it needs are found and converted into the same Swift file. With a .csproj the whole project folder is searched, otherwise only the folder of the file.

## From C# to an app on the iPhone

Windows itself cannot compile iPhone apps, so **Make iPhone project...** replaces "Build .exe" of the PowerShell converter. You need no Mac.

1. Convert the C#, then click **Make iPhone project...**. It writes a folder with everything an app needs.
2. Say **Yes** to "Send it to GitHub". The first time, make an empty **private** repository on github.com and paste its address; after that the folder remembers it. This does git init, add, commit and push for you, and starts the build if the GitHub command line (`gh`) is installed and signed in.
3. In the **Actions** tab, wait for **Build iPhone app** and download the `.ipa`. GitHub builds it on one of its Macs. (Without `gh`, start it there with Run workflow.)
   When GitHub's free Mac minutes are used up (about 200 a month), build on Codemagic instead: the folder also has `codemagic.yaml`, so connect the same repository on codemagic.io (500 free Mac minutes a month) and click Start new build. The folder's README.md has the steps.
4. Install the `.ipa` from your PC with Sideloadly or AltStore. They sign it with your own Apple ID.

**Build .ipa on this PC** does it without GitHub, Codemagic or a Mac: it makes the project and builds it with [xtool](https://github.com/xtool-org/xtool) inside WSL (Linux on Windows), which takes about a minute. The `.ipa` is put in the project folder; it is never sent to GitHub, as `.gitignore` names it. This needs WSL with Swift, xtool and the iPhone parts of Xcode (`xtool sdk install Xcode.xip`), set up once. What runs there is `database\xtool-build.sh`.

The README.md in the folder has every step. Two limits to know:

- With a free Apple ID the app stops opening after **7 days**. Install the same `.ipa` again for another 7.
- A private repository has limited free build minutes each month, and a Mac uses them up about ten times as fast. Builds only start when you start them.

A program without windows gets a screen that shows what it prints, with a box to type in for `Console.ReadLine`.

## Add a mapping yourself

Create `database\custom.txt`. It is read last, so it can also replace existing entries. Nothing has to be rebuilt.

```
namespace: System

[MathF.Sqrt(float)]
swift: {0}.squareRoot()

[MathF.Cbrt(float)]
swift: CS.cubeRoot({0})
import: Foundation
note: The last digit can be different.

helper:
//# cubeRoot
static func cubeRoot(_ x: Float) -> Float { return cbrtf(x) }
endhelper
```

- `[ ]` is the C# form: `[Type.Method(int, string)]`, `[Type.Property]`, `[new Type(int)]`, `[type Type]`, `[event Type.Name]`. Without `( )` it fits every version of the method; `_` is any type. Several forms under each other share what follows.
- `namespace:` is where the types below it are. The file does not work without it, unless you write full names.
- `swift:` is the Swift. `{this}` is what is before the dot, `{0}` `{1}` the arguments, `{0?}` one that may be null, `{0:s}` one as text, `{0|5}` with a default, `{T0}` the first type argument.
- `set:` is the Swift for giving a property a value, with `{value}`. `set: yes` = the same as `swift:`.
- `import:` a Swift import. `note:` text for the notes panel. `flags: throws` = it can fail, `async` = needs await, `mutates` = changes the thing before the dot, `optional` = can be nil.
- `unsupported:` why it cannot be converted, and `instead:` what to use.

Afterwards run `cs2swift --selftest`. It finds misspelled names and converts a call for every entry. The files in `database` have an example of everything.

When something is not known, the name is also added to `unknown-mappings.txt`. Send that list to Claude to have it added.

## Windows parts an iPhone does not have

These are not refused: they get a stand-in that works inside the app.

- **Registry**: kept in the settings of the app (UserDefaults). It starts empty.
- **Processes**: an app cannot start programs. Web addresses open in their app; `curl`, `hostname`, `whoami` and `mklink` are done inside the app; other programs fail with a clear message.
- **WMI** (`Get-CimInstance`, `ManagementObjectSearcher`): answered with facts about the phone for Win32_OperatingSystem, ComputerSystem, Processor and LogicalDisk.
- **WPF windows from XAML** (`XamlReader.Load`): read into objects that the code changes by name, and shown with SwiftUI. A `MediaElement` plays with AVPlayer, and a snapshot of it becomes a PNG. `ShowDialog` does not wait.
- **WebSockets** (`ClientWebSocket`): URLSessionWebSocketTask.
- **Chrome or Edge controlled through DevTools** (`chrome.exe --remote-debugging-port`): a hidden WebKit view in the app. It writes `DevToolsActivePort`, answers `/json/list`, and its WebSocket answers `Page.navigate` and `Runtime.evaluate` and reports what the page loads as `Network.requestWillBeSent`. There is no remote IP address.
- **yt-dlp and ffmpeg** (saving a stream): done in the app. HLS and DASH are downloaded in parallel and saved as MP4 without re-encoding (MPEG-TS is repacked; AES-128 is decrypted). Streams with DRM cannot be saved. The progress lines come when the download ends.
- **curl `--doh-url`**: the DNS of the phone is used; iOS has no DNS over HTTPS for one request.
- **bcrypt.dll AES-GCM** through `DllImport`, `GCHandle` and `Marshal`: CryptoKit. Some kernel32 and user32 calls (console window, `SetThreadExecutionState`, `GetTickCount`) have stand-ins too.
- **Dictionary or HashSet with `StringComparer.OrdinalIgnoreCase`**: the keys are kept in lower case.
- **Ps2Cs output**: the `PS` helper class that the PowerShell converter writes is replaced by Swift written by hand (`database\runtime-ps.swift`). Properties and methods are found by name with Mirror and tables, and the program's own classes that `typeof` names get a table of their static methods. The program's own objects get a table too, so PowerShell can set their properties and call their methods by name. Paths use `/`, as an iPhone has no `\` paths.

Swift written by hand can replace a member or class of the program: a `//% Type.Member` section in a `database\*.swift` file. `//% Type.Member ps2cs` applies only to Ps2Cs programs.

## Differences from C#

- `int` becomes `Int`, which has 64 bits. A number that gets too large stops the app; in `unchecked` it wraps like in C#.
- Lists, arrays and dictionaries are copied in Swift, not shared. A method that changes one it is given gets `inout`.
- A bad index, a wrong cast or a null where none is allowed stops the app. It cannot be caught.
- LINQ runs at once, not when the result is used.
- Windows Forms: the controls are shown under each other in the order of their position. Their exact place and size are not kept.

## Files

`build.cmd` rebuilds the programs from `src`. `tests\run.ps1` converts a program for every kind of mapping and checks the Swift, the notes and the reports.
`.github\workflows\mac.yml` compiles that Swift for iOS on GitHub's Mac, runs it, compares what it prints with the C#, and builds an `.ipa` of the sample projects. Start it by hand in the Actions tab of a private repository.
