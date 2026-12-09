// LINQ, as methods and as queries.
using System;
using System.Collections.Generic;
using System.Linq;

class Person
{
    public string Name { get; set; }
    public int Age { get; set; }
    public string City { get; set; }
}

class Program
{
    static void Main()
    {
        int[] n = { 5, 3, 8, 1, 9, 2 };
        var people = new List<Person>
        {
            new Person { Name = "Ann", Age = 30, City = "Oslo" },
            new Person { Name = "bob", Age = 25, City = "Rome" },
            new Person { Name = "Cid", Age = 30, City = "Rome" },
        };
        Console.WriteLine(string.Join(",", n.Where(x => x > 2)) + " " + string.Join(",", n.Select(x => x * 2)));   //= n.filter(
        Console.WriteLine(string.Join(",", n.OrderBy(x => x)) + " " + string.Join(",", n.OrderByDescending(x => x).Take(2)) + " " + string.Join(",", n.Skip(4)));
        Console.WriteLine(n.Sum() + " " + n.Max() + " " + n.Min() + " " + n.Average().ToString("F2") + " " + n.Count() + " " + n.Count(x => x % 2 == 0));
        Console.WriteLine(n.First() + " " + n.Last() + " " + n.First(x => x > 5) + " " + n.FirstOrDefault(x => x > 50) + " " + n.Any(x => x == 8) + " " + n.All(x => x > 0) + " " + n.Any());
        Console.WriteLine(string.Join(" ", people.OrderBy(p => p.Age).ThenByDescending(p => p.Name).Select(p => p.Name)));   //= .thenBy(
        Console.WriteLine(string.Join(" ", people.OrderBy(p => p.Name).Select(p => p.Name)));
        Console.WriteLine(people.FirstOrDefault(p => p.City == "Paris") == null);
        var ann = people.FirstOrDefault(p => p.Name == "Ann");
        if (ann != null) Console.WriteLine(ann.Age);
        Console.WriteLine(people.Single(p => p.Name == "bob").Age + " " + people.Sum(p => p.Age) + " " + people.Max(p => p.Age) + " " + people.Average(p => p.Age).ToString("0.0"));
        foreach (var g in people.GroupBy(p => p.City).OrderBy(g => g.Key)) Console.WriteLine(g.Key + " " + g.Count() + " " + string.Join("/", g.Select(p => p.Name)));
        var ages = people.ToDictionary(p => p.Name, p => p.Age);
        Console.WriteLine(ages["Cid"] + " " + ages.Count);
        Console.WriteLine(string.Join(",", new[] { 1, 2, 2, 3 }.Distinct()) + " " + string.Join(",", new[] { 1, 2 }.Concat(new[] { 3 })) + " " + string.Join(",", new[] { 1, 2 }.Union(new[] { 2, 3 })) + " " + string.Join(",", new[] { 1, 2 }.Except(new[] { 2 })) + " " + string.Join(",", new[] { 1, 2 }.Intersect(new[] { 2 })));
        Console.WriteLine(string.Join(",", Enumerable.Range(1, 5).Reverse()) + " " + string.Join(",", Enumerable.Repeat("x", 3)) + " " + n.Aggregate((a, b) => a * 2 + b) + " " + n.Aggregate(100, (a, b) => a - b));
        Console.WriteLine(string.Join(",", people.SelectMany(p => p.Name.ToCharArray()).Take(4)) + " " + string.Join(",", n.TakeWhile(x => x != 1)) + " " + string.Join(",", n.SkipWhile(x => x != 1)));
        Console.WriteLine(string.Join(" ", n.Select((x, i) => i + ":" + x)) + " " + string.Join(",", new[] { 1, 2 }.Zip(new[] { "a", "b" }, (a, b) => a + b)) + " " + n.Contains(9) + " " + n.ElementAt(2));

        var query = from p in people                               //! The query runs at once
                    where p.Age >= 30
                    orderby p.Name descending
                    select p.Name + " " + p.City;
        foreach (string q in query) Console.WriteLine(q);
        var shapes = people.Select(p => new { p.Name, Old = p.Age > 26 }).Where(x => x.Old).ToList();
        Console.WriteLine(shapes.Count + " " + shapes[0].Name);
        try { Console.WriteLine(new int[0].First()); } catch (InvalidOperationException e) { Console.WriteLine(e.Message); }
        Console.WriteLine(new int[] { 1, 2, 3 }.SequenceEqual(new List<int> { 1, 2, 3 }) + " " + people.Select(p => p.City).Distinct().Count() + " " + "hello".Count(c => c == 'l') + " " + string.Concat("hello".Where(c => c != 'l')));
        object[] mixed = { 1, "a", 2 };
        Console.WriteLine(mixed.OfType<int>().Sum() + " " + people.MaxBy(p => p.Age).Name + " " + n.Chunk(4).Count());
    }
}
