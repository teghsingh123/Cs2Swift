// Converted from windows.cs by cs2swift. Swift 5, iOS 16 or later.
// To start it: try Program.main()
//
// NOT CONVERTED (look for TODO; each spot fails with an error if the app reaches it):
//   line 9: [DllImport]
//   line 9: MessageBeep (P/Invoke)
//   line 12: Process.Start
//   line 13: Registry.CurrentUser
//   line 13: RegistryKey.OpenSubKey
//   line 13: RegistryKey
//   line 15: Environment.MachineName
//   line 16: Console.Read
//   line 18: Environment.Exit

import Foundation

class Program {

    // TODO: C# line 9: DllImport("user32.dll")
    //       This belongs to calls into Windows, which do not exist on an iPhone. Instead: Look for the same function in Foundation or UIKit.
    // TODO: C# line 9: [DllImport("user32.dll")] static extern bool MessageBeep(uint type);
    //       Functions in Windows DLLs (P/Invoke) do not exist on an iPhone. Instead: Look for the same function in Foundation or UIKit.
    static func messageBeep(_ type_: UInt32) throws -> Bool {
        return try CS.todo("MessageBeep (C# line 9)", as: Bool.self)
    }

    static func main() throws {
        //x Process.Start: cannot start other programs
        // TODO: C# line 12: Process.Start("notepad.exe")
        //       An iPhone app cannot start other programs. Instead: Do the work in the app itself, or open a web page or another app with UIApplication.shared.open(url).
        try CS.todo("Process.Start (C# line 12)", as: Any.self)
        //x Registry.CurrentUser: no Windows registry
        // TODO: C# line 13: CurrentUser
        //       iPhones have no Windows registry and no Windows dialogs. Instead: Use UserDefaults.standard to remember settings.
        // TODO: C# line 13: Registry.CurrentUser.OpenSubKey("Software")
        //       iPhones have no Windows registry and no Windows dialogs. Instead: Use UserDefaults.standard to remember settings.
        // TODO: C# line 13: key = Registry.CurrentUser.OpenSubKey("Software")
        //       iPhones have no Windows registry and no Windows dialogs. Instead: Use UserDefaults.standard to remember settings.
        let key: Any = try CS.todo("RegistryKey.OpenSubKey (C# line 13)", as: Any.self)
        _ = try Program.messageBeep(0)
        //x Environment.MachineName: about the Windows PC
        // TODO: C# line 15: MachineName
        //       This is about the Windows PC, and has no meaning on an iPhone. Instead: Use UIDevice.current for the name and version of the phone.
        let name: String = try CS.todo("Environment.MachineName (C# line 15)", as: String.self)
        //x Console.Read: no console to type in
        // TODO: C# line 16: Console.Read()
        //       An iPhone app has no console to type in. Instead: Use a TextField in SwiftUI, and run the rest of the code from a Button.
        let line: Int = try CS.todo("Console.Read (C# line 16)", as: Int.self)
        print("still converted \(name)\(line)")
        //x Environment.Exit: must not close itself
        // TODO: C# line 18: Environment.Exit(1)
        //       An iPhone app must not close itself. Instead: Return from the method.
        try CS.todo("Environment.Exit (C# line 18)", as: Void.self)
    }
}

// ---------------------------------------------------------------------------
// Helpers that reproduce .NET behavior. Only the ones this program uses.
// ---------------------------------------------------------------------------

enum CS {
    /// Stands for C# that could not be converted. Fails when the app gets here.
    static func todo<T>(_ what: String, as type: T.Type) throws -> T {
        throw NotSupportedException("Not converted: " + what)
    }
}

class NotSupportedException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Specified method is not supported." }
}

class Exception: Error, CustomStringConvertible, @unchecked Sendable {
    private let given: String?
    let innerException: Exception?
    init(_ message: String? = nil, _ inner: Exception? = nil) { given = message; innerException = inner }
    var standardMessage: String { return "Exception of type '\(type(of: self))' was thrown." }
    var message: String { return given ?? standardMessage }
    var description: String { return "\(type(of: self)): \(message)" + (innerException.map { " ---> " + $0.description } ?? "") }
    var baseException: Exception { return innerException?.baseException ?? self }
}
