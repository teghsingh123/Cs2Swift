import SwiftUI
import UIKit

@main
struct __NAME__App: App {
    var body: some Scene {
        WindowGroup {
            // IF FORMS
            // What the program prints, with its windows on top.
            ZStack { CSOutputView(); CSScreenView() }.task { await start() }
            // END
            // IF CONSOLE
            CSOutputView().task { await start() }
            // END
        }
    }
}

private var started = false

@MainActor private func start() async {
    if started { return }
    started = true
    // An iPhone app starts in /, where it cannot write. As on Windows, the program starts in a folder of its own:
    // Documents (shown in iTunes and Apple Devices under File Sharing), and TEMP and LOCALAPPDATA point inside the app.
    let files = FileManager.default
    if let documents = files.urls(for: .documentDirectory, in: .userDomainMask).first {
        files.changeCurrentDirectoryPath(documents.path)
        setenv("USERPROFILE", documents.path, 0)
    }
    setenv("TEMP", NSTemporaryDirectory(), 0)
    setenv("TMP", NSTemporaryDirectory(), 0)
    if let support = files.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
        try? files.createDirectory(at: support, withIntermediateDirectories: true)
        setenv("LOCALAPPDATA", support.path, 0)
        setenv("APPDATA", support.path, 0)
    }
    // Not on the main thread, so that the screen keeps working while the program waits.
    await Task.detached {
        do {
            __START__
        } catch {
            print("Stopped by an error: \(error)")
            // IF FORMS
            CSScreen.message(String(describing: error), "Error")
            // END
        }
    }.value
    // After the last of the output, which is also waiting for the main thread.
    DispatchQueue.main.async { CSOutput.shared.finished = true }
}

/// What the program prints is shown on the screen, and what it asks for is typed below it.
final class CSOutput: ObservableObject {
    static let shared = CSOutput()
    @Published var text = ""
    @Published var waiting = false
    @Published var finished = false
    fileprivate var line = ""
    fileprivate let typed = DispatchSemaphore(value: 0)

    /// Everything shown is also written to output.txt, which iTunes and Apple Devices show under File Sharing.
    static let log: FileHandle? = {
        guard let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return nil }
        let file = folder.appendingPathComponent("output.txt")
        FileManager.default.createFile(atPath: file.path, contents: nil)
        return try? FileHandle(forWritingTo: file)
    }()
    private static let writing = DispatchQueue(label: "output.txt")
    static func write(_ s: String) { writing.async { try? log?.write(contentsOf: Data(s.utf8)) } }

    func send(_ s: String) {
        CSOutput.write(s + "\n")
        text += s + "\n"
        line = s
        waiting = false
        typed.signal()
    }
}

func print(_ items: Any..., separator: String = " ", terminator: String = "\n") {
    let s = items.map { String(describing: $0) }.joined(separator: separator) + terminator
    Swift.print(s, terminator: "")
    CSOutput.write(s)
    let clear = "\u{1B}[2J"
    DispatchQueue.main.async {
        if s.hasPrefix(clear) { CSOutput.shared.text = String(s.dropFirst(clear.count)) } else { CSOutput.shared.text += s }
    }
}

/// Waits until the user has typed a line. The program does not run on the main thread, so the screen keeps working.
func readLine(strippingNewline: Bool = true) -> String? {
    if Thread.isMainThread { return nil }
    DispatchQueue.main.async { CSOutput.shared.waiting = true }
    CSOutput.shared.typed.wait()
    return CSOutput.shared.line
}

struct CSOutputView: View {
    @ObservedObject private var output = CSOutput.shared
    @State private var answer = ""
    @State private var copied = false
    @FocusState private var typing: Bool

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(output.text).font(.system(.body, design: .monospaced)).textSelection(.enabled)
                        if output.finished { Text("The program has finished.").font(.footnote).foregroundColor(.secondary) }
                        if !output.text.isEmpty {
                            Button(copied ? "Copied" : "Copy all text") { UIPasteboard.general.string = output.text; copied = true }
                                .font(.footnote)
                        }
                        Color.clear.frame(height: 1).id("end")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                }
                .onChange(of: output.text) { _ in scroll.scrollTo("end"); copied = false }
            }
            if output.waiting {
                HStack {
                    TextField("Type here", text: $answer)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .focused($typing)
                        .onSubmit(send)
                    Button("Send", action: send).buttonStyle(.borderedProminent)
                }
                .padding()
                .onAppear { typing = true }
            }
        }
    }

    private func send() {
        let s = answer
        answer = ""
        output.send(s)
    }
}
