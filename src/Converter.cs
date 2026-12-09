using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;

namespace Cs2Swift
{
    /// <summary>Converts C# to Swift from the syntax tree, with the types that Roslyn works out for every expression.</summary>
    public partial class Converter
    {
        readonly Database db;
        readonly Result result = new();
        CSharpCompilation compilation;
        List<SyntaxTree> trees;
        readonly Dictionary<SyntaxTree, string> fileOf = new();
        readonly Dictionary<SyntaxTree, SemanticModel> models = new();

        Converter(Database db) { this.db = db; }

        static readonly Lazy<List<MetadataReference>> references = new(() =>
            ((string)AppContext.GetData("TRUSTED_PLATFORM_ASSEMBLIES")).Split(';').Where(f => f.EndsWith(".dll", StringComparison.OrdinalIgnoreCase))
                .Where(f => !Path.GetFileName(f).StartsWith("Microsoft.CodeAnalysis") && !Regex.IsMatch(Path.GetFileName(f), "(?i)^cs2swift"))
                .Select(f => (MetadataReference)MetadataReference.CreateFromFile(f)).ToList());

        public static readonly CSharpParseOptions Parsing = new(LanguageVersion.CSharp13, DocumentationMode.Parse);

        const string implicitUsings = "global using System; global using System.Collections.Generic; global using System.IO; global using System.Linq; global using System.Net.Http; global using System.Threading.Tasks;";

        public static CSharpCompilation Compile(IEnumerable<SyntaxTree> trees, string stubs)
        {
            var all = trees.ToList();
            // Newer projects leave out the common "using" lines.
            if (!all.Any(t => t.GetCompilationUnitRoot().Usings.Any(u => u.Name?.ToString() == "System"))) all.Add(CSharpSyntaxTree.ParseText(implicitUsings, Parsing));
            if (stubs != "") all.Add(CSharpSyntaxTree.ParseText(stubs, Parsing));
            bool program = all.Any(t => t.GetCompilationUnitRoot().Members.OfType<GlobalStatementSyntax>().Any());
            return CSharpCompilation.Create("Converted", all, references.Value, new CSharpCompilationOptions(program ? OutputKind.ConsoleApplication : OutputKind.DynamicallyLinkedLibrary, allowUnsafe: true));
        }

        /// <param name="path">The file the text is in, to find the other files it needs; null for pasted text.</param>
        public static Result Convert_(Database db, string text, string name, string path = null)
        {
            var c = new Converter(db);
            c.trees = Includes.Find(text, path, c.fileOf, c.result.Merged);
            return c.Run(name);
        }

        Result Run(string name)
        {
            foreach (var t in trees)
                foreach (var d in t.GetDiagnostics().Where(d => d.Severity == DiagnosticSeverity.Error))
                    result.Problems.Add(new Problem { Kind = "parse", Name = d.Id, File = fileOf[t], Line = d.Location.GetLineSpan().StartLinePosition.Line + 1, Message = d.GetMessage(System.Globalization.CultureInfo.InvariantCulture), Text = t.GetText().Lines[d.Location.GetLineSpan().StartLinePosition.Line].ToString().Trim() });
            if (result.Problems.Count > 0) return result;
            compilation = Compile(trees, db.Stubs);
            foreach (var t in trees) models[t] = compilation.GetSemanticModel(t);
            FindRoots();

            // Each pass uses what the previous one found out: what can be nil, what changes, what can fail.
            string code = null;
            for (pass = 0; pass < 25; pass++)
            {
                changed = false;
                code = Generate();
                if (!changed) break;
            }
            result.Code = Finish(code, name);
            result.Problems = result.Problems.OrderBy(p => p.File ?? "").ThenBy(p => p.Line).ToList();
            return result;
        }

        // ---- what is known about each variable, member and type ------------------------------------------

        class Info { public bool Null, Mutated, Reassigned, Throws, Mutating, Codable, Hashable; public string Name; }
        readonly Dictionary<ISymbol, Info> infos = new(SymbolEqualityComparer.Default);
        readonly Dictionary<ISymbol, ISymbol> roots = new(SymbolEqualityComparer.Default);
        bool changed, delegatesThrow;
        int pass;

