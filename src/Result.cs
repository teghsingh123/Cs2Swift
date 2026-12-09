using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

namespace Cs2Swift
{
    public class Problem
    {
        // unknown: not in the database yet          missing: not part of .NET, and not in the opened files either
        // syntax:  language feature not handled     known:   deliberately not convertible (no Swift equivalent)
        // parse:   the C# itself has an error       note:    converted, but behaves differently
        public string Kind, Name, Message, Instead, Text;
        /// <summary>The file the line is in; null for the main file.</summary>
        public string File;
        public int Line;
        public string Place => (File == null ? "" : File + " ") + "line " + Line;
        public bool IsNote => Kind == "note";
    }

    public class Result
    {
        public string Code;
        public List<Problem> Problems = new();
        /// <summary>The other files that were converted along with this one.</summary>
        public List<string> Merged = new();
        public HashSet<string> Imports = new();
        /// <summary>Swift that starts the program, for the iPhone project; null when there is nothing to start.</summary>
        public string Start;
        public bool UsesForms;

        public IEnumerable<Problem> Missing => Problems.Where(p => !p.IsNote);
        public bool Complete => Code != null && !Missing.Any();

        static void Section(StringBuilder sb, string title, IEnumerable<Problem> all)
        {
            var list = all.ToList();
            if (list.Count == 0) return;
            if (title != null) sb.AppendLine(title);
            foreach (var g in list.GroupBy(p => (p.Name, p.Message)))
            {
                var f = g.First();
                var lines = g.GroupBy(p => p.File ?? "").Select(x => { var n = x.Select(p => p.Line).Distinct().OrderBy(l => l).ToList(); return (x.Key == "" ? "" : x.Key + " ") + "line " + string.Join(", ", n.Take(12)) + (n.Count > 12 ? " and " + (n.Count - 12) + " more" : ""); });
                sb.AppendLine("  " + f.Name + "  (" + string.Join("; ", lines) + ")");
                sb.AppendLine("      " + f.Message);
                if (f.Instead != null) sb.AppendLine("      Instead: " + f.Instead);
                if (!f.IsNote && f.Text != f.Name) sb.AppendLine("      > " + f.Text);
            }
            if (title != null) sb.AppendLine();
        }

        /// <summary>Everything that was not converted; made to be pasted back as a request for new mappings.</summary>
        public string Unsupported()
        {
            var sb = new StringBuilder();
            Section(sb, "ERRORS IN THE C#", Problems.Where(p => p.Kind == "parse"));
            Section(sb, "NO SWIFT EQUIVALENT", Problems.Where(p => p.Kind == "known"));
            Section(sb, "NOT IN THE DATABASE YET", Problems.Where(p => p.Kind == "unknown"));
            Section(sb, "NOT FOUND (another library, or a file that was not opened)", Problems.Where(p => p.Kind == "missing"));
            Section(sb, "UNSUPPORTED SYNTAX", Problems.Where(p => p.Kind == "syntax"));
            return sb.ToString().TrimEnd();
        }

        public string Notes()
        {
            var sb = new StringBuilder();
            Section(sb, null, Problems.Where(p => p.IsNote));
            return sb.ToString().TrimEnd();
        }

        public string Report()
        {
            string a = Unsupported(), b = Notes();
            return a + (a != "" && b != "" ? Environment.NewLine + Environment.NewLine : "") + (b == "" ? "" : "NOTES" + Environment.NewLine + b);
        }

        public string Summary()
        {
            if (Code == null) return "Not converted: the C# has errors.";
            int n = Missing.Count(), k = Problems.Count(p => p.IsNote);
            return (n == 0 ? "Everything was converted" : n + (n == 1 ? " thing" : " things") + " could not be converted") + (k > 0 ? ", " + k + (k == 1 ? " note." : " notes.") : ".") + (Merged.Count > 0 ? " Includes " + string.Join(", ", Merged) + "." : "");
        }
    }
}
