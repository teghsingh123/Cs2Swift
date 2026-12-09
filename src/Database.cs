using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using Microsoft.CodeAnalysis;

namespace Cs2Swift
{
    /// <summary>One mapping: a C# form, its Swift form, the imports it needs and how it behaves differently.</summary>
    public class Entry
    {
        public string Kind;                 // member, new, type, event, syntax, area
        public string Key;                  // System.String.Substring
        public string Form;                 // as written: string.Substring(int, int)
        public string[] Params;             // null = any overload
        public string Swift, Set, IfLet, Default, Array, Dispose, Unsupported, Instead, File;
        public int Line;
        public List<string> Imports = new(), Notes = new();
        public HashSet<string> Flags = new();
        public bool Has(string flag) => Flags.Contains(flag);
    }

    public class Helper { public string Name, Code; public string[] Names, Imports; public bool IsType; }

    public class Database
    {
        public readonly Dictionary<string, List<Entry>> Entries = new();
        public readonly Dictionary<string, Helper> Helpers = new();
        /// <summary>"//% Type" or "//% Type.Member": Swift written by hand for a part of the program's own code, such as the PS class of Ps2Cs.</summary>
        public readonly Dictionary<string, string> Swaps = new();
        /// <summary>C# declarations of library types that are not part of .NET, so that code using them can be understood.</summary>
        public string Stubs = "";
        static readonly string[] flags = { "throws", "async", "mutates", "optional", "copies", "codable", "equatable", "hashable", "class", "nodispose", "exits", "lazy", "nothrow", "nullitems", "setthrows", "untyped", "hoist" };

        static readonly Dictionary<string, string> keywords = new()
        {
            ["string"] = "System.String", ["int"] = "System.Int32", ["long"] = "System.Int64", ["short"] = "System.Int16", ["byte"] = "System.Byte", ["sbyte"] = "System.SByte",
            ["uint"] = "System.UInt32", ["ulong"] = "System.UInt64", ["ushort"] = "System.UInt16", ["double"] = "System.Double", ["float"] = "System.Single", ["decimal"] = "System.Decimal",
            ["bool"] = "System.Boolean", ["char"] = "System.Char", ["object"] = "System.Object"
        };

        public IEnumerable<Entry> All => Entries.Values.SelectMany(x => x);

        /// <summary>The folder that has "database" in it: next to the program, or in a Cs2Swift folder next to it.</summary>
        public static string Home { get; } = new[] { AppContext.BaseDirectory, Path.Combine(AppContext.BaseDirectory, "Cs2Swift") }.FirstOrDefault(d => File.Exists(Path.Combine(d, "database", "runtime-core.swift"))) ?? AppContext.BaseDirectory;

        public static Database Load(string dir)
        {
            var db = new Database();
            string data = Path.Combine(dir, "database");
            if (!Directory.Exists(data)) throw new DirectoryNotFoundException("Database folder not found: " + data);
            // custom.txt is loaded last so that it can override anything.
            foreach (var f in Directory.GetFiles(data, "*.txt").OrderBy(f => Path.GetFileName(f).ToLowerInvariant() == "custom.txt" ? 1 : 0).ThenBy(f => f)) db.LoadEntries(f);
            foreach (var f in Directory.GetFiles(data, "*.swift").OrderBy(f => f)) db.LoadHelpers(File.ReadAllLines(f));
            db.Stubs = string.Concat(Directory.GetFiles(data, "*.cs").OrderBy(f => f).Select(f => File.ReadAllText(f) + "\n"));
            return db;
        }

