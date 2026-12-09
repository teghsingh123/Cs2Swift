using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;

namespace Cs2Swift
{
    /// <summary>Remembers everything that is not in the database yet, across runs, in one file.</summary>
    static class UnknownLog
    {
        public const string FileName = "unknown-mappings.txt";

        public static void Add(string home, Result r)
        {
            string path = Path.Combine(home, FileName);
            try
            {
                var have = new HashSet<string>(File.Exists(path) ? File.ReadAllLines(path) : new string[0]);
                // The C# can hold secrets, so only the names of .NET members are kept.
                var lines = r.Missing.Where(p => p.Kind == "unknown").Select(p => p.Name).Distinct().Where(l => !have.Contains(l)).ToList();
                if (lines.Count > 0) File.AppendAllLines(path, lines);
            }
            catch (IOException) { }                    // the log is a convenience; never fail a conversion over it
            catch (UnauthorizedAccessException) { }
        }
    }
}
