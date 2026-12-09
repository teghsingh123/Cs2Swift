// DateTime, TimeSpan, Math, Random, Guid, Stopwatch and enums.
using System;
using System.Diagnostics;

enum Season { Spring, Summer }
class Program
{
    static void Main()
    {
        var d = new DateTime(2024, 2, 28, 13, 5, 9);               //= CS.date(2024, 2, 28, 13, 5, 9)
        Console.WriteLine(d.Year + " " + d.Month + " " + d.Day + " " + d.Hour + " " + d.Minute + " " + d.Second + " " + d.DayOfWeek + " " + d.DayOfYear);
        Console.WriteLine(d.ToString("yyyy-MM-dd HH:mm:ss") + " " + d.ToString("d MMM yy h:mm tt") + " " + d.ToString("dddd, MMMM d") + " " + d.AddDays(2).ToString("MM/dd") + " " + d.AddMonths(1).Month + " " + d.AddHours(12).Day);
        Console.WriteLine(d);
        Console.WriteLine(d.ToShortDateString() + " " + d.ToString("s") + " " + d.Date.Hour);
        TimeSpan t = new DateTime(2024, 3, 1) - new DateTime(2024, 2, 28);
        Console.WriteLine(t.Days + " " + t.TotalHours + " " + t + " " + (d > new DateTime(2024, 1, 1)) + " " + d.TimeOfDay);
        var span = TimeSpan.FromMinutes(90.5);
        Console.WriteLine(span + " " + span.Hours + " " + span.Minutes + " " + span.Seconds + " " + span.TotalSeconds + " " + (span + new TimeSpan(1, 0, 0)).TotalMinutes + " " + span.ToString(@"hh\:mm"));
        Console.WriteLine(DateTime.Parse("2024-12-31").Day + " " + DateTime.TryParse("nope", out DateTime bad) + " " + DateTime.ParseExact("05.06.2024", "dd.MM.yyyy", null).Month + " " + DateTime.IsLeapYear(2024) + " " + DateTime.DaysInMonth(2023, 2));
        Console.WriteLine((DateTime.Now - DateTime.Now).TotalDays < 1);

        Console.WriteLine(Math.Abs(-5) + " " + Math.Max(2, 7) + " " + Math.Min(2.5, 1) + " " + Math.Pow(2, 10) + " " + Math.Sqrt(81) + " " + Math.Floor(-1.5) + " " + Math.Ceiling(1.2) + " " + Math.Truncate(-1.7) + " " + Math.Sign(-3) + " " + Math.Clamp(15, 0, 10));
        Console.WriteLine(Math.Round(2.5) + " " + Math.Round(3.5) + " " + Math.Round(2.345, 2) + " " + Math.Round(2.5, MidpointRounding.AwayFromZero) + " " + Math.Round(1.255m, 2) + " " + Math.PI.ToString("F4") + " " + Math.Sin(0) + " " + Math.Log10(1000) + " " + Math.Floor(2.7m));
        var r = new Random(1);                                     //! The same seed gives other numbers
        int x = r.Next(1, 7);
        Console.WriteLine(x >= 1 && x < 7 && r.NextDouble() < 1 && r.Next(5) < 5);
        Guid g = Guid.NewGuid();
        Console.WriteLine(g.ToString().Length + " " + g.ToString("N").Length + " " + (g == Guid.Empty) + " " + (Guid.Parse(g.ToString()) == g));
        var w = Stopwatch.StartNew();
        w.Stop();
        Console.WriteLine(w.ElapsedMilliseconds < 1000);
        Console.WriteLine(Enum.Parse<Season>("Summer") + " " + Enum.TryParse("x", out Season s) + " " + s + " " + string.Join(",", Enum.GetNames<Season>()) + " " + Enum.GetValues<Season>().Length);
    }
}
