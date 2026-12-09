// Exceptions.
using System;

class StockException : Exception
{
    public int Missing { get; }
    public StockException(string message, int missing) : base(message) { Missing = missing; }
}
class DeepException : StockException { public DeepException() : base("deep", 1) { } }

class Program
{
    static int Check(int n)                                        //= throws -> Int
    {
        if (n < 0) throw new ArgumentException("negative");        //= throw ArgumentException("negative")
        if (n == 0) throw new StockException("empty", 5);
        if (n > 100) throw new DeepException();
        return n;
    }
    static string Try(int n)
    {
        try { return "ok " + Check(n); }
        catch (StockException e) when (e.Missing > 3) { return e.Message + " " + e.Missing; }   //= catch let e as StockException where
        catch (StockException e) { return "other " + e.Message; }
        catch (Exception e) { return e.GetType().Name + ": " + e.Message; }                      //! A Swift catch does not see these
        finally { Console.Write("[f]"); }
    }
    static void Outer()
    {
        try { Check(-1); }
        catch (Exception e) { throw new InvalidOperationException("outer", e); }
    }
    static void Again() { try { Check(0); } catch { Console.WriteLine("again"); throw; } }
    static int Parse(string s) => int.TryParse(s, out int n) ? n : throw new FormatException("bad " + s);

    static void Main()
    {
        foreach (int n in new[] { 1, 0, -1, 200 }) Console.WriteLine(Try(n));
        try { Outer(); } catch (InvalidOperationException e) { Console.WriteLine(e.Message + " < " + e.InnerException.Message); }
        try { Again(); } catch (StockException e) { Console.WriteLine("got " + e.Missing); }
        try { int.Parse("x"); } catch (FormatException) { Console.WriteLine("format"); }
        try { Parse("y"); } catch (FormatException e) { Console.WriteLine(e.Message); }
        try { throw new NotImplementedException(); } catch (NotImplementedException e) { Console.WriteLine(e.Message); }
        try { throw new ArgumentNullException("name"); } catch (ArgumentException e) { Console.WriteLine(e.Message); }
        Func<int, int> risky = x => Check(x);
        try { risky(-5); } catch (ArgumentException e) { Console.WriteLine(e.Message); }
        bool ok = false;
        try { ok = Check(5) == 5; } finally { Console.WriteLine("ok " + ok); }
    }
}
