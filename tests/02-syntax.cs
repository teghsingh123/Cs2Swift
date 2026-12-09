// Statements and functions.
using System;
using System.Collections.Generic;

class Program
{
    static int Add(int a, int b = 10) { return a + b; }        //= func add(_ a: Int, _ b: Int = 10) -> Int
    static int Sum(params int[] all) { int s = 0; foreach (int x in all) s += x; return s; }
    static void Twice(ref int x) { x *= 2; }                   //= _ x: inout Int
    static bool Half(int x, out int half) { half = x / 2; return x % 2 == 0; }
    static T Pick<T>(bool first, T a, T b) { return first ? a : b; }
    static string Size(int n) => n switch { < 0 => "negative", 0 => "zero", < 10 and > 5 => "medium", < 10 => "small", _ => "big" };
    static IEnumerable<int> Even(int max) { for (int i = 0; i <= max; i += 2) yield return i; }   //! collects all the items first

    static int Fib(int n)
    {
        int Inner(int k) { return k < 2 ? k : Inner(k - 1) + Inner(k - 2); }
        return Inner(n);
    }

    static void Main(string[] args)
    {
        for (int i = 0; i < 3; i++) Console.Write(i + " ");    //= for i in 0..<3
        for (int i = 3; i > 0; i--) Console.Write(i + " ");
        for (int i = 0; i < 20; i += 7) Console.Write(i + " ");
        Console.WriteLine();
        int n = 0;
        while (true) { n++; if (n == 2) continue; if (n > 4) break; Console.Write(n + " "); }
        do { n--; } while (n > 0);                             //= repeat {
        Console.WriteLine(n);

        foreach (char c in "abc") Console.Write(c + "-");
        Console.WriteLine();
        for (int i = 0, j = 10; i < j; i++, j -= 2) Console.Write(i + ":" + j + " ");
        Console.WriteLine();

        for (int i = 0; i < 4; i++)
        {
            switch (i)
            {
                case 0: Console.Write("zero "); break;
                case 1:
                case 2: Console.Write("few "); break;
                default: Console.Write("many "); break;
            }
        }
        string day = "sat";
        switch (day) { case "sat": case "sun": Console.WriteLine("weekend"); break; default: Console.WriteLine("work"); break; }

        Console.WriteLine(Add(1) + " " + Add(1, 2) + " " + Add(b: 5, a: 1) + " " + Sum() + " " + Sum(1, 2, 3) + " " + Fib(10));
        int v = 5;
        Twice(ref v);                                          //= twice(&v)
        bool even = Half(v, out int h);
        Console.WriteLine(v + " " + even + " " + h + " " + Pick(false, "a", "b") + " " + Pick(true, 1, 2));
        foreach (int s in new[] { -1, 0, 3, 7, 50 }) Console.Write(Size(s) + " ");
        Console.WriteLine();
        foreach (int x in Even(6)) Console.Write(x + " ");
        Console.WriteLine();

        Func<int, int> square = x => x * x;
        Action<string> say = s => Console.WriteLine("say " + s);
        Func<int, int, int> max = (a, b) => { if (a > b) return a; return b; };
        say(square(4) + " " + max(3, 9));
        int total = 0;
        Action add = () => total += 5;
        add(); add();
        Console.WriteLine(total);

        string text = null;
        text ??= "filled";
        Console.WriteLine(text + " " + (n == 0 ? "none" : "some"));
        Console.WriteLine(args.Length == 0 && !even | v > 3 ? 1 : 2);
        var list = new List<int>();
        int k = 0;
        while (k < 3) list.Add(k++);
        Console.WriteLine(string.Join(",", list));
        string path = @"C:\new\table", quote = "say \"hi\"\t{x}", many = @"two
lines";
        Console.WriteLine(path + quote + many.Length);
        Console.WriteLine($"{1 + 1} {{x}} {"in" + "side"} {3.14159:F2} {7,4}|{7,-4}|{"ab",5}|");
        const double Pi2 = Math.PI * 2;
        Console.WriteLine($"{Pi2:0.000}");
        checked { Console.WriteLine(n + 1); }
        object gate = new object();
        lock (gate) { Console.WriteLine("locked"); }           //! objc_sync_enter
        unchecked { int hash = 17; for (int i = 0; i < 10; i++) hash = hash * 31 + i; Console.WriteLine(hash); }
    }
}