        void LoadEntries(string file)
        {
            string[] lines = File.ReadAllLines(file);
            string ns = "";
            var open = new List<Entry>();        // several [forms] under each other share what follows
            bool body = false;
            for (int i = 0; i < lines.Length; i++)
            {
                string line = lines[i].Trim();
                int lineNo = i + 1;
                if (line == "" || line.StartsWith("#")) continue;
                if (line == "helper:")
                {
                    var code = new List<string>();
                    while (++i < lines.Length && lines[i].Trim() != "endhelper") code.Add(lines[i]);
                    LoadHelpers(code.ToArray());
                    continue;
                }
                // An indented line continues the previous one.
                while (i + 1 < lines.Length && lines[i + 1].Length > 0 && char.IsWhiteSpace(lines[i + 1][0]) && lines[i + 1].Trim() != "") line += " " + lines[++i].Trim();
                Exception Bad(string m) => new FormatException($"{Path.GetFileName(file)} line {lineNo}: {m}\n  {line}");

                if (line.StartsWith("namespace:")) { ns = line.Substring(10).Trim(); continue; }
                if (line.StartsWith("["))
                {
                    if (!line.EndsWith("]")) throw Bad("expected [C# form]");
                    if (body) { open.Clear(); body = false; }
                    var e = ParseForm(line.Substring(1, line.Length - 2).Trim(), ns, Bad);
                    e.File = Path.GetFileName(file); e.Line = lineNo;
                    open.Add(e);
                    string id = e.Kind + " " + e.Key;
                    if (!Entries.TryGetValue(id, out var list)) Entries[id] = list = new();
                    list.RemoveAll(x => Same(x.Params, e.Params));
                    list.Add(e);
                    continue;
                }
                var kv = Regex.Match(line, @"^(\w+):\s*(.*)$");
                if (!kv.Success) throw Bad("not a valid database line");
                if (open.Count == 0) throw Bad("expected [C# form] first");
                body = true;
                string v = kv.Groups[2].Value;
                foreach (var e in open)
                    switch (kv.Groups[1].Value)
                    {
                        case "swift": e.Swift = v; break;
                        case "set": e.Set = v; break;
                        case "iflet": e.IfLet = v; break;
                        case "default": e.Default = v; break;
                        case "array": e.Array = v; break;
                        case "dispose": e.Dispose = v; break;
                        case "import": e.Imports.AddRange(Words(v)); break;
                        case "note": e.Notes.Add(v); break;
                        case "unsupported": e.Unsupported = v; break;
                        case "instead": e.Instead = v; break;
                        case "flags":
                            foreach (var f in Words(v)) { if (!flags.Contains(f)) throw Bad("unknown flag '" + f + "'"); e.Flags.Add(f); }
                            break;
                        default: throw Bad("unknown setting '" + kv.Groups[1].Value + ":'");
                    }
            }
        }

        static bool Same(string[] a, string[] b) => a == null ? b == null : b != null && a.SequenceEqual(b);

        // string.Substring(int, int)   new List(int)   type List   event Button.Click   syntax lock   area System.Windows
        static Entry ParseForm(string form, string ns, Func<string, Exception> bad)
        {
            var m = Regex.Match(form, @"^(new|type|event|syntax|area)\s+(.*)$");
            var e = new Entry { Form = form, Kind = m.Success ? m.Groups[1].Value : "member" };
            string rest = m.Success ? m.Groups[2].Value : form;
            if (e.Kind == "syntax" || e.Kind == "area") { e.Key = rest; return e; }
            var p = Regex.Match(rest, @"^([\w.]+)(?:\((.*)\))?$");
            if (!p.Success) throw bad("cannot read this C# form");
            if (p.Groups[2].Success) e.Params = p.Groups[2].Value.Split(',').Select(x => x.Trim()).Where(x => x != "").ToArray();
            string name = p.Groups[1].Value, first = name.Split('.')[0];
            e.Key = keywords.TryGetValue(first, out var full) ? full + name.Substring(first.Length) : ns == "" ? name : ns + "." + name;
            return e;
        }

        static List<string> Words(string s) => s.Split(new[] { ' ', ',', '\t' }, StringSplitOptions.RemoveEmptyEntries).ToList();

        // Helper files are Swift split by "//# name [name...]" (a member of enum CS) or "//## TypeName" (a type).
        // "imports=Foundation,SwiftUI" lists the imports it needs; Foundation is always there.
        void LoadHelpers(string[] lines)
        {
            Helper h = null;
            var sb = new StringBuilder();
            string swap = null;
            void Flush() { if (swap != null) Swaps[swap] = sb.ToString().TrimEnd(); else if (h != null) { h.Code = sb.ToString().TrimEnd(); foreach (var n in h.Names) Helpers[n] = h; } sb.Clear(); swap = null; h = null; }
            foreach (var l in lines)
            {
                if (l.StartsWith("//% ")) { Flush(); swap = l.Substring(4).Trim(); }
                else if (l.StartsWith("//#"))
                {
                    Flush();
                    var imports = Regex.Match(l, @"imports=(\S+)");
                    var words = Words(Regex.Replace(l.TrimStart('/', '#'), @"imports=\S+", ""));
                    h = new Helper { IsType = l.StartsWith("//##"), Name = words[0], Names = words.ToArray(), Imports = imports.Success ? imports.Groups[1].Value.Split(',') : new string[0] };
                }
                else if (h != null || swap != null) sb.Append(l.TrimEnd()).Append('\n');
            }
            Flush();
        }

