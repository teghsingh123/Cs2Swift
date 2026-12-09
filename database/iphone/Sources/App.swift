import SwiftUI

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

    func send(_ s: String) {
        text += s + "\n"
        line = s
        waiting = false
        typed.signal()
    }
}

func print(_ items: Any..., separator: String = " ", terminator: String = "\n") {
    let s = items.map { String(describing: $0) }.joined(separator: separator) + terminator
    Swift.print(s, terminator: "")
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
    @FocusState private var typing: Bool

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(output.text).font(.system(.body, design: .monospaced)).textSelection(.enabled)
                        if output.finished { Text("The program has finished.").font(.footnote).foregroundColor(.secondary) }
                        Color.clear.frame(height: 1).id("end")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                }
                .onChange(of: output.text) { _ in scroll.scrollTo("end") }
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
