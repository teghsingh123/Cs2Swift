using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using Microsoft.CodeAnalysis;
using Reach = Microsoft.CodeAnalysis.Accessibility;
using Microsoft.CodeAnalysis.CSharp;

namespace Cs2Swift
{
    /// <summary>
    /// Checks the database: looks up the .NET member that every entry is for, makes a C# call for it and converts that.
    /// The Swift cannot be compiled here. With a file name it is written there, so that a Mac can compile it.
    /// </summary>
    static class SelfTest
    {
        static readonly SymbolDisplayFormat full = SymbolDisplayFormat.FullyQualifiedFormat.WithMiscellaneousOptions(SymbolDisplayMiscellaneousOptions.UseSpecialTypes);

        /// <summary>Every type with this name: KeyValuePair and KeyValuePair&lt;K, V&gt; are different types.</summary>
        static List<INamedTypeSymbol> FindTypes(CSharpCompilation c, string name)
        {
            var found = new List<INamedTypeSymbol>();
            for (int i = 0; i <= 4; i++)
            {
                string n = name + (i == 0 ? "" : "`" + i);
                if (c.GetTypeByMetadataName(n) is { } t) found.Add(t);
                if (c.GetTypeByMetadataName(Regex.Replace(name, @"\.(\w+)$", (i == 0 ? "" : "`" + i) + "+$1")) is { } inner) found.Add(inner);
            }
            return found;
        }

        static IEnumerable<ISymbol> Members(INamedTypeSymbol t, string name)
        {
            for (var b = t; b != null; b = b.BaseType) foreach (var m in b.GetMembers(name)) yield return m;
            foreach (var i in t.AllInterfaces) foreach (var m in i.GetMembers(name)) yield return m;
        }

        /// <summary>Types with every T filled in with string; int where the code needs a number or struct.</summary>
        static ITypeSymbol Fill(CSharpCompilation c, ITypeSymbol t)
        {
            if (t is ITypeParameterSymbol p) return p.Name is "TKey" or "TResult" ? c.GetSpecialType(SpecialType.System_Int32) : p.HasValueTypeConstraint || p.Name == "TEnum" ? c.GetTypeByMetadataName("System.DayOfWeek") : c.GetSpecialType(SpecialType.System_String);
            if (t.SpecialType == SpecialType.System_Collections_IEnumerable) return c.CreateArrayTypeSymbol(c.GetSpecialType(SpecialType.System_Object));
            if (t.SpecialType == SpecialType.System_Array) return c.CreateArrayTypeSymbol(c.GetSpecialType(SpecialType.System_String));
            if (t.Name is "IEqualityComparer" or "IComparer") return c.GetTypeByMetadataName("System.StringComparer");
            if (t.SpecialType == SpecialType.System_Enum) return c.GetTypeByMetadataName("System.DayOfWeek");
            if (t is IArrayTypeSymbol a) return c.CreateArrayTypeSymbol(Fill(c, a.ElementType), a.Rank);
            if (t is INamedTypeSymbol { ContainingType.IsGenericType: true } inner) return ((INamedTypeSymbol)Fill(c, inner.ContainingType)).GetTypeMembers(inner.Name)[0];
            if (t is INamedTypeSymbol n && n.IsGenericType) return n.OriginalDefinition.Construct(n.TypeArguments.Select(x => Fill(c, x)).ToArray());
            return t;
        }

        static bool Used(Entry e, ISymbol s, IParameterSymbol p) => e.Swift == null || p.RefKind != RefKind.None || s is IMethodSymbol { IsExtensionMethod: true } && p.Ordinal == 0 || e.Swift.Contains("{*}") || Regex.IsMatch(e.Swift, @"\{&?" + (p.Ordinal - (s is IMethodSymbol { IsExtensionMethod: true } ? 1 : 0)) + @"\D");