        /// <summary>An overridden member and the member it overrides must agree, so they share one Info.</summary>
        void FindRoots()
        {
            sourceTypes = SourceTypes().ToList();
            foreach (var t in sourceTypes)
                foreach (var i in t.AllInterfaces.Where(IsSource))
                    foreach (var m in i.GetMembers())
                    {
                        var impl = t.FindImplementationForInterfaceMember(m);
                        if (impl != null && IsSource(impl)) roots.TryAdd(impl.OriginalDefinition, m.OriginalDefinition);
                    }
        }

        List<INamedTypeSymbol> sourceTypes;
        IEnumerable<INamedTypeSymbol> SourceTypes() => trees.SelectMany(t => t.GetRoot().DescendantNodes().Where(n => n is BaseTypeDeclarationSyntax or DelegateDeclarationSyntax).Select(n => (INamedTypeSymbol)models[t].GetDeclaredSymbol(n))).Distinct<INamedTypeSymbol>(SymbolEqualityComparer.Default);

        bool IsSource(ISymbol s) => s != null && s.OriginalDefinition.DeclaringSyntaxReferences.Any(r => models.ContainsKey(r.SyntaxTree));

        ISymbol Root(ISymbol s)
        {
            if (s is IMethodSymbol { ReducedFrom: not null } r) s = r.ReducedFrom;
            s = s.OriginalDefinition;
            if (s is IParameterSymbol p && p.ContainingSymbol is IMethodSymbol m)
            {
                var rm = Root(m) as IMethodSymbol;
                return rm != null && !SymbolEqualityComparer.Default.Equals(rm, m) && p.Ordinal < rm.Parameters.Length ? rm.Parameters[p.Ordinal] : s;
            }
            for (int i = 0; i < 20; i++)
            {
                ISymbol up = s is IMethodSymbol { OverriddenMethod: not null } a ? a.OverriddenMethod : s is IPropertySymbol { OverriddenProperty: not null } b ? b.OverriddenProperty : roots.GetValueOrDefault(s);
                if (up == null || !IsSource(up)) return s;
                s = up.OriginalDefinition;
            }
            return s;
        }

        Info Of(ISymbol s)
        {
            s = Root(s);
            if (!infos.TryGetValue(s, out var i)) infos[s] = i = new Info();
            return i;
        }

        void MarkNull(ISymbol s) { if (s != null && IsSource(s) && !Of(s).Null && !(TypeOf(s)?.IsValueType ?? false)) { Of(s).Null = true; changed = true; } }
        void MarkMutated(ISymbol s) { if (s != null && IsSource(s) && !Of(s).Mutated) { Of(s).Mutated = true; changed = true; } }
        void MarkReassigned(ISymbol s) { if (s != null && IsSource(s) && !Of(s).Reassigned) { Of(s).Reassigned = true; changed = true; } }
        void MarkHashable(ITypeSymbol t)
        {
            if (t is ITypeParameterSymbol) { if (IsSource(t) && !Of(t).Hashable) { Of(t).Hashable = true; changed = true; } return; }
            if (t == null || t.TypeKind is TypeKind.Enum or TypeKind.Interface) return;
            if (t is INamedTypeSymbol n && IsSource(n))
            {
                while (n.BaseType != null && IsSource(n.BaseType)) n = n.BaseType;
                if (!Of(n).Hashable) { Of(n).Hashable = true; changed = true; }
                if (n.TypeKind == TypeKind.Struct || n.IsRecord) foreach (var f in n.GetMembers().OfType<IFieldSymbol>().Where(f => !f.IsStatic)) MarkHashable(f.Type);
            }
            else foreach (var a in Arguments(t)) MarkHashable(a);
        }
        void MarkCodable(ITypeSymbol t)
        {
            if (t.SpecialType == SpecialType.System_Object) { Issue("syntax", "JSON of object", at, "Swift must know the type of what it turns into JSON.", "Use a class, string, number or bool instead of object."); return; }
            if (t is INamedTypeSymbol n && IsSource(n))
            {
                if (Of(n).Codable) return;
                Of(n).Codable = true; changed = true;
                foreach (var p in n.GetMembers().OfType<IPropertySymbol>().Where(p => !p.IsStatic)) MarkCodable(p.Type);
            }
            else foreach (var a in Arguments(t)) MarkCodable(a);
        }
        static IEnumerable<ITypeSymbol> Arguments(ITypeSymbol t) => t is IArrayTypeSymbol a ? new[] { a.ElementType } : t is INamedTypeSymbol n ? n.TypeArguments : Enumerable.Empty<ITypeSymbol>();

