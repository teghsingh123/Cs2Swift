// string, char, StringBuilder, Convert, formats and Console.
using System;
using System.Globalization;
using System.Text;

class Program
{
    static void Main()
    {
        string s = "  Hello, World  ";
        Console.WriteLine("[" + s.Trim() + "][" + s.TrimStart() + "][" + s.TrimEnd() + "]" + s.Length);
        s = s.Trim();
        Console.WriteLine(s.ToUpper() + s.ToLower() + s.Substring(7) + s.Substring(0, 5));   //! C# throws an error
        Console.WriteLine(s.IndexOf("o") + " " + s.IndexOf('o', 5) + " " + s.LastIndexOf("o") + " " + s.IndexOf("x") + " " + s.IndexOf("WORLD", StringComparison.OrdinalIgnoreCase));
        Console.WriteLine(s.Contains("World") + " " + s.StartsWith("Hell") + " " + s.EndsWith("ld") + " " + s.StartsWith("HELLO", StringComparison.OrdinalIgnoreCase));
        Console.WriteLine(s.Replace("l", "L") + s.Replace('o', '0') + s.Insert(5, "!") + s.Remove(5) + s.Remove(0, 7));   //= .replacingOccurrences(of: "l", with: "L")
        Console.WriteLine(string.Join("|", "a,b,,c".Split(',')) + " " + "a,b,,c".Split(',').Length + " " + string.Join("|", "a, b;c".Split(new[] { ',', ';' }, StringSplitOptions.RemoveEmptyEntries)));
        Console.WriteLine(string.Join("|", "one--two--three".Split(new[] { "--" }, StringSplitOptions.None)) + " " + string.Join("|", " x  y ".Split(' ', StringSplitOptions.RemoveEmptyEntries)));
        Console.WriteLine("7".PadLeft(3, '0') + "[" + "ab".PadRight(5) + "]" + "ab".PadLeft(4));
        Console.WriteLine(s[0] + " " + s[s.Length - 1] + " " + s[^2] + " " + s[0..4] + " " + s[7..]);
        Console.WriteLine(string.IsNullOrEmpty("") + " " + string.IsNullOrWhiteSpace("  ") + " " + string.IsNullOrEmpty(null) + " " + (string.Empty == ""));
        Console.WriteLine(string.Compare("a", "b") + " " + "b".CompareTo("a") + " " + string.Equals("A", "a", StringComparison.OrdinalIgnoreCase) + " " + "x".Equals("x"));
        Console.WriteLine(new string('-', 5) + string.Concat("a", "b") + new string(new[] { 'x', 'y' }));
        Console.WriteLine("a\r\nb".Length + " " + "a\tb".Length + " " + "é".Length + " " + 'a'.ToString() + (int)'A');
        Console.WriteLine("xxabcxx".Trim('x') + "path/".TrimEnd('/') + "a.b.c".LastIndexOf('.'));

        char c = 'b';
        Console.WriteLine(char.IsLetter(c) + " " + char.IsDigit('5') + " " + char.IsUpper(c) + " " + char.ToUpper(c) + " " + char.IsWhiteSpace(' ') + " " + char.IsLetterOrDigit('_') + " " + (c - 'a') + " " + (c > 'a'));
        string reversed = "";
        foreach (char x in "abc") reversed = x + reversed;
        char[] letters = "hello".ToCharArray();
        letters[0] = 'J';
        Console.WriteLine(reversed + new string(letters));

        var sb = new StringBuilder();
        sb.Append("a").Append(1).Append('c').Append(2.5).AppendLine().AppendFormat("{0}-{1}", 1, "x");
        sb.Insert(0, ">").Replace("a", "b");
        sb.Length--;
        Console.WriteLine(sb.ToString().Replace("\r", "") + sb[0]);
        sb.Clear();
        Console.WriteLine(sb.Length);

        Console.WriteLine(int.Parse("42") + double.Parse("2.5", CultureInfo.InvariantCulture) + " " + Convert.ToInt32("7") + " " + Convert.ToInt32(2.5) + " " + Convert.ToInt32(3.5) + " " + Convert.ToInt32("ff", 16));   //= CS.parseInt("42")
        int n;
        Console.WriteLine(int.TryParse("12", out n) + " " + n + " " + int.TryParse("x", out n) + " " + n + " " + bool.Parse("True") + " " + decimal.Parse("1.25"));
        if (double.TryParse("1,234.5", out double big)) Console.WriteLine(big);
        Console.WriteLine(1234567.891.ToString("N2") + " " + 1234.5.ToString("F0") + " " + 0.256.ToString("P1") + " " + 42.ToString("D5") + " " + 255.ToString("X") + " " + 255.ToString("x4") + " " + 1234.5.ToString("C"));
        Console.WriteLine(2.5.ToString("F0") + " " + 0.125.ToString("F2") + " " + 1234.5678.ToString("#,##0.00") + " " + 5.ToString("000") + " " + 0.5.ToString("#.##") + " " + 12.0.ToString("0.##") + " " + 0.1234.ToString("0.0%") + " " + (-5.5).ToString("N1") + " " + 12345.678.ToString("E2"));
        Console.WriteLine(string.Format("{0} {1:F1} {0} {2,6}|", "a", 1.25, 42) + string.Format("{{}}"));
        Console.WriteLine("{0} and {1}", 1, "two");
        Console.WriteLine(Convert.ToString(10, 2) + " " + Convert.ToBase64String(Encoding.UTF8.GetBytes("hi")) + " " + Encoding.UTF8.GetString(Convert.FromBase64String("aGk=")) + " " + Encoding.UTF8.GetBytes("é").Length);
        Console.Write("no line");
        Console.WriteLine();
        Console.WriteLine(true + " " + null + 'x' + 1.0 + " " + (object)3 + " " + 1.15m);
    }
}
