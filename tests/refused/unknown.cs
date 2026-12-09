// Names that are not in the database, or not in .NET at all.
using System;
using System.Linq;
using Other.Company;

class Program
{
    static void Main()
    {
        var w = new Widget(5);                                                //x Widget: not part of .NET
        int bits = System.Numerics.BitOperations.PopCount(7u);                //x BitOperations.PopCount: Not in the database
        Console.WriteLine(Array.ConvertAll(new[] { 1 }, x => x + bits).Length);
        var look = new[] { 1, 2 }.ToLookup(x => x % 2);                       //x ToLookup: no lookup type
#if DEBUG
        Console.WriteLine("debug only");                                      //x #if: switched off
#endif
    }
}