        static ITypeSymbol TypeOf(ISymbol s) => s switch { ILocalSymbol l => l.Type, IParameterSymbol p => p.Type, IFieldSymbol f => f.Type, IPropertySymbol p => p.Type, IMethodSymbol m => TaskResult(m.ReturnType, out var r) ? r : m.ReturnType, IEventSymbol e => e.Type, _ => null };

        /// <summary>Is this an optional in the Swift?</summary>
        bool IsOpt(ISymbol s)
        {
            var t = TypeOf(s);
            if (t == null || t.SpecialType == SpecialType.System_Void) return false;
            if (IsNullableValue(t)) return true;
            if (t.IsValueType) return false;
            if (s is IParameterSymbol { IsParams: true }) return false;
            if (s is IParameterSymbol && t.SpecialType == SpecialType.System_Object) return !plain.Contains(s);
            bool inferred = s is ILocalSymbol l && l.DeclaringSyntaxReferences.Select(r => r.GetSyntax()).Any(n => n.Parent is VariableDeclarationSyntax { Type.IsVar: true } or DeclarationExpressionSyntax { Type.IsVar: true } || n is ForEachStatementSyntax { Type.IsVar: true });
            if (t.NullableAnnotation == NullableAnnotation.Annotated && !inferred) return true;
            if (s is IParameterSymbol { RefKind: RefKind.Out }) return HasNoDefault(t);
            return Of(s).Null;
        }
        /// <summary>Parameters of closures for library functions, which are never null.</summary>
        readonly HashSet<ISymbol> plain = new(SymbolEqualityComparer.Default);
        bool HasNoDefault(ITypeSymbol t) => DefaultValue(t) == null;

        static bool IsNullableValue(ITypeSymbol t) => t is INamedTypeSymbol { OriginalDefinition.SpecialType: SpecialType.System_Nullable_T };
        static ITypeSymbol NotNull(ITypeSymbol t) => IsNullableValue(t) ? ((INamedTypeSymbol)t).TypeArguments[0] : t;

        /// <summary>For Task, Task&lt;T&gt; and ValueTask: the type inside; void (null) for a plain Task.</summary>
        static bool TaskResult(ITypeSymbol t, out ITypeSymbol inner)
        {
            inner = null;
            if (t is not INamedTypeSymbol { Name: "Task" or "ValueTask" } n || n.ContainingNamespace.ToDisplayString() != "System.Threading.Tasks") return false;
            inner = n.TypeArguments.FirstOrDefault();
            return true;
        }

        // ---- names ----------------------------------------------------------------------------------------

        static readonly HashSet<string> keywords = new("associatedtype class deinit enum extension fileprivate func import init inout internal let open operator private precedencegroup protocol public rethrows static struct subscript typealias var break case catch continue default defer do else fallthrough for guard if in repeat return throw switch where while Any as await catch false is nil self Self super throws true try".Split(' '));
        static readonly HashSet<string> functions = new("print pow sqrt floor ceil sin cos tan asin acos atan atan2 exp log log10 zip stride type min max abs round readLine fatalError".Split(' '));
        static readonly HashSet<string> systemTypes = new(("String Int Double Float Bool Character Array Dictionary Set Optional Any Error Result Data Date URL UUID Task Thread Timer Decimal Range Sequence Collection Hashable Equatable Comparable Codable Encoder Decoder View Text Button State Binding App Scene List Form Image Color Font Label Menu Picker Toggle Slider Group Section Calendar Locale Notification Operation Process Bundle Scanner Stream Unicode UInt8 Int32 Void Type Never Mirror Swift Foundation SwiftUI").Split(' '));

        static string Ident(string name) { name = name.TrimStart('@'); return name == "self" ? "self_" : keywords.Contains(name) ? "`" + name + "`" : name; }

        /// <summary>Name -> name, URLPath -> urlPath, MAX_SIZE stays.</summary>
        static string Camel(string n)
        {
            if (n.Length == 0 || !char.IsUpper(n[0]) || n.Contains('_') && n.ToUpperInvariant() == n) return n;
            int i = 1;
            while (i < n.Length && char.IsUpper(n[i]) && (i + 1 == n.Length || !char.IsLower(n[i + 1]))) i++;
            return n.Substring(0, i).ToLowerInvariant() + n.Substring(i);
        }

        readonly Dictionary<ISymbol, Dictionary<string, string>> memberNames = new(SymbolEqualityComparer.Default);
        readonly Dictionary<ISymbol, string> typeNames = new(SymbolEqualityComparer.Default);
        readonly HashSet<string> usedTypeNames = new();

