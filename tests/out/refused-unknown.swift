// Converted from unknown.cs by cs2swift. Swift 5, iOS 16 or later.
// To start it: try Program.main()
//
// NOT CONVERTED (look for TODO; each spot fails with an error if the app reaches it):
//   line 10: Widget
//   line 11: BitOperations.PopCount
//   line 13: Enumerable.ToLookup
//   line 13: ILookup
//   line 15: #if

import Foundation

// TODO: C# line 15: switched off by #if, not converted:
//           Console.WriteLine("debug only");                                      //x #if: switched off
class Program {

    static func main() throws {
        //x Widget: not part of .NET
        // TODO: C# line 10: new Widget(5)
        //       This type is not part of .NET and is not in the opened files. Instead: Open the file that contains it, or add it to database\custom.txt.
        let w = try CS.todo("new Widget (C# line 10)", as: Any.self)
        //x BitOperations.PopCount: Not in the database
        // TODO: C# line 11: System.Numerics.BitOperations.PopCount(7u)
        //       Not in the database yet. It can be added to database\custom.txt.
        let bits: Int = try CS.todo("BitOperations.PopCount (C# line 11)", as: Int.self)
        print(String([1].map({ x in x + bits }).count))
        //x ToLookup: no lookup type
        // TODO: C# line 13: new[] { 1, 2 }.ToLookup(x => x % 2)
        //       Swift has no lookup type. Instead: Use GroupBy, or a Dictionary of lists.
        // TODO: C# line 13: look = new[] { 1, 2 }.ToLookup(x => x % 2)
        //       This kind of LINQ result has no Swift form. Instead: Use GroupBy or ToDictionary, or plain LINQ.
        let look: Any = try CS.todo("Enumerable.ToLookup (C# line 13)", as: Any.self)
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
