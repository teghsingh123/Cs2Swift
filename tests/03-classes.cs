// Classes, interfaces, inheritance, properties, events, generics and records.
using System;
using System.Collections.Generic;

interface IShape { double Area(); string Name { get; } }       //= protocol IShape

abstract class Shape : IShape
{
    static int made;
    public static int Made { get { return made; } }
    protected Shape() { made++; }
    public abstract double Area();
    public virtual string Name { get { return "shape"; } }
    public override string ToString() { return Name + " of " + Area().ToString("F1"); }   //= var description: String
}

class Circle : Shape                                           //= class Circle: Shape
{
    readonly double radius;
    public Circle(double radius) { this.radius = radius; }
    public override double Area() { return Math.PI * radius * radius; }   //= override func area() -> Double
    public override string Name { get { return "circle"; } }
}

class Rectangle : Shape
{
    public double Width { get; set; }
    public double Height { get; private set; }
    public Rectangle(double w, double h) { Width = w; Height = h; }
    public Rectangle(double side) : this(side, side) { }       //= convenience init(
    public override double Area() => Width * Height;
    public override string Name => Width == Height ? "square" : base.Name;
}

class Account
{
    decimal balance;
    public event Action<decimal> Changed;
    public event EventHandler Empty;
    public decimal Balance
    {
        get { return balance; }
        set { balance = value; Changed?.Invoke(value); if (balance == 0 && Empty != null) Empty(this, EventArgs.Empty); }
    }
}

class Box<T>
{
    readonly List<T> items = new List<T>();
    public int Count { get { return items.Count; } }
    public void Put(T item) { items.Add(item); }
    public T this[int i] { get { return items[i]; } set { items[i] = value; } }   //= subscript(
    public T Last() { return items[items.Count - 1]; }
}

record Person(string Name, int Age);
class Node { public int Value; public Node Next; public Node(int v) { Value = v; } }

static class Extra
{
    public static string Shout(this string s) { return s.ToUpper() + "!"; }
    public static int Double(this int n) => n * 2;
}

class Resource : IDisposable
{
    public string Id;
    public Resource(string id) { Id = id; Console.WriteLine("open " + id); }
    public void Dispose() { Console.WriteLine("close " + Id); }
}

class Program
{
    static void Show(IShape s) { Console.WriteLine(s.Name + " " + s.Area().ToString("0.00")); }

    static void Main()
    {
        var shapes = new List<Shape> { new Circle(1), new Rectangle(2, 3), new Rectangle(4) };
        foreach (var s in shapes) { Console.WriteLine(s); Show(s); }
        Console.WriteLine(Shape.Made);
        var r = (Rectangle)shapes[1];                          //! the app stops
        r.Width = 10;
        Console.WriteLine(shapes[1].Area());
        foreach (var s in shapes)
        {
            if (s is Circle) Console.Write("c ");
            else if (s is Rectangle q && q.Height > 3) Console.Write("tall ");
            var circle = s as Circle;                          //= as? Circle
            Console.Write((circle == null ? "no" : circle.Name) + " ");
        }
        Console.WriteLine();

        var a = new Account();
        a.Changed += v => Console.WriteLine("now " + v);
        a.Empty += (sender, e) => Console.WriteLine("empty " + (sender == a));
        a.Balance = 5;
        a.Balance -= 5;

        var box = new Box<string>();
        box.Put("a"); box.Put("b");
        box[0] = "z";
        Console.WriteLine(box[0] + box.Last() + box.Count);

        var p = new Person("Ann", 30);
        var older = p with { Age = 31 };
        Console.WriteLine(p + " " + older.Age + " " + (p == new Person("Ann", 30)) + " " + (p == older));

        var first = new Node(1);
        first.Next = new Node(2);
        first.Next.Next = new Node(3);
        int sum = 0;
        for (var n = first; n != null; n = n.Next) sum += n.Value;
        Console.WriteLine(sum + " " + (first.Next == first) + " " + (first.Next.Next.Next == null));
        Console.WriteLine("hey".Shout() + 4.Double());
        using (var x = new Resource("one")) Console.WriteLine("use " + x.Id);
        using var y = new Resource("two");
        Console.WriteLine("end");
    }
}