        static bool IsToString(ISymbol s) => s is IMethodSymbol { Name: "ToString", Parameters.Length: 0, IsStatic: false };
        static string PlainName(ISymbol s) => s.Name.Substring(s.Name.LastIndexOf('.') + 1);

        string MemberName(ISymbol s)
        {
            s = Root(s);
            if (s is IFieldSymbol { IsImplicitlyDeclared: true, AssociatedSymbol: not null } f) s = f.AssociatedSymbol;
            if (s is not IFieldSymbol and not IPropertySymbol and not IMethodSymbol and not IEventSymbol || s.ContainingType == null) return Ident(s.Name);
            return Ident(Names(s.ContainingType.OriginalDefinition).GetValueOrDefault(PlainName(s)) ?? Camel(PlainName(s)));
        }

        bool Mentions(string text) => compilation.SyntaxTrees.Any(x => x.ToString().Contains(text, StringComparison.Ordinal));

        Dictionary<string, string> Names(INamedTypeSymbol t)
        {
            if (memberNames.TryGetValue(t, out var map)) return map;
            memberNames[t] = map = new();
            // Inside a class with its own print, Swift would take that one instead of the global function.
            var used = new HashSet<string> { "print", "readLine" };
            if (Mentions("GetType")) used.Add("type");
            if (Mentions("Math.")) used.UnionWith(functions);
            if (t.BaseType != null && IsSource(t.BaseType)) foreach (var n in Names(t.BaseType.OriginalDefinition)) { used.Add(n.Value); }
            else if (t.BaseType != null) used.UnionWith(HelperMembers(db.Type(t.BaseType)?.Swift));
            var members = t.GetMembers().Where(m => !m.IsImplicitlyDeclared && m is IFieldSymbol or IPropertySymbol or IEventSymbol or IMethodSymbol { MethodKind: MethodKind.Ordinary or MethodKind.ExplicitInterfaceImplementation }).ToList();
            if (members.Any(IsToString) || t.IsRecord) { map["ToString"] = "description"; used.Add("description"); }
            // Members that belong to a base class or an interface keep the name they have there.
            foreach (var m in members.Where(m => !SymbolEqualityComparer.Default.Equals(Root(m), m.OriginalDefinition))) { string n = MemberName(m).Trim('`'); map[PlainName(m)] = n; used.Add(n); }
            // Name and name are different things in C#. The public-looking one keeps the plain name.
            foreach (var m in members.OrderBy(m => char.IsUpper(PlainName(m)[0]) ? 0 : 1))
            {
                string cs = PlainName(m);
                if (map.ContainsKey(cs)) continue;
                string n = t.TypeKind == TypeKind.Enum ? Camel(cs) : OverrideName(m) ?? Camel(cs);
                if (used.Contains(n) && OverrideName(m) == null) n = "_" + n;
                while (used.Contains(n) && OverrideName(m) == null) n += "_";
                map[cs] = n; used.Add(n);
            }
            return map;
        }

        /// <summary>The Swift name for a method that overrides one of a library class, such as Form.OnLoad.</summary>
        string OverrideName(ISymbol m)
        {
            var b = m is IMethodSymbol { OverriddenMethod: not null } x ? x.OverriddenMethod : null;
            if (b == null || IsSource(b)) return null;
            var e = db.Member(b);
            var n = e?.Swift == null ? Match.Empty : Regex.Match(e.Swift, @"^\{this\}\.(\w+)\(");
            return n.Success ? n.Groups[1].Value : null;
        }

        IEnumerable<string> HelperMembers(string type)
        {
            while (type != null && db.Helpers.TryGetValue(type, out var h))
            {
                foreach (Match m in Regex.Matches(h.Code, @"(?m)^    (?:@\w+ )?(?:\w+ )*(?:var|let|func)\s+(\w+)")) yield return m.Groups[1].Value;
                var up = Regex.Match(h.Code, @"class " + type + @"\s*:\s*(\w+)");
                type = up.Success ? up.Groups[1].Value : null;
            }
        }

