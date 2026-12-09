// Types, variables and numbers.
// "//=" is Swift that must be in the result, "//!" is part of a note for that line.
using System;

enum Color { Red, Green = 5, Blue }                        //= enum Color_: Int, CSEnum {
[Flags] enum Rights { None = 0, Read = 1, Write = 2, All = 3 }

struct Vector
{
    public double X, Y;
    public Vector(double x, double y) { X = x; Y = y; }
    public double Length() { return Math.Sqrt(X * X + Y * Y); }
    public void Scale(double by) { X *= by; Y *= by; }     //= mutating func scale(_ by: Double)
    public static Vector operator +(Vector a, Vector b) { return new Vector(a.X + b.X, a.Y + b.Y); }
}

class Program
{
    const int Limit = 10;
    static int counter;
    static string title = "types";

    static void Main()
    {
        int a = 7;                                         //= let a = 7
        long big = 5000000000L;
        double d = a / 2;                                  //= Double(a / 2)
        double e = a / 2.0;
        float f = 1.5f;                                    //= let f: Float = 1.5
        decimal price = 19.99m;
        bool yes = true;
        char letter = 'x';                                 //= let letter: Unicode.Scalar = "x"
        byte small = 200;
        uint u = 4000000000;
        Console.WriteLine(a + " " + big + " " + d + " " + e + " " + f + " " + price + " " + yes + " " + letter + " " + small + " " + u);

        int cast = (int)9.99;                              //= let cast: Int = 9
        int fromChar = letter + 1;
        char next = (char)(letter + 1);
        Console.WriteLine($"{cast} {fromChar} {next} {(int)letter}");
        Console.WriteLine($"{7 % 3} {-7 % 3} {-7 / 2} {7.5 % 2} {1 << 4} {255 & 15} {1 | 6} {5 ^ 1} {~5}");
        Console.WriteLine($"{1.0} {0.1 + 0.2} {1e20} {1.0 / 3} {double.NaN} {100.0f} {1e-7} {123456789.125}");
        Console.WriteLine(price * 2 + " " + price / 4m + " " + (price > 10));

        int? maybe = null;                                 //= var maybe: Int? = nil
        Console.WriteLine(maybe.HasValue + " " + (maybe ?? -1));
        maybe = 4;
        Console.WriteLine(maybe.Value + 1);
        int? sum = maybe + 1;
        Console.WriteLine(sum);

        string text = null;
        Console.WriteLine("[" + text + "] " + (text == null) + " " + (text ?? "none") + " " + (text?.Length ?? 0));
        text = "full";
        Console.WriteLine(text.Length);

        Color c = Color.Green;
        Console.WriteLine(c + " " + (int)c + " " + (Color)6 + " " + (c == Color.Green));
        Rights r = Rights.Read | Rights.Write;             //= .union(
        Console.WriteLine(r + " " + r.HasFlag(Rights.Write) + " " + (r & Rights.Read));

        var v = new Vector(3, 4);
        var w = v;
        w.Scale(2);
        Console.WriteLine(v.Length() + " " + w.Length() + " " + (v + w).X);

        var pair = (Name: "Ann", Age: 30);                 //= name: "Ann", age: 30
        Console.WriteLine(pair.Name + " " + pair.Age);
        var (first, second) = (1, "two");
        Console.WriteLine(first + second);

        counter++;
        counter += Limit;
        int before = counter++;
        Console.WriteLine(title + " " + counter + " " + before + " " + ++counter);

        int[] numbers = { 3, 1, 2 };                       //= [Int] = [3, 1, 2]
        int[,] grid = new int[2, 3];                       //= CSGrid
        grid[1, 2] = 9;
        int[][] jagged = { new[] { 1 }, new[] { 2, 3 } };
        Console.WriteLine(numbers.Length + " " + numbers[0] + " " + grid[1, 2] + " " + grid.GetLength(1) + " " + jagged[1][1]);
        object o = 5;
        Console.WriteLine(o is int ? "int" : "other");
        if (o is int n && n > 3) Console.WriteLine("n " + n);
        Console.WriteLine(int.MaxValue + " " + byte.MaxValue + " " + sizeof(int));
        string same = "a" + 1 + 'b' + 2.5 + true;
        Console.WriteLine(same);
    }
}