        public static int Run(Database db, string output)
        {
            var c = Converter.Compile(new[] { CSharpSyntaxTree.ParseText("using System;", Converter.Parsing) }, db.Stubs);
            int bad = 0, calls = 0;
            void Problem(Entry e, string m) { bad++; Console.WriteLine("PROBLEM  " + e.File + " line " + e.Line + " [" + e.Form + "]: " + m); }

            var sb = new StringBuilder("using System; using System.Collections.Generic;\nusing System.Linq;\nstatic class Calls\n{\n");
            var lineOf = new Dictionary<int, Entry>();
            int line = 5;
            void Call(Entry e, string ps, string body, bool isAsync) { calls++; lineOf[line++] = e; sb.Append("    public static " + (isAsync ? "async System.Threading.Tasks.Task" : "void") + " Call" + calls + "(" + ps + ") { " + body + " }\n"); }

            foreach (var e in db.All.OrderBy(e => e.File).ThenBy(e => e.Line))
            {
                if (e.Kind is "syntax") { if (e.Swift == null && e.Notes.Count == 0 && e.Unsupported == null) Problem(e, "says nothing"); continue; }
                if (e.Kind == "area") continue;
                string typeName = e.Kind is "type" or "new" ? e.Key : e.Key.Substring(0, e.Key.LastIndexOf('.')), member = e.Key.Substring(e.Key.LastIndexOf('.') + 1);
                var types = FindTypes(c, typeName);
                var t = e.Kind == "type" ? types.OrderBy(x => x.IsStatic).FirstOrDefault() : types.FirstOrDefault(x => e.Kind == "new" ? !x.IsStatic && x.InstanceConstructors.Any(k => e.Params == null || k.Parameters.Length == e.Params.Length) : Members(x, member == "Item" ? "this[]" : member).Any()) ?? types.FirstOrDefault();
                if (t == null) { Problem(e, "there is no .NET type " + typeName); continue; }
                if (e.Swift == null && e.Unsupported == null && e.Set == null) { Problem(e, "has no 'swift:' and no 'unsupported:'"); continue; }
                var made = t.SpecialType is SpecialType.System_Enum ? t : Fill(c, t) as INamedTypeSymbol ?? t;
                // Types that are never used as such: something that has the same member.
                string me = typeName switch { "System.Array" => "string[]", "System.Enum" => "System.DayOfWeek", "System.Reflection.MemberInfo" => "System.Type", "System.Net.Http.HttpMessageInvoker" => "System.Net.Http.HttpClient", _ => made.ToDisplayString(full) };
                if (e.Kind == "type") { if (e.Unsupported == null && !t.IsStatic) Call(e, made.ToDisplayString(full) + " a", "", false); continue; }
                var all = (e.Kind == "new" ? made.InstanceConstructors.Cast<ISymbol>() : Members(made, member == "Item" ? "this[]" : member)).Where(s => s.DeclaredAccessibility == Reach.Public || s.ContainingType.TypeKind == TypeKind.Interface || s.DeclaredAccessibility is Reach.Protected or Reach.ProtectedOrInternal).ToList();
                string[] Names(ISymbol s) => (s.OriginalDefinition is IMethodSymbol m ? m.Parameters.Skip(m.IsExtensionMethod && e.Key.StartsWith("System.Linq") ? 1 : 0) : s.OriginalDefinition is IPropertySymbol p ? p.Parameters : Enumerable.Empty<IParameterSymbol>()).Select(Database.ParamName).ToArray();
                string[] AllNames(ISymbol s) => s.OriginalDefinition is IMethodSymbol m ? (m.IsExtensionMethod ? m.Parameters.Skip(1) : m.Parameters).Select(Database.ParamName).ToArray() : Names(s);
                var fit = all.Where(s => e.Params == null || Fits(e.Params, AllNames(s))).ToList();
                if (fit.Count == 0) { Problem(e, "there is no such member" + (all.Count > 0 ? ". There is: " + string.Join("; ", all.Select(s => "(" + string.Join(", ", AllNames(s)) + ")").Distinct().Take(8)) : "")); continue; }
                if (e.Unsupported != null) continue;
                // An entry for any overload is tried with the shortest one that has no entry of its own.
                var pick = fit.Where(s => s is not IMethodSymbol m || !m.Parameters.Any(p => p.Type is IPointerTypeSymbol || p.Type.IsRefLikeType)).Where(s => e.Params != null || db.Member(s is IMethodSymbol { IsExtensionMethod: true } x ? x : s, e.Kind) == e).OrderBy(s => AllNames(s).Length).FirstOrDefault();
                if (pick == null || pick.DeclaredAccessibility is Reach.Protected || pick.IsStatic && pick.Name.StartsWith("op_")) continue;

                string self = pick.IsStatic ? made.ToDisplayString(full) : "me";
                var ps = new List<string>(); if (!pick.IsStatic && e.Kind != "new") ps.Add(me + " me");
                string Args(IEnumerable<IParameterSymbol> list, out bool ok)
                {
                    ok = true; var names = new List<string>(); int i = 0;
                    foreach (var p in list)
                    {
                        if (p.Type.IsRefLikeType || p.Type is IPointerTypeSymbol) { ok = false; return ""; }
                        string n = "a" + i++;
                        // What the Swift form does not use needs no Swift type.
                        if (!Used(e, pick, p)) { names.Add("default(" + Fill(c, p.Type).ToDisplayString(full) + ")"); continue; }
                        names.Add((p.RefKind == RefKind.Out ? "out var " : p.RefKind == RefKind.Ref ? "ref " : "") + n);
                        if (p.RefKind != RefKind.Out) ps.Add((e.Has("codable") && p.Type.SpecialType == SpecialType.System_Object ? "string" : Fill(c, p.Type).ToDisplayString(full)) + " " + n);
                    }
                    return string.Join(", ", names);
                }
                bool good;
                switch (pick)
                {
                    case IEventSymbol ev: ps.Add(ev.Type.ToDisplayString(full) + " h"); Call(e, string.Join(", ", ps), self + "." + ev.Name + " += h;", false); break;
                    case IPropertySymbol { IsIndexer: true } p:
                    {
                        string a = Args(p.Parameters, out good);
                        if (!good) break;
                        if (e.Swift != null) Call(e, string.Join(", ", ps), "var r = me[" + a + "];", false);
                        if (e.Set != null && p.SetMethod != null) { ps.Add(p.Type.ToDisplayString(full) + " v"); Call(e, string.Join(", ", ps), "me[" + a + "] = v;", false); }
                        break;
                    }
                    case IPropertySymbol or IFieldSymbol:
                    {
                        if (e.Swift != null) Call(e, string.Join(", ", ps), (e.Has("untyped") ? "object r = " : "var r = ") + self + "." + pick.Name + ";", false);
                        if (e.Set != null)
                        {
                            string type = (pick is IPropertySymbol p ? p.Type : ((IFieldSymbol)pick).Type).ToDisplayString(full);
                            bool used = e.Set == "yes" || e.Set.Contains("{value");
                            if (used) ps.Add(type + " v");
                            Call(e, string.Join(", ", ps), self + "." + pick.Name + " = " + (used ? "v" : "default(" + type + ")") + ";", false);
                        }
                        break;
                    }
                    case IMethodSymbol { MethodKind: MethodKind.Constructor } m0:
                    {
                        // A StringComparer needs string keys: new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
                        var m = m0;
                        var kind = made;
                        if (m0.Parameters.Any(x => x.Type.Name is "IEqualityComparer" or "IComparer") && made.IsGenericType)
                        {
                            kind = made.OriginalDefinition.Construct(made.TypeArguments.Select(_ => (ITypeSymbol)c.GetSpecialType(SpecialType.System_String)).ToArray());
                            m = kind.InstanceConstructors.First(k => k.OriginalDefinition.Equals(m0.OriginalDefinition, SymbolEqualityComparer.Default));
                        }
                        string a = Args(m.Parameters, out good); if (good) Call(e, string.Join(", ", ps), "var r = new " + kind.ToDisplayString(full) + "(" + a + ");", false); break; }
                    case IMethodSymbol m:
                    {
                        if (m.IsGenericMethod) m = m.Construct(m.TypeParameters.Select(p => m.Parameters.Any(x => x.Type.Name == "IComparer") ? c.GetSpecialType(SpecialType.System_String) : Fill(c, p)).ToArray());
                        string a = Args(m.Parameters, out good);
                        if (!good) break;
                        bool task = m.ReturnType.Name is "Task" or "ValueTask" && e.Has("async");
                        bool isVoid = m.ReturnsVoid || task && ((INamedTypeSymbol)m.ReturnType).TypeArguments.Length == 0;
                        string name = m.Name + (m.IsGenericMethod ? "<" + string.Join(", ", m.TypeArguments.Select(x => x.ToDisplayString(full))) + ">" : "");
                        string call = m.IsExtensionMethod && m.Parameters.Length > 0 ? "a0." + name + "(" + string.Join(", ", a.Split(", ").Skip(1)) + ")" : self + "." + name + "(" + a + ")";
                        Call(e, string.Join(", ", ps), (isVoid || e.Has("exits") ? "" : e.Has("untyped") ? "object r = " : "var r = ") + (task ? "await " : "") + call + ";", task);
                        break;
                    }
                }
            }
            sb.Append("}\n");
            string cs = sb.ToString();
            var wrong = Converter.Compile(new[] { CSharpSyntaxTree.ParseText(cs, Converter.Parsing) }, db.Stubs).GetDiagnostics().Where(d => d.Severity == DiagnosticSeverity.Error).ToList();
            foreach (var d in wrong.Take(20)) { bad++; int n = d.Location.GetLineSpan().StartLinePosition.Line + 1; Console.WriteLine("PROBLEM  the test call does not compile: " + d.GetMessage() + "\n         " + cs.Split('\n')[n - 1].Trim()); }
            var r = Converter.Convert_(db, cs, "the self test");
            foreach (var p in r.Missing) { bad++; Console.WriteLine("PROBLEM  " + (lineOf.TryGetValue(p.Line, out var e) ? e.File + " line " + e.Line + " [" + e.Form + "]: " : "") + p.Name + ": " + p.Message + "\n         " + p.Text); }
            if (r.Code != null)
            {
                string swift = Converter.StripText(r.Code);
                foreach (var pair in new[] { "()", "[]", "{}" }) if (swift.Count(x => x == pair[0]) != swift.Count(x => x == pair[1])) { bad++; Console.WriteLine("PROBLEM  the Swift does not have as many " + pair[0] + " as " + pair[1]); }
                foreach (Match m in Regex.Matches(swift, @"\{(this|value|&?\w\d?)[|?:]?[^{}\n]*\}")) if (Regex.IsMatch(m.Value, @"^\{(&?this|value|[TCR]\d?|\d)\}$")) { bad++; Console.WriteLine("PROBLEM  not filled in: " + m.Value); }
                if (output != null) File.WriteAllText(output, r.Code, new UTF8Encoding(false));
            }
            Console.WriteLine(bad == 0 ? "The database is fine: " + db.All.Count() + " entries, " + calls + " different uses converted. (Swift cannot be compiled on Windows.)" : bad + " problems.");
            return bad == 0 ? 0 : 1;
        }

        static bool Fits(string[] want, string[] have) => want.Length == have.Length && want.Zip(have, (a, b) => a == "_" || a == b).All(x => x);
    }
}