        string NameOfType(INamedTypeSymbol t)
        {
            t = t.OriginalDefinition;
            if (typeNames.TryGetValue(t, out var n)) return n;
            bool lifted = t.ContainingType != null && t.TypeKind == TypeKind.Interface;   // Swift has no nested protocols
            if (t.ContainingType != null && !lifted) n = Ident(t.Name == "Type" ? "Type_" : t.Name);
            else
            {
                n = t.Name;
                while (systemTypes.Contains(n) || db.Helpers.ContainsKey(n) || usedTypeNames.Contains(n)) n += "_";
                usedTypeNames.Add(n);
            }
            return typeNames[t] = n;
        }

        // ---- types ----------------------------------------------------------------------------------------

        static readonly Dictionary<SpecialType, string> numbers = new()
        {
            [SpecialType.System_Int32] = "Int", [SpecialType.System_Int64] = "Int", [SpecialType.System_Int16] = "Int16", [SpecialType.System_Byte] = "UInt8", [SpecialType.System_SByte] = "Int8",
            [SpecialType.System_UInt16] = "UInt16", [SpecialType.System_UInt32] = "UInt32", [SpecialType.System_UInt64] = "UInt64", [SpecialType.System_Double] = "Double", [SpecialType.System_Single] = "Float", [SpecialType.System_Decimal] = "Decimal"
        };

        string TypeName(ITypeSymbol t, bool opt = false)
        {
            if (opt && IsNullableValue(t)) opt = false;
            string n = TypeName1(t);
            return !opt ? n : n.Contains("->") || n.StartsWith("any ") ? "(" + n + ")?" : n + "?";
        }

        string Inner(ITypeSymbol t) => TypeName(t, t.NullableAnnotation == NullableAnnotation.Annotated && !t.IsValueType);

        string TypeName1(ITypeSymbol t)
        {
            switch (t)
            {
                case null: return "Void";
                case IArrayTypeSymbol a:
                    if (a.Rank == 1) return "[" + Inner(a.ElementType) + "]";
                    if (a.Rank == 2) { return "CSGrid<" + Inner(a.ElementType) + ">"; }
                    Issue("syntax", "array with " + a.Rank + " dimensions", at, "Only arrays with one or two dimensions are converted.", "Use an array of arrays.");
                    return "Any";
                case ITypeParameterSymbol p: return Ident(p.Name);
                case IPointerTypeSymbol: Unsafe(); return "Any";
                case IDynamicTypeSymbol: Issue(db.Syntax("dynamic"), "dynamic", at); return "Any";
                case IErrorTypeSymbol e: Issue("missing", e.Name == "" ? "?" : e.Name, at, "This type is not part of .NET and is not in the opened files.", "Open the file that contains it, or add it to database\\custom.txt."); return "Any";
            }
            if (t.SpecialType == SpecialType.System_Void) return "Void";
            if (numbers.TryGetValue(t.SpecialType, out var num)) { Use(db.Type(t), t); return num; }
            var n = (INamedTypeSymbol)t;
            if (IsNullableValue(t)) { string x = TypeName1(n.TypeArguments[0]); return x + "?"; }
            if (n.IsTupleType) return "(" + string.Join(", ", n.TupleElements.Select(f => (f.IsExplicitlyNamedTupleElement ? Ident(Camel(f.Name)) + ": " : "") + Inner(f.Type))) + ")";
            if (n.IsAnonymousType) return "(" + string.Join(", ", n.GetMembers().OfType<IPropertySymbol>().Select(p => (n.GetMembers().OfType<IPropertySymbol>().Count() > 1 ? Ident(Camel(p.Name)) + ": " : "") + Inner(p.Type))) + ")";
            if (TaskResult(t, out var inner)) return "Task<" + (inner == null ? "Void" : Inner(inner)) + ", Error>";
            if (IsSource(n))
            {
                if (n.TypeKind == TypeKind.Interface && n.TypeArguments.Length > 0) return "any " + NameOfType(n) + "<" + string.Join(", ", n.TypeArguments.Select(Inner)) + ">";
                for (int i = 0; i < n.TypeArguments.Length; i++) if (Of(n.OriginalDefinition.TypeParameters[i]).Hashable) MarkHashable(n.TypeArguments[i]);
                string own = NameOfType(n) + (n.TypeArguments.Length > 0 ? "<" + string.Join(", ", n.TypeArguments.Select(Inner)) + ">" : "");
                return n.ContainingType != null && n.TypeKind != TypeKind.Interface ? TypeName1(n.ContainingType) + "." + own : own;
            }
            var entry = db.Type(t);
            if (entry != null && entry.Unsupported == null)
            {
                if (entry.Has("hashable")) MarkHashable(n.TypeArguments[0]);
                Use(entry, t);
                return Regex.Replace(entry.Swift, @"\{T(\d)\}", m => AllArguments(n) is var all && int.Parse(m.Groups[1].Value) < all.Count ? Inner(all[int.Parse(m.Groups[1].Value)]) : "Void");
            }
            if (entry == null && n.TypeKind == TypeKind.Delegate)
            {
                var m = n.DelegateInvokeMethod;
                bool task = TaskResult(m.ReturnType, out var r);
                return "(" + string.Join(", ", m.Parameters.Select(p => (p.RefKind != RefKind.None ? "inout " : "") + ParamType(p))) + ")" + (task ? " async throws" : delegatesThrow ? " throws" : "") + " -> " + (task ? r == null ? "Void" : Inner(r) : Inner(m.ReturnType));
            }
            NotConverted(entry ?? db.Area(t), n.Name, t, at);
            return "Any";
        }

