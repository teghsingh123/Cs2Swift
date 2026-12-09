// Converted from syntax.cs by cs2swift. Swift 5, iOS 16 or later.
// To start it: try Program.main()
//
// NOT CONVERTED (look for TODO; each spot fails with an error if the app reaches it):
//   line 10: throw in a property setter
//   line 11: event -=
//   line 16: unsafe
//   line 16: pointer
//   line 19: dynamic
//   line 22: goto
//   line 24: Task.Result
//   line 25: new SortedDictionary
//   line 26: catch (IndexOutOfRangeException)

import Foundation

class Account {
    private var _age: Int = 0
    var changed: [() throws -> Void] = []

    var age: Int {
        get {
            return self._age
        }
        set {
            if newValue < 0 {
                // TODO: C# line 10: throw new ArgumentException("age");
                //       Swift cannot pass an error out of a property setter. The app stops here instead. Instead: Use a method, such as setAge(_:), that can fail.
                fatalError("\(ArgumentException("age"))")
            }
            self._age = newValue
        }
    }

    func stop(_ a: @escaping () -> Void) throws {
        self.changed.append(a)
        // TODO: C# line 11: Changed -= a
        //       Swift cannot compare functions, so it cannot find the one to remove. Instead: Keep a bool that the function checks, and set it to false instead of removing the function.
        try CS.todo("event -= (C# line 11)", as: Void.self)
    }
}

class Program {

    // TODO: C# line 16: static unsafe void Pointer(int* p) { *p = 1; }
    //       Pointers and unsafe code are not converted. Instead: Use arrays and indexes.
    private static func pointer(_ p: Any) throws {
        // TODO: C# line 16: static unsafe void Pointer(int* p) { *p = 1; }
        //       Pointers and unsafe code are not converted. Instead: Use arrays and indexes.
        _ = try CS.todo("unsafe (C# line 16)", as: Int.self)
        _ = 1
    }

    static func main() throws {
        //x dynamic: must know the type
        // TODO: C# line 19: d = 5
        //       Swift must know the type of everything when it is compiled. Instead: Use the real type, or an interface.
        let d: Any = 5
        var i = 0
        //x goto: no goto
        if CS.postIncrement(&i) < 3 {
            // TODO: C# line 22: goto again;
            //       Swift has no goto. Instead: Use a loop with break or continue, or a method.
            try CS.todo("goto (C# line 22)", as: Void.self)
        }
        let t: Task<Int, Error> = Task<Int, Error>(operation: { 5 })
        //x Task.Result: cannot block
        // TODO: C# line 24: Result
        //       Swift cannot block until a task is ready. On the main thread that would freeze the app. Instead: Make the method async and use await.
        try print(String(CS.todo("Task.Result (C# line 24)", as: Int.self)))
        //x SortedDictionary: keeps itself sorted
        // TODO: C# line 25: new SortedDictionary<string, int>()
        //       Swift has no collection that keeps itself sorted. Instead: Use a Dictionary, HashSet or List, and sort with OrderBy when the order matters.
        let sorted = try CS.todo("new SortedDictionary (C# line 25)", as: Any.self)
        //x catch (IndexOutOfRangeException): stops a Swift app
        do {
            print(String([1][i]))
        // TODO: C# line 26: (IndexOutOfRangeException)
        //       An index that is out of range stops a Swift app at once. It is not an error that can be caught. Instead: Check the index first: if (i >= 0 && i < list.Count).
        } catch is IndexOutOfRangeException {
        }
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

    static func postIncrement<T: Numeric>(_ n: inout T) -> T { let old = n; n += 1; return old }
}

class ArgumentException: Exception, @unchecked Sendable {
    override init(_ message: String? = nil, _ inner: Exception? = nil) { super.init(message, inner) }
    init(_ message: String?, _ name: String) { super.init((message ?? "Value does not fall within the expected range.") + " (Parameter '" + name + "')") }
    override var standardMessage: String { return "Value does not fall within the expected range." }
}

class IndexOutOfRangeException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Index was outside the bounds of the array." }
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

class NotSupportedException: Exception, @unchecked Sendable {
    override var standardMessage: String { return "Specified method is not supported." }
}
