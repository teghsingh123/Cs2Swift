// Regular expressions.
using System;
using System.Text.RegularExpressions;

class Program
{
    static void Main()
    {
        string text = "Order 66 on 2024-05-04, order 7 on 2023-12-31";
        Console.WriteLine(Regex.IsMatch(text, @"\d{4}-\d\d-\d\d") + " " + Regex.IsMatch(text, "^order") + " " + Regex.IsMatch(text, "^order", RegexOptions.IgnoreCase));   //= CSRegex("\\d{4}-\\d\\d-\\d\\d").isMatch(text)
        Match m = Regex.Match(text, @"(\d{4})-(?<month>\d\d)");
        Console.WriteLine(m.Success + " " + m.Value + " " + m.Index + " " + m.Length + " " + m.Groups[1].Value + " " + m.Groups["month"].Value + " " + m.Groups.Count);
        foreach (Match x in Regex.Matches(text, @"order (\d+)", RegexOptions.IgnoreCase)) Console.Write(x.Groups[1].Value + " ");
        Console.WriteLine(Regex.Matches(text, @"\d+").Count);
        Console.WriteLine(Regex.Replace(text, @"\d+", "#") + " " + Regex.Replace("a b", @"(\w) (\w)", "$2-$1"));
        Console.WriteLine(Regex.Replace("3 and 4", @"\d", x => (int.Parse(x.Value) * 2).ToString()));
        Console.WriteLine(string.Join("|", Regex.Split("a1b22c", @"\d+")) + " " + Regex.Escape("a.b"));
        var word = new Regex(@"\b[a-z]+\b", RegexOptions.IgnoreCase | RegexOptions.Compiled);
        Console.WriteLine(word.Matches("One two 3").Count + " " + word.Replace("One 2", "_") + " " + word.IsMatch("12") + " " + word.Match("12").Success);
        Console.WriteLine(Regex.Match("none", @"\d").Value == "");
        try { new Regex("("); } catch (ArgumentException) { Console.WriteLine("bad pattern"); }
        Console.WriteLine(Regex.Replace("price: 5", @"(?<n>\d)", "${n}0 $$"));
        // One name for two groups, as C# allows: the one that matched counts.
        var two = Regex.Match("https://b.cc/api/xyz", @"^https://(?:a\.cc/(?<full>api/(?<rest>\w+))|b\.cc/(?<full>api/(?<rest>\w+)))$");
        Console.WriteLine(two.Success + " " + two.Groups["full"].Value + " " + two.Groups["rest"].Value + " " + Regex.Replace("a1 b2", @"(?<x>a)\d|(?<x>b)\d", "${x}!"));
    }
}