        /// <summary>Dictionary&lt;K, V&gt;.KeyCollection has the type arguments of the dictionary.</summary>
        static List<ITypeSymbol> AllArguments(INamedTypeSymbol t) => (t.ContainingType == null ? new() : AllArguments(t.ContainingType)).Concat(t.TypeArguments).ToList();

        /// <summary>Does this C# reference type become something that is copied in Swift ([T], [K: V], Set)?</summary>
        bool Copies(ITypeSymbol t) => t is IArrayTypeSymbol || t != null && !t.IsValueType && t.TypeKind != TypeKind.Error && db.Type(t) is { } e && e.Has("copies");
        bool IsValue(ITypeSymbol t) => t != null && (t.IsValueType || t.SpecialType == SpecialType.System_String || Copies(t) || IsStructRecord(t));
        /// <summary>A record without inheritance cannot change after it is made, so a Swift struct does the same.</summary>
        bool IsStructRecord(ITypeSymbol t) => t is INamedTypeSymbol { IsRecord: true, TypeKind: TypeKind.Class, IsAbstract: false } n && IsSource(n) && n.BaseType.SpecialType == SpecialType.System_Object && !n.GetMembers().OfType<IPropertySymbol>().Any(p => !p.IsStatic && p.SetMethod is { IsInitOnly: false }) && !sourceTypes.Any(x => SymbolEqualityComparer.Default.Equals(x.BaseType?.OriginalDefinition, n.OriginalDefinition));

        /// <summary>The value a C# field starts with; null when Swift has none, so that it must be an optional.</summary>
        string DefaultValue(ITypeSymbol t)
        {
            if (IsNullableValue(t)) return "nil";
            if (t.SpecialType == SpecialType.System_Boolean) return "false";
            if (t.SpecialType == SpecialType.System_Char) return "\"\\0\"";
            if (numbers.ContainsKey(t.SpecialType)) return "0";
            if (t is INamedTypeSymbol n)
            {
                if (n.TypeKind == TypeKind.Enum)
                {
                    if (IsSource(n)) return IsFlags(n) ? "[]" : n.GetMembers().OfType<IFieldSymbol>().FirstOrDefault(f => f.HasConstantValue && Convert.ToInt64(f.ConstantValue) == 0) is { } z ? "." + MemberName(z) : null;
                    return db.Type(t)?.Default;
                }
                if (n.IsTupleType) { var parts = n.TupleElements.Select(f => DefaultValue(f.Type)).ToList(); return parts.Contains(null) ? null : "(" + string.Join(", ", parts) + ")"; }
                if (n.TypeKind == TypeKind.Struct && IsSource(n)) return TypeName(n) + "()";
                if (n.TypeKind == TypeKind.Struct) return db.Type(t)?.Default;
            }
            return null;
        }

        static bool IsFlags(ITypeSymbol t) => t.GetAttributes().Any(a => a.AttributeClass?.Name == "FlagsAttribute");

        // ---- reporting ------------------------------------------------------------------------------------

        SyntaxNode at;
        int LineOf(SyntaxNode n) => n.GetLocation().GetLineSpan().StartLinePosition.Line + 1;
        static string OneLine(string s) { s = Regex.Replace(s, @"\s+", " ").Trim(); return s.Length > 140 ? s.Substring(0, 137) + "..." : s; }