        /// <summary>All helpers the given Swift uses, directly or through other helpers. Strings and comments must be taken out first.</summary>
        public List<Helper> HelpersFor(string code, List<string> missing)
        {
            var found = new List<Helper>();
            var queue = new Queue<string>();
            queue.Enqueue(code);
            while (queue.Count > 0)
                foreach (Match m in Regex.Matches(queue.Dequeue(), @"\bCS\.(\w+)|(?<!\.)\b([A-Z]\w+)\b"))
                {
                    bool member = m.Groups[1].Success;
                    string name = member ? m.Groups[1].Value : m.Groups[2].Value;
                    if (!Helpers.TryGetValue(name, out var h) || h.IsType == member) { if (member && !missing.Contains(name)) missing.Add(name); continue; }
                    if (found.Contains(h)) continue;
                    found.Add(h);
                    queue.Enqueue(Regex.Replace(h.Code, @"//[^\n]*", ""));
                }
            return found;
        }

        // ---- finding the entry for something in the C# --------------------------------------------------

        public Entry Syntax(string name) => Entries.TryGetValue("syntax " + name, out var l) ? l[0] : null;

        public static string FullName(ITypeSymbol t)
        {
            t = t.OriginalDefinition;
            string n = t.Name;
            for (var o = t.ContainingType; o != null; o = o.ContainingType) n = o.Name + "." + n;
            var ns = t.ContainingNamespace;
            return ns == null || ns.IsGlobalNamespace ? n : ns.ToDisplayString() + "." + n;
        }

        public Entry Type(ITypeSymbol t) => Entries.TryGetValue("type " + FullName(t), out var l) ? l[0] : null;

        /// <summary>A whole area of .NET that has no Swift equivalent, such as WPF.</summary>
        public Entry Area(ITypeSymbol t)
        {
            for (string n = FullName(t); ; n = n.Substring(0, n.LastIndexOf('.')))
            {
                if (Entries.TryGetValue("area " + n, out var l)) return l[0];
                if (!n.Contains('.')) return null;
            }
        }

        public Entry Member(ISymbol s, string kind = "member")
        {
            s = s.OriginalDefinition;
            var ps = s is IMethodSymbol m ? m.Parameters.Select(ParamName).ToArray() : s is IPropertySymbol p ? p.Parameters.Select(ParamName).ToArray() : new string[0];
            var types = new List<INamedTypeSymbol>();
            for (var t = s.ContainingType; t != null; t = t.BaseType) { types.Add(t); if (s.IsStatic) break; }
            if (kind != "new" && !s.IsStatic) types.AddRange(s.ContainingType.AllInterfaces);
            string name = kind == "new" ? "" : "." + (s is IPropertySymbol { IsIndexer: true } ? "Item" : s.Name);
            foreach (var t in types)
            {
                if (Entries.TryGetValue(kind + " " + FullName(t) + name, out var list))
                {
                    var hit = list.Where(e => e.Params != null && e.Params.Length == ps.Length && e.Params.Zip(ps, (a, b) => a == "_" || a == b).All(x => x))
                        .OrderBy(e => e.Params.Count(x => x == "_")).FirstOrDefault() ?? list.FirstOrDefault(e => e.Params == null);
                    if (hit != null) return hit;
                }
                if (kind == "new") break;
            }
            return null;
        }

        static readonly SymbolDisplayFormat shortName = new(miscellaneousOptions: SymbolDisplayMiscellaneousOptions.UseSpecialTypes);
        public static string ParamName(IParameterSymbol p)
        {
            var t = p.Type;
            if (t is INamedTypeSymbol { OriginalDefinition.SpecialType: SpecialType.System_Nullable_T } n) t = n.TypeArguments[0];
            if (p.IsParams && t is INamedTypeSymbol { Name: "ReadOnlySpan" } span) return span.TypeArguments[0].ToDisplayString(shortName) + "[]";
            return t.ToDisplayString(shortName).Replace("?", "");
        }

        /// <summary>The closest known names, for "did you mean" hints.</summary>
        public IEnumerable<string> Similar(string key) => All.Where(e => e.Key.StartsWith(key + ".") && e.Swift != null).Select(e => e.Form).Distinct().Take(6);
    }
}