        void Issue(string kind, string name, SyntaxNode where, string message, string instead = null)
        {
            int line = where == null ? 1 : LineOf(where);
            string file = where == null ? null : fileOf.GetValueOrDefault(where.SyntaxTree);
            if (result.Problems.Any(p => p.Kind == kind && p.Name == name && p.Line == line && p.File == file && p.Message == message)) return;
            var problem = new Problem { Kind = kind, Name = name, File = file, Line = line, Message = message, Instead = instead, Text = where == null ? name : OneLine(where.ToString()) };
            result.Problems.Add(problem);
            if (kind != "note") todo.Add(problem);
        }

        void Issue(Entry e, string name, SyntaxNode where) { if (e?.Unsupported != null) Issue("known", name, where, e.Unsupported, e.Instead); else Issue("syntax", name, where, "The converter does not handle this yet."); }
        void Note(string name, SyntaxNode where, string message) => Issue("note", name, where, message);
        void Unsafe() => Issue(db.Syntax("unsafe"), "pointer", at);

        /// <summary>Reports something that has no Swift form: deliberately (the entry says why) or because it was never added.</summary>
        void NotConverted(Entry e, string name, ITypeSymbol type, SyntaxNode where)
        {
            if (e?.Unsupported != null) { Issue("known", name, where, e.Unsupported, e.Instead); return; }
            var known = type == null ? new List<string>() : db.Similar(Database.FullName(type)).ToList();
            Issue("unknown", name, where, "Not in the database yet. It can be added to database\\custom.txt.", known.Count > 0 ? "Known for this type: " + string.Join(", ", known) + "." : null);
        }

        /// <summary>Notes and imports of an entry that is being used.</summary>
        void Use(Entry e, object what)
        {
            if (e == null) return;
            foreach (var i in e.Imports) result.Imports.Add(i);
            string name = e.Kind == "type" || e.Kind == "syntax" ? e.Key.Substring(e.Key.LastIndexOf('.') + 1) : Regex.Replace(e.Form, @"^event ", "");
            if (e.Kind == "type" && e.Notes.Count > 0 && result.Problems.Any(p => p.IsNote && p.Name == name)) return;   // once is enough for a type
            foreach (var n in e.Notes) Note(name, at, n);
        }

        // ---- writing --------------------------------------------------------------------------------------

        StringBuilder w = new();
        int indent;
        void Line(string s)
        {
            // Everything that was reported since the last line gets its mark here, above the line it belongs to.
            if (todo.Count > 0)
            {
                var list = todo.ToList(); todo.Clear();
                foreach (var p in list) Line("// TODO: C# " + p.Place + ": " + OneLine(p.Text) + "\n//       " + p.Message + (p.Instead == null ? "" : " Instead: " + p.Instead));
            }
            foreach (var l in s.Split('\n')) w.Append(l == "" ? "" : new string(' ', indent * 4)).Append(l).Append('\n');
        }
        void Open(string s) { Line(s + " {"); indent++; }
        void Close(string after = "") { indent--; Line("}" + after); }
        /// <summary>What is written while doing this, without the outer indentation.</summary>
        string Capture(Action a)
        {
            var (old, oldIndent) = (w, indent);
            w = new StringBuilder(); indent = 0;
            try { a(); return w.ToString().TrimEnd('\n'); } finally { w = old; indent = oldIndent; }
        }

        string Generate()
        {
            result.Problems.Clear(); result.Imports.Clear(); result.Start = null; result.UsesForms = false;
            w = new StringBuilder(); indent = 0;
            done.Clear(); commented.Clear(); lifted.Clear(); jumps.Clear(); localNames.Clear(); todo.Clear(); pre.Clear(); caught.Clear(); after.Clear(); fn = null;
            var statements = trees.SelectMany(t => t.GetCompilationUnitRoot().Members.OfType<GlobalStatementSyntax>()).ToList();
            foreach (var t in trees)
            {
                var root = t.GetCompilationUnitRoot();
                if (fileOf[t] != null) Line("// ---- " + fileOf[t] + " ----\n");
                Skipped(root);
                foreach (var a in root.AttributeLists) Attribute(a.Attributes);
                if (statements.Count > 0 && statements[0].SyntaxTree == t) TopLevel(statements);
                foreach (var m in root.DescendantNodes(n => n is CompilationUnitSyntax or BaseNamespaceDeclarationSyntax).OfType<MemberDeclarationSyntax>()) TopMember(m);
            }
            while (lifted.Count > 0) TypeDeclaration(lifted.Dequeue());
            if (Ps2Cs) ByName();
            return w.ToString();
        }

        /// <summary>Code that #if switched off is not converted; say so instead of dropping it.</summary>
        void Skipped(SyntaxNode root)
        {
            foreach (var t in root.DescendantTrivia().Where(t => t.IsKind(SyntaxKind.DisabledTextTrivia)))
            {
                int line = t.GetLocation().GetLineSpan().StartLinePosition.Line + 1;
                result.Problems.Add(new Problem { Kind = "syntax", Name = "#if", File = fileOf[root.SyntaxTree], Line = line, Text = OneLine(t.ToString()), Message = "This part is switched off by #if, so it was not converted.", Instead = "Remove the #if lines to convert it." });
                Line("// TODO: C# line " + line + ": switched off by #if, not converted:");
                foreach (var l in t.ToString().TrimEnd().Split('\n')) Line("//   " + l.TrimEnd());
            }
        }

        /// <summary>Swift without the text of its strings and without comments; code inside \( ) stays.</summary>
        public static string StripText(string s)
        {
            var sb = new StringBuilder();
            void Code(ref int i, bool nested)
            {
                int depth = 0;
                while (i < s.Length)
                {
                    char c = s[i];
                    if (c == '/' && i + 1 < s.Length && s[i + 1] == '/') { while (i < s.Length && s[i] != '\n') i++; continue; }
                    if (c == '"')
                    {
                        sb.Append('"'); i++;
                        while (i < s.Length && s[i] != '"')
                        {
                            if (s[i] == '\\' && i + 1 < s.Length && s[i + 1] == '(') { i += 2; sb.Append('('); Code(ref i, true); sb.Append(')'); }
                            else i += s[i] == '\\' ? 2 : 1;
                        }
                        sb.Append('"'); i++;
                        continue;
                    }
                    if (nested && c == '(') depth++;
                    if (nested && c == ')' && depth-- == 0) { i++; return; }
                    sb.Append(c); i++;
                }
            }
            int at = 0;
            Code(ref at, false);
            return sb.ToString();
        }

        string Finish(string code, string name)
        {
            var missing = new List<string>();
            string plain = StripText(code);
            result.UsesForms = Regex.IsMatch(plain, @"\bCS(Form|Screen)\b");
            var helpers = db.HelpersFor(plain + (result.UsesForms ? " CSScreenView" : "") + (plain.Contains(".csItems") ? " CSItems" : "") + (plain.Contains(".csCount") ? " CSCollection" : ""), missing);
            foreach (var m in missing) Issue("unknown", "CS." + m, null, "The database refers to a helper that does not exist. Check the .swift files in the database folder and custom.txt.");
            result.Imports.Add("Foundation");
            foreach (var h in helpers) foreach (var i in h.Imports) result.Imports.Add(i);

            var all = new StringBuilder("// Converted from " + name + " by cs2swift. Swift 5, iOS 16 or later.\n");
            if (result.Start != null) all.Append("// To start it: " + result.Start + "\n");
            var bad = result.Missing.OrderBy(p => p.File ?? "").ThenBy(p => p.Line).ToList();
            if (bad.Count > 0)
            {
                all.Append("//\n// NOT CONVERTED (look for TODO; each spot fails with an error if the app reaches it):\n");
                foreach (var b in bad.Take(40)) all.Append("//   " + b.Place + ": " + b.Name + "\n");
                if (bad.Count > 40) all.Append("//   and " + (bad.Count - 40) + " more\n");
            }
            all.Append('\n');
            foreach (var i in result.Imports.OrderBy(i => i)) all.Append("import " + i + "\n");
            all.Append('\n').Append(Regex.Replace(code.Trim('\n'), @"\n{3,}", "\n\n")).Append('\n');
            if (helpers.Count > 0)
            {
                all.Append("\n// ---------------------------------------------------------------------------\n// Helpers that reproduce .NET behavior. Only the ones this program uses.\n// ---------------------------------------------------------------------------\n");
                var members = helpers.Where(h => !h.IsType).ToList();
                if (members.Count > 0) all.Append("\nenum CS {\n" + string.Join("\n\n", members.Select(h => Regex.Replace(h.Code.Trim('\n'), "(?m)^(?=.)", "    "))) + "\n}\n");
                foreach (var h in helpers.Where(h => h.IsType)) all.Append("\n" + h.Code.Trim('\n') + "\n");
            }
            return all.ToString();
        }
    }
}
