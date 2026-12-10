using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;
using Microsoft.CodeAnalysis;
using Reach = Microsoft.CodeAnalysis.Accessibility;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;

namespace Cs2Swift
{
    public partial class Converter
    {
        readonly HashSet<ISymbol> done = new(SymbolEqualityComparer.Default);
        readonly Queue<INamedTypeSymbol> lifted = new();

        void TopMember(MemberDeclarationSyntax m)
        {
            at = m;
            switch (m)
            {
                case BaseNamespaceDeclarationSyntax or GlobalStatementSyntax: return;
                case BaseTypeDeclarationSyntax or DelegateDeclarationSyntax: TypeDeclaration((INamedTypeSymbol)Model(m).GetDeclaredSymbol(m)); return;
                default: Issue("syntax", m.Kind().ToString(), m, "This is outside of a class, so it is not converted."); Line("// " + OneLine(m.ToString())); return;
            }
        }

        // ---- the start of the program -----------------------------------------------------------------------

        void TopLevel(List<GlobalStatementSyntax> statements)
        {
            var main = (IMethodSymbol)Model(statements[0]).GetDeclaredSymbol(statements[0].SyntaxTree.GetCompilationUnitRoot());
            fn = new Fn { Owner = this, Symbol = main, Async = main != null && main.IsAsync };
            string body = Capture(() => Statements(statements.Select(s => s.Statement)));
            bool throws = fn.Throws, isAsync = fn.Async; fn = null;
            string name = "Program"; while (usedTypeNames.Contains(name)) name += "_";
            result.Start = (throws ? "try " : "") + (isAsync ? "await " : "") + name + ".main([])";
            Open("enum " + name);
            Open("static func main(_ args: [String])" + (isAsync ? " async" : "") + (throws ? " throws" : ""));
            Line(body);
            Close(); Close(); Line("");
        }

        // ---- types ------------------------------------------------------------------------------------------

        /// <summary>A function in a Windows DLL that has a stand-in: [syntax extern kernel32.SetThreadExecutionState].</summary>
        Entry ExternEntry(IMethodSymbol m)
        {
            var dll = m?.GetDllImportData();
            if (dll?.ModuleName == null) return null;
            return db.Syntax("extern " + System.IO.Path.GetFileNameWithoutExtension(dll.ModuleName).ToLowerInvariant() + "." + (dll.EntryPointName ?? m.Name));
        }

        void Attribute(IEnumerable<AttributeSyntax> list)
        {
            foreach (var a in list)
            {
                string n = Regex.Replace(a.Name.ToString(), @"^.*\.", "").Replace("Attribute", "");
                if (n == "DllImport" && a.Parent?.Parent is MethodDeclarationSyntax md && ExternEntry(Model(md).GetDeclaredSymbol(md)) is { Swift: not null }) continue;
                if (db.Syntax("[" + n + "]") is { } e) { if (e.Unsupported != null) Issue(e, "[" + n + "]", a); else Use(e, null); }
                else Issue("syntax", "[" + n + "]", a, "This attribute has no effect in the Swift.", "If the program depends on it, do the same by hand.");
            }
        }

        string Generics(IEnumerable<ITypeParameterSymbol> ps)
        {
            var list = ps.Select(p =>
            {
                var limits = new List<string>();
                foreach (var c in p.ConstraintTypes)
                {
                    if (IsSource(c)) limits.Add(Regex.Replace(TypeName(c), "^any ", ""));
                    else if (c.Name == "IComparable") limits.Add("Comparable");
                    else if (c.Name == "IEquatable") limits.Add("Hashable");
                    else if (db.Type(c)?.Swift is { } s && !s.StartsWith("[")) limits.Add(TypeName(c));
                    else Issue("syntax", "where " + p.Name + " : " + c.Name, at, "This condition on the type has no Swift form.");
                }
                if (Of(p).Hashable) limits.Add("Hashable");
                if (p.HasReferenceTypeConstraint && limits.Count == 0) limits.Add("AnyObject");
                return Ident(p.Name) + (limits.Count > 0 ? ": " + string.Join(" & ", limits.Distinct()) : "");
            }).ToList();
            return list.Count == 0 ? "" : "<" + string.Join(", ", list) + ">";
        }

        bool ClassOnly(INamedTypeSymbol i) => !sourceTypes.Any(t => t.IsValueType && t.AllInterfaces.Any(x => SymbolEqualityComparer.Default.Equals(x.OriginalDefinition, i.OriginalDefinition)) || IsStructRecord(t) && t.AllInterfaces.Any(x => SymbolEqualityComparer.Default.Equals(x.OriginalDefinition, i.OriginalDefinition)));

        /// <summary>The program contains the PS class that Ps2Cs writes. Its Windows parts are swapped for Swift written by hand.</summary>
        bool? ps2cs;
        bool Ps2Cs => ps2cs ??= compilation.GetTypeByMetadataName("PS") is { IsStatic: true } ps && ps.GetMembers("Str").Any() && ps.GetMembers("True").Any();
        string SwapFor(INamedTypeSymbol t, string member = null)
        {
            if (t.ContainingNamespace?.IsGlobalNamespace != true) return null;
            string key = (t.ContainingType != null ? t.ContainingType.Name + "." : "") + t.Name + (member == null ? "" : "." + member);
            if (db.Swaps.TryGetValue(key, out var code)) return code;
            if (!Ps2Cs) return null;
            return db.Swaps.FirstOrDefault(s => s.Key == key + " ps2cs" || s.Key.StartsWith(key + " ps2cs ")).Value;
        }
        readonly HashSet<string> swapped = new();
        /// <summary>"//% PS.SetIndex ps2cs inout=0": the hand-written Swift takes its first argument with &amp;.</summary>
        bool SwapInout(IMethodSymbol m) => Ps2Cs && m.ContainingType?.ContainingNamespace?.IsGlobalNamespace == true && db.Swaps.Keys.Any(k => k.StartsWith(m.ContainingType.Name + "." + m.Name + " ") && k.Contains("inout=0"));

        /// <summary>Converts the C# anyway, so that what is learned about it stays the same, but writes the Swift by hand and keeps none of its problems.</summary>
        void Swap(string code, Action convert)
        {
            int problems = result.Problems.Count;
            Capture(convert);
            result.Problems.RemoveRange(problems, result.Problems.Count - problems);
            foreach (var l in code.Split((char)10)) Line(l);
        }

        /// <summary>
        /// Ps2Cs finds types by their name and calls static methods by their name: PS.CallStatic(typeof(X), "Decrypt", ...).
        /// Swift cannot look these up while the app runs, so this writes a table of the program's types,
        /// and for each type that typeof names, a switch over its static methods.
        /// </summary>
        void ByName()
        {
            var named = new HashSet<INamedTypeSymbol>(SymbolEqualityComparer.Default);
            foreach (var tree in trees)
                foreach (var o in tree.GetRoot().DescendantNodes().OfType<TypeOfExpressionSyntax>())
                    if (models[tree].GetSymbolInfo(o.Type).Symbol is INamedTypeSymbol n && IsSource(n)) named.Add(n.OriginalDefinition);
            bool Plain(INamedTypeSymbol t) => t.TypeKind is TypeKind.Class or TypeKind.Struct or TypeKind.Enum && t.Arity == 0 && done.Contains(t) && !(t.ContainingType?.Arity > 0) && t.Name != "PS" && !(t.ContainingType != null && SwapFor(t.ContainingType) != null);
            var types = sourceTypes.Where(Plain).ToList();
            Line("/// The program's types by their C# name, for PowerShell code that names a type in text.");
            Open("enum CSOwnTypes");
            Line("static let all: [String: Any.Type] = [");
            foreach (var t in types)
            {
                string full = t.ToDisplayString(SymbolDisplayFormat.CSharpErrorMessageFormat.WithGenericsOptions(SymbolDisplayGenericsOptions.None));
                Line("    " + Quote(full.ToLowerInvariant()) + ": " + TypeName(t) + ".self,");
                if (t.ContainingType != null) Line("    " + Quote(t.Name.ToLowerInvariant()) + ": " + TypeName(t) + ".self,");
            }
            Line("    \"\": Void.self]");
            Close();
            Line("");
            foreach (var t in types.Where(named.Contains))
            {
                var methods = t.GetMembers().OfType<IMethodSymbol>().Where(m => m.MethodKind == MethodKind.Ordinary && m.IsStatic && !m.IsGenericMethod
                    && m.DeclaredAccessibility is Microsoft.CodeAnalysis.Accessibility.Public or Microsoft.CodeAnalysis.Accessibility.Internal
                    && m.Parameters.All(p => p.RefKind == RefKind.None && !p.IsParams && !IsInout(p)) && !TaskResult(m.ReturnType, out _)).ToList();
                var cases = new List<string>();
                foreach (var g in methods.GroupBy(m => (m.Name.ToLowerInvariant(), m.Parameters.Length)).Where(g => g.Count() == 1))
                {
                    var m = g.First();
                    string call = "Self." + MemberName(m) + "(" + string.Join(", ", m.Parameters.Select((p, i) => "try CSReflect.cast(args[" + i + "])")) + ")";
                    cases.Add("case (" + Quote(m.Name.ToLowerInvariant()) + ", " + m.Parameters.Length + "): " + (m.ReturnsVoid ? "try " + call + "; return .some(nil)" : "return .some(try " + call + ")"));
                }
                if (cases.Count == 0) continue;
                Open("extension " + TypeName(t) + ": CSStatic");
                Open("static func csCallStatic(_ name: String, _ args: [Any?]) throws -> Any??");
                Line("switch (name, args.count) {");
                foreach (var c in cases) Line(c);
                Line("default: return nil");
                Line("}");
                Close();
                Close();
                Line("");
            }
            // PowerShell sets properties and calls methods of the program's own objects by name: $space.ApartmentState = "STA".
            bool Visible(ISymbol m) => !m.IsStatic && m.DeclaredAccessibility is Microsoft.CodeAnalysis.Accessibility.Public or Microsoft.CodeAnalysis.Accessibility.Internal && !m.IsImplicitlyDeclared;
            foreach (var t in types.Where(t => t.TypeKind == TypeKind.Class && !t.IsStatic && SwapFor(t) == null && (t.BaseType == null || t.BaseType.SpecialType == SpecialType.System_Object)))
            {
                var sets = new List<string>();
                foreach (var m in t.GetMembers().Where(Visible))
                {
                    ITypeSymbol mt = m switch { IFieldSymbol { IsConst: false, IsReadOnly: false } f => f.Type, IPropertySymbol { SetMethod: not null, IsIndexer: false } pr when Visible(pr.SetMethod) => pr.Type, _ => null };
                    if (mt == null || m is IFieldSymbol { AssociatedSymbol: not null } || IsInout(m) || Type2Swift(mt, IsOpt(m)) is not { } swiftType) continue;
                    sets.Add("case " + Quote(m.Name.ToLowerInvariant()) + ": self." + MemberName(m) + " = try CSReflect.cast(value) as " + swiftType + "; return true");
                }
                var calls = new List<string>();
                var methods = t.GetMembers().OfType<IMethodSymbol>().Where(m => m.MethodKind == MethodKind.Ordinary && Visible(m) && !m.IsGenericMethod && !m.IsOverride
                    && m.Parameters.All(p => p.RefKind == RefKind.None && !p.IsParams && !IsInout(p)) && !TaskResult(m.ReturnType, out _)).ToList();
                foreach (var g in methods.GroupBy(m => (m.Name.ToLowerInvariant(), m.Parameters.Length)).Where(g => g.Count() == 1))
                {
                    var m = g.First();
                    string call = "self." + MemberName(m) + "(" + string.Join(", ", m.Parameters.Select((p, i) => "try CSReflect.cast(args[" + i + "])")) + ")";
                    calls.Add("case (" + Quote(m.Name.ToLowerInvariant()) + ", " + m.Parameters.Length + "): " + (m.ReturnsVoid ? "try " + call + "; return .some(nil)" : "return .some(try " + call + ")"));
                }
                if (sets.Count == 0 && calls.Count == 0) continue;
                Open("extension " + TypeName(t) + ": CSDynamic");
                Line("func csGet(_ name: String) -> Any?? { return nil }");
                if (sets.Count > 0)
                {
                    Open("func csSet(_ name: String, _ value: Any?) throws -> Bool");
                    Line("switch name.lowercased() {");
                    foreach (var c in sets) Line(c);
                    Line("default: return false");
                    Line("}");
                    Close();
                }
                if (calls.Count > 0)
                {
                    Open("func csCall(_ name: String, _ args: [Any?]) throws -> Any??");
                    Line("switch (name.lowercased(), args.count) {");
                    foreach (var c in calls) Line(c);
                    Line("default: return nil");
                    Line("}");
                    Close();
                }
                Close();
                Line("");
            }
        }

        /// <summary>The Swift type of a value, when it can be written out in an "as" cast.</summary>
        string Type2Swift(ITypeSymbol t, bool opt) => t is ITypeParameterSymbol || t.TypeKind == TypeKind.Delegate ? null : TypeName(t, opt);

        void TypeDeclaration(INamedTypeSymbol t)
        {
            if (t == null || !done.Add(t)) return;
            var parts = t.DeclaringSyntaxReferences.Where(r => models.ContainsKey(r.SyntaxTree)).Select(r => r.GetSyntax()).ToList();
            at = parts[0];
            if (SwapFor(t) is { } whole) { Swap(whole, () => TypeDeclaration2(t, parts)); Line(""); return; }
            TypeDeclaration2(t, parts);
        }

        void TypeDeclaration2(INamedTypeSymbol t, List<SyntaxNode> parts)
        {
            foreach (var p in parts) Comments(p.GetLeadingTrivia());
            foreach (var p in parts) if (p is MemberDeclarationSyntax m) Attribute(m.AttributeLists.SelectMany(a => a.Attributes));
            switch (t.TypeKind)
            {
                case TypeKind.Enum: Enum_(t, (EnumDeclarationSyntax)parts[0]); break;
                case TypeKind.Delegate:
                {
                    var m = t.DelegateInvokeMethod;
                    bool task = TaskResult(m.ReturnType, out var r);
                    Line("typealias " + NameOfType(t) + Generics(t.TypeParameters) + " = (" + string.Join(", ", m.Parameters.Select(p => (p.RefKind != RefKind.None ? "inout " : "") + ParamType(p))) + ")" + (task ? " async throws" : delegatesThrow ? " throws" : "") + " -> " + (task ? r == null ? "Void" : Inner(r) : m.ReturnsVoid ? "Void" : Inner(m.ReturnType)));
                    break;
                }
                case TypeKind.Interface: Protocol(t, parts); break;
                default: Class(t, parts.OfType<TypeDeclarationSyntax>().ToList()); break;
            }
            Line("");
        }

        void Enum_(INamedTypeSymbol t, EnumDeclarationSyntax d)
        {
            string name = NameOfType(t);
            bool flags = IsFlags(t);
            Open(flags ? "struct " + name + ": OptionSet, Hashable, CSFlags" : "enum " + name + ": Int, CSEnum");
            if (flags) { Line("let rawValue: Int"); Line("init(rawValue: Int) { self.rawValue = rawValue }"); }
            var seen = new Dictionary<long, string>();
            var names = new List<string>();
            foreach (var m in d.Members)
            {
                var f = (IFieldSymbol)Model(m).GetDeclaredSymbol(m);
                long v = Convert.ToInt64(f.ConstantValue is ulong u ? unchecked((long)u) : f.ConstantValue);
                string n = MemberName(f);
                Comments(m.GetLeadingTrivia());
                if (flags) Line("static let " + n + (v == 0 ? ": " + name + " = []" : " = " + name + "(rawValue: " + v + ")"));
                else if (seen.TryGetValue(v, out var same)) Line("static let " + n + " = " + name + "." + same);
                else Line("case " + n + " = " + v);
                if (!seen.ContainsKey(v)) { seen[v] = n; names.Add(flags ? "(" + Quote(f.Name) + ", " + v + ")" : "case ." + n + ": return " + Quote(f.Name)); }
            }
            Line("");
            if (flags) Line("static let names: [(String, Int)] = [" + string.Join(", ", names) + "]");
            else if (names.Count > 0) { Open("var description: String"); Line("switch self {"); foreach (var n in names) Line(n); Line("}"); Close(); }
            Close();
        }

        string AccessorList(IPropertySymbol p) => "{ get" + (Of(p).Throws ? " throws" : "") + (p.SetMethod != null || Of(p).Mutated && Copies(p.Type) ? " set" : "") + " }";

        void Protocol(INamedTypeSymbol t, List<SyntaxNode> parts)
        {
            var ups = t.Interfaces.Select(i => IsSource(i) ? NameOfType(i) : Interface(i, null)).Where(s => s != null).ToList();
            if (ClassOnly(t)) ups.Insert(0, "AnyObject");
            Open("protocol " + NameOfType(t) + (t.TypeParameters.Length > 0 ? "<" + string.Join(", ", t.TypeParameters.Select(p => Ident(p.Name))) + ">" : "") + (ups.Count > 0 ? ": " + string.Join(", ", ups) : ""));
            foreach (var p in t.TypeParameters) Line("associatedtype " + Ident(p.Name));
            var bodies = new List<MethodDeclarationSyntax>();
            foreach (var d in parts.OfType<TypeDeclarationSyntax>().SelectMany(p => p.Members))
            {
                at = d;
                Comments(d.GetLeadingTrivia());
                switch (d)
                {
                    case MethodDeclarationSyntax m:
                        var ms = Model(m).GetDeclaredSymbol(m);
                        if (ms.IsStatic) { Issue("syntax", "static interface member", m, "Not converted."); break; }
                        if (m.Body != null || m.ExpressionBody != null) bodies.Add(m);
                        Line((Of(ms).Mutating ? "mutating " : "") + "func " + MemberName(ms) + Generics(ms.TypeParameters) + Signature(ms, true));
                        break;
                    case PropertyDeclarationSyntax p: var ps = Model(p).GetDeclaredSymbol(p); Line("var " + MemberName(ps) + ": " + TypeName(ps.Type, IsOpt(ps)) + " " + AccessorList(ps)); break;
                    case IndexerDeclarationSyntax x: var xs = Model(x).GetDeclaredSymbol(x); Line("subscript(" + Parameters(xs.Parameters, true) + ") -> " + TypeName(xs.Type, IsOpt(xs)) + " " + AccessorList(xs)); break;
                    case EventFieldDeclarationSyntax e: foreach (var v in e.Declaration.Variables) { var es = (IEventSymbol)Model(v).GetDeclaredSymbol(v); Line("var " + MemberName(es) + ": [" + EventType(es) + "] { get set }"); } break;
                    case BaseTypeDeclarationSyntax b: lifted.Enqueue((INamedTypeSymbol)Model(b).GetDeclaredSymbol(b)); break;
                    default: Issue("syntax", d.Kind().ToString(), d, "Not converted inside an interface."); break;
                }
            }
            Close();
            if (bodies.Count > 0)
            {
                Line("");
                Open("extension " + NameOfType(t));
                foreach (var m in bodies) Method(m);
                Close();
            }
        }

        /// <summary>A .NET interface that one of the program's types implements. Null when nothing has to be written for it.</summary>
        string Interface(INamedTypeSymbol i, INamedTypeSymbol owner)
        {
            if (i.Name is "IComparable" or "IEquatable" or "IEnumerable") return null;
            var e = db.Type(i);
            if (i.ContainingNamespace?.ToDisplayString() == "System.Collections") { Issue("known", i.Name, at, "A class of your own cannot be one of the old collections in Swift.", "Keep a Hashtable or ArrayList in the class instead."); return null; }
            if (e?.Swift != null && e.Unsupported == null && !e.Swift.StartsWith("[")) { Use(e, i); return Regex.Replace(TypeName(i), "^any ", ""); }
            NotConverted(e ?? db.Area(i), i.Name, i, at);
            return null;
        }

        // ---- classes, structs and records -------------------------------------------------------------------

        /// <summary>The fields and automatic properties, in the order they are written.</summary>
        List<ISymbol> Stored(INamedTypeSymbol t) => t.GetMembers().Where(m => !m.IsStatic && (m is IFieldSymbol { IsImplicitlyDeclared: false, IsConst: false } || m is IPropertySymbol p && IsAuto(p))).ToList();
        static bool IsAuto(IPropertySymbol p) => !p.IsAbstract && p.ContainingType.GetMembers().OfType<IFieldSymbol>().Any(f => SymbolEqualityComparer.Default.Equals(f.AssociatedSymbol, p));
        static ExpressionSyntax InitialValue(ISymbol s) => s.DeclaringSyntaxReferences.Select(r => r.GetSyntax()).Select(n => n is VariableDeclaratorSyntax v ? v.Initializer?.Value : n is PropertyDeclarationSyntax p ? p.Initializer?.Value : null).FirstOrDefault();

        // Parameters written after the class name: class Shop(string name) { ... }
        ParameterListSyntax PrimaryList(INamedTypeSymbol t) => t.DeclaringSyntaxReferences.Select(r => (r.GetSyntax() as TypeDeclarationSyntax)?.ParameterList).FirstOrDefault(p => p != null);
        bool IsPrimary(IParameterSymbol p) => p.DeclaringSyntaxReferences.Any(r => r.GetSyntax().Parent?.Parent is TypeDeclarationSyntax and not RecordDeclarationSyntax);
        string MemberNameOfPrimary(IParameterSymbol p) => Ident(p.Name) is var n && Names(p.ContainingType).Values.Contains(n) ? "_" + n + "_" : n;
        bool inPrimary;

        bool UsesPrimary(ExpressionSyntax e) => e != null && e.DescendantNodesAndSelf().OfType<IdentifierNameSyntax>().Any(i => Sym(i) is IParameterSymbol p && p.DeclaringSyntaxReferences.Any(r => r.GetSyntax().Parent?.Parent is TypeDeclarationSyntax));

        bool NeedsValue(ISymbol s) => !IsOpt(s) && DefaultValue(TypeOf(s)) == null && InitialValue(s) == null;

        /// <summary>How many statements at the start of the constructor only set fields, so that they can come before super.init.</summary>
        int Early(ConstructorDeclarationSyntax c, HashSet<ISymbol> set)
        {
            if (c.Body == null) { if (c.ExpressionBody?.Expression is AssignmentExpressionSyntax x && Target(x) is { } s0) set.Add(s0); return 0; }
            int n = 0, last = 0;
            foreach (var s in c.Body.Statements)
            {
                if (s is ExpressionStatementSyntax { Expression: AssignmentExpressionSyntax a } && a.IsKind(SyntaxKind.SimpleAssignmentExpression) && Target(a) is { } f && !UsesThis(a.Right)) { set.Add(f); n++; if (NeedsValue(f)) last = n; continue; }
                if (UsesThis(s)) break;
                n++;
            }
            return last;
            ISymbol Target(AssignmentExpressionSyntax a) => a.Left is IdentifierNameSyntax || a.Left is MemberAccessExpressionSyntax { Expression: ThisExpressionSyntax } ? Sym(a.Left) is IFieldSymbol { IsStatic: false } f ? f : Sym(a.Left) is IPropertySymbol { IsStatic: false } p && IsAuto(p) && IsSource(p) ? p : null : null;
        }
        bool UsesThis(SyntaxNode n) => n.DescendantNodesAndSelf().Any(x => x is ThisExpressionSyntax or BaseExpressionSyntax || x is IdentifierNameSyntax i && !(i.Parent is MemberAccessExpressionSyntax m && m.Name == i) && !(i.Parent is AssignmentExpressionSyntax { Parent: InitializerExpressionSyntax } a && a.Left == i) && Sym(i) is IFieldSymbol { IsStatic: false } or IPropertySymbol { IsStatic: false } or IMethodSymbol { IsStatic: false, MethodKind: MethodKind.Ordinary } or IEventSymbol { IsStatic: false });

        void Class(INamedTypeSymbol t, List<TypeDeclarationSyntax> parts)
        {
            string name = NameOfType(t);
            bool isStruct = t.IsValueType || IsStructRecord(t);
            if (t.IsRecord && !t.IsValueType && !isStruct) Note("record " + t.Name, at, "This record is part of a class hierarchy, so it becomes a class. Two of them are equal when their text is equal.");
            var ctors = parts.SelectMany(p => p.Members).OfType<ConstructorDeclarationSyntax>().Where(c => !c.Modifiers.Any(SyntaxKind.StaticKeyword)).ToList();
            var primary = PrimaryList(t);
            if (t.IsRecord && primary != null)
                foreach (var p in primary.Parameters) { var ps = Model(p).GetDeclaredSymbol(p); var prop = t.GetMembers(ps.Name).OfType<IPropertySymbol>().FirstOrDefault(); if (prop != null && Of(ps).Null != Of(prop).Null) { MarkNull(ps); MarkNull(prop); } }

            // A field without a value must be set by every constructor. If not, it is null in C#, so an optional in Swift.
            var fields = Stored(t).Where(f => !(t.IsRecord && primary != null && primary.Parameters.Any(p => p.Identifier.ValueText == f.Name))).ToList();
            foreach (var f in fields.Where(NeedsValue))
            {
                bool set = !t.IsValueType && ctors.Count > 0 && primary == null && ctors.Where(c => !c.Initializer.IsThis()).All(c => { var s = new HashSet<ISymbol>(SymbolEqualityComparer.Default); Early(c, s); return s.Contains(f); });
                if (!set) { if (TypeOf(f).IsValueType) Issue("syntax", f.Name, f.DeclaringSyntaxReferences[0].GetSyntax(), "Swift needs a starting value for this.", "Give it one, for example with ' = ...'."); else MarkNull(f); }
            }

            var ups = new List<string>();
            var b = t.BaseType;
            bool hasBase = !isStruct && b != null && b.SpecialType is not (SpecialType.System_Object or SpecialType.System_ValueType);
            if (hasBase)
            {
                if (IsSource(b)) ups.Add(TypeName(b));
                else
                {
                    var e = db.Type(b);
                    string space = b.ContainingNamespace?.ToDisplayString() ?? "";
                    bool closed = !b.Name.EndsWith("Exception") && Regex.IsMatch(space, @"^System\.(IO|Xml|Net|Collections|Security)\b");
                    if (!closed && e?.Swift != null && db.Helpers.TryGetValue(e.Swift, out var h) && h.Code.Contains("class " + e.Swift)) { Use(e, b); ups.Add(e.Swift); }
                    else { if (e?.Unsupported != null || e == null) NotConverted(e ?? db.Area(b), ": " + b.Name, b, at); else Issue("known", ": " + b.Name, at, "A Swift class cannot be based on this type."); hasBase = false; }
                }
            }
            foreach (var i in t.Interfaces)
            {
                if (IsSource(i)) ups.Add(NameOfType(i));
                else if (!t.IsRecord || i.Name != "IEquatable") { var s = Interface(i, t); if (s != null) ups.Add(s); }
            }
            var toString = t.GetMembers().FirstOrDefault(m => IsToString(m) && !m.IsImplicitlyDeclared);
            bool baseText = hasBase && (HasText(b) || !IsSource(b));
            if ((toString != null || t.IsRecord) && !baseText) ups.Add("CustomStringConvertible");
            bool ownEquals = t.GetMembers("Equals").Any(m => !m.IsImplicitlyDeclared), ownOperator = t.GetMembers("op_Equality").Any(m => !m.IsImplicitlyDeclared);
            bool comparable = t.AllInterfaces.Any(i => i.Name == "IComparable" && !IsSource(i) && i.TypeArguments.Length == 1);
            bool hashable = Of(t).Hashable || t.IsRecord || ownEquals || ownOperator || comparable;
            if (isStruct && hashable && !ownEquals && !ownOperator) { ups.Add("Hashable"); foreach (var f in Stored(t)) MarkHashable(TypeOf(f)); }
            if (Of(t).Codable) { ups.Add("Codable"); if (hasBase) Issue("syntax", t.Name + " as JSON", at, "JSON for a class that is based on another class is not converted.", "Copy the properties into one class."); }

            bool names = t.IsStatic;
            Open((names ? "enum " : isStruct ? "struct " : t.IsSealed && !hasBase ? "final class " : "class ") + name + Generics(t.TypeParameters) + (ups.Count > 0 ? ": " + string.Join(", ", ups.Distinct()) : ""));
            foreach (var i in t.AllInterfaces.Where(i => IsSource(i) && i.TypeArguments.Length > 0)) for (int k = 0; k < i.TypeArguments.Length; k++) { string p = Ident(i.OriginalDefinition.TypeParameters[k].Name), v = TypeName(i.TypeArguments[k]); if (p != v) Line("typealias " + p + " = " + v); }
            if (t.IsGenericType && t.GetMembers().Any(m => m.IsStatic && (m is IFieldSymbol { IsImplicitlyDeclared: false } || m is IPropertySymbol p && IsAuto(p)))) Issue(db.Syntax("static in generic"), "static field in " + t.Name, at);

            if (primary != null) Primary_(t, primary, parts, fields, hasBase, isStruct);
            foreach (var part in parts)
            {
                if (part != parts[0] && fileOf[part.SyntaxTree] != null && part.SyntaxTree != parts[0].SyntaxTree) Line("// ---- from " + fileOf[part.SyntaxTree] + " ----");
                foreach (var m in part.Members) Member_(m, t, hasBase, isStruct);
                Comments(part.CloseBraceToken.LeadingTrivia);
            }
            bool madeInit = primary != null || ctors.Count > 0;
            if (isStruct && madeInit && primary == null && !ctors.Any(c => c.ParameterList.Parameters.Count == 0) && !Stored(t).Any(NeedsValue)) Line("init() {}");
            if (isStruct && primary != null && !t.IsRecord) Line("init() {}");
            if (!madeInit && !isStruct && !names && (Of(t).Codable || t.IsAbstract)) Line((hasBase ? "override " : "") + "init() {" + (hasBase ? " super.init() " : "") + "}");
            if (Of(t).Codable) Coding(t, isStruct);
            if (t.IsRecord && toString == null) RecordText(t, hasBase, baseText);
            Close();

            string full = TypeName(t.IsGenericType ? t.OriginalDefinition : t), plain = Regex.Replace(full, "<.*>", "");
            if (hashable && !(hasBase && b != null && IsSource(b)) && !(isStruct && !ownEquals && !ownOperator)) after.Add(() => Equality(t, plain, ownOperator, comparable));
            if (comparable) after.Add(() => { Line("extension " + plain + ": Comparable {"); Line("    static func < (a: " + plain + ", b: " + plain + ") -> Bool { " + Safely(t, "CompareTo", "a." + Name2(t, "CompareTo") + "(b) < 0") + " }"); Line("}"); Line(""); });
            if (t.ContainingType == null) { Line(""); var l = after.ToList(); after.Clear(); foreach (var a in l) a(); }
        }
        readonly List<Action> after = new();   // extensions cannot stand inside a type
        bool HasText(INamedTypeSymbol b) => b != null && IsSource(b) && (b.IsRecord || b.GetMembers().Any(m => IsToString(m) && !m.IsImplicitlyDeclared) || HasText(b.BaseType));
        string Name2(INamedTypeSymbol t, string member) => t.GetMembers().FirstOrDefault(m => PlainName(m) == member) is { } m ? MemberName(m) : Camel(member);
        string Safely(INamedTypeSymbol t, string member, string code) => t.GetMembers().FirstOrDefault(m => PlainName(m) == member) is { } m && Of(m).Throws ? "(try? " + code + ") ?? false" : code;

        void Equality(INamedTypeSymbol t, string full, bool ownOperator, bool comparable)
        {
            var eq = t.GetMembers("Equals").OfType<IMethodSymbol>().Where(m => !m.IsImplicitlyDeclared && m.Parameters.Length == 1).OrderBy(m => m.Parameters[0].Type.SpecialType == SpecialType.System_Object ? 1 : 0).FirstOrDefault();
            var hash = t.GetMembers("GetHashCode").FirstOrDefault(m => !m.IsImplicitlyDeclared);
            Open("extension " + full + ": Hashable");
            if (!ownOperator) Line("static func == (a: " + full + ", b: " + full + ") -> Bool { " + (eq != null ? "a." + MemberName(eq) + "(b)" : t.IsRecord ? "type(of: a) == type(of: b) && a.description == b.description" : comparable ? Safely(t, "CompareTo", "a." + Name2(t, "CompareTo") + "(b) == 0") : "a === b") + " }");
            Line("func hash(into hasher: inout Hasher) { " + (hash != null ? "hasher.combine(" + MemberName(hash) + "())" : t.IsRecord ? "hasher.combine(description)" : eq != null || ownOperator || comparable || t.IsValueType ? "" : "hasher.combine(ObjectIdentifier(self))") + " }");
            Close(); Line("");
        }

        void RecordText(INamedTypeSymbol t, bool hasBase, bool over)
        {
            var all = new List<IPropertySymbol>();
            for (var b = t; b != null && b.IsRecord; b = b.BaseType) all.InsertRange(0, b.GetMembers().OfType<IPropertySymbol>().Where(p => !p.IsStatic && !p.IsImplicitlyDeclared && p.DeclaredAccessibility == Reach.Public || p.DeclaringSyntaxReferences.Any(r => r.GetSyntax() is ParameterSyntax)));
            Line((over ? "override " : "") + "var description: String { \"" + t.Name + " { " + string.Join(", ", all.Select(p => p.Name + " = " + Part(new E("self." + MemberName(p)) { Opt = IsOpt(p) }, p.Type))) + " }\" }");
        }

        void Primary_(INamedTypeSymbol t, ParameterListSyntax list, List<TypeDeclarationSyntax> parts, List<ISymbol> fields, bool hasBase, bool isStruct)
        {
            var ps = list.Parameters.Select(p => Model(p).GetDeclaredSymbol(p)).ToList();
            var ctor = (IMethodSymbol)ps.FirstOrDefault()?.ContainingSymbol ?? t.InstanceConstructors[0];
            foreach (var p in ps)
            {
                at = p.DeclaringSyntaxReferences[0].GetSyntax();
                if (t.IsRecord)
                {
                    var prop = t.GetMembers(p.Name).OfType<IPropertySymbol>().First();
                    if (prop.DeclaringSyntaxReferences[0].GetSyntax() is ParameterSyntax) Line("var " + MemberName(prop) + ": " + TypeName(p.Type, IsOpt(p)) + (isStruct && t.IsValueType && DefaultValue(p.Type) is { } d ? " = " + d : ""));
                }
                else Line("private var " + MemberNameOfPrimary(p) + ": " + TypeName(p.Type, IsOpt(p)) + (t.IsValueType && DefaultValue(p.Type) is { } d2 ? " = " + d2 : ""));
            }
            fn = new Fn { Owner = this, Symbol = ctor };
            inPrimary = true;
            string body = Capture(() =>
            {
                foreach (var p in ps) if (!t.IsRecord) Line("self." + MemberNameOfPrimary(p) + " = " + LocalName(p)); else { var prop = t.GetMembers(p.Name).OfType<IPropertySymbol>().First(); if (prop.DeclaringSyntaxReferences[0].GetSyntax() is ParameterSyntax) Line("self." + MemberName(prop) + " = " + LocalName(p)); }
                foreach (var f in fields) if (InitialValue(f) is { } v && UsesPrimary(v)) { at = v; var x = Into(v, f); Stmt("self." + MemberName(f) + " = " + Out(x)); }
                var up = parts.SelectMany(p => p.BaseList?.Types.OfType<PrimaryConstructorBaseTypeSyntax>() ?? Enumerable.Empty<PrimaryConstructorBaseTypeSyntax>()).FirstOrDefault();
                if (hasBase) SuperInit(up == null ? null : Sym(up) as IMethodSymbol, up?.ArgumentList.Arguments, t);
            });
            inPrimary = false;
            Record(fn, ctor); bool throws = Of(ctor).Throws; fn = null;
            Line("");
            Open("init(" + Parameters(ps, false) + ")" + (throws ? " throws" : "")); Line(body); Close();
        }

        void Record(Fn f, ISymbol s) { if (f.Throws && !Of(s).Throws) { Of(s).Throws = true; changed = true; } }

        // ---- members ------------------------------------------------------------------------------------------

        static string Access(ISymbol s) => s is not IMethodSymbol { Name: "Main", IsStatic: true } && s.DeclaredAccessibility == Reach.Private && s is not IMethodSymbol { MethodKind: MethodKind.ExplicitInterfaceImplementation } && s is not IPropertySymbol { ExplicitInterfaceImplementations.Length: > 0 } ? "private " : "";

        string EventType(IEventSymbol e) { var m = ((INamedTypeSymbol)e.Type).DelegateInvokeMethod; return "(" + string.Join(", ", m.Parameters.Select(ParamType)) + ") throws -> Void"; }
        string ParamType(IParameterSymbol p) => p.Type.SpecialType == SpecialType.System_Object ? "Any?" : Inner(p.Type);

        void Member_(MemberDeclarationSyntax m, INamedTypeSymbol t, bool hasBase, bool isStruct) => Safely(m, () => MemberOf(m, t, hasBase, isStruct));

        void MemberOf(MemberDeclarationSyntax m, INamedTypeSymbol t, bool hasBase, bool isStruct)
        {
            at = m; fn = null;
            if (m is BaseTypeDeclarationSyntax or DelegateDeclarationSyntax)
            {
                var n = (INamedTypeSymbol)Model(m).GetDeclaredSymbol(m);
                if (n.TypeKind == TypeKind.Interface) lifted.Enqueue(n); else { Line(""); TypeDeclaration(n); }
                return;
            }
            bool space = m is not (FieldDeclarationSyntax or EventFieldDeclarationSyntax) && !(m is PropertyDeclarationSyntax { AccessorList: { } al } && al.Accessors.All(a => a.Body == null && a.ExpressionBody == null));
            if (space) Line("");
            string own = m switch { MethodDeclarationSyntax md => md.Identifier.ValueText, PropertyDeclarationSyntax pd => pd.Identifier.ValueText, FieldDeclarationSyntax fd => fd.Declaration.Variables[0].Identifier.ValueText, _ => null };
            if (own != null && SwapFor(t, own) is { } code)
            {
                bool first = swapped.Add(t.Name + "." + own + "#" + pass);
                Swap(first ? code : "", () => MemberOf2(m, t, hasBase, isStruct));
                return;
            }
            MemberOf2(m, t, hasBase, isStruct);
        }

        void MemberOf2(MemberDeclarationSyntax m, INamedTypeSymbol t, bool hasBase, bool isStruct)
        {
            Comments(m.GetLeadingTrivia());
            Attribute(m.AttributeLists.SelectMany(a => a.Attributes));
            if (m.Modifiers.Any(SyntaxKind.NewKeyword)) Issue("syntax", "new " + (m is MethodDeclarationSyntax nm ? nm.Identifier.ValueText : "member"), m, "Swift cannot hide a member of the base class with a new one.", "Give it another name.");
            if (m.Modifiers.Any(SyntaxKind.UnsafeKeyword)) Issue(db.Syntax("unsafe"), "unsafe", m);
            switch (m)
            {
                case FieldDeclarationSyntax f: foreach (var v in f.Declaration.Variables) Field(Model(v).GetDeclaredSymbol(v), v.Initializer?.Value, ""); break;
                case EventFieldDeclarationSyntax e: foreach (var v in e.Declaration.Variables) { var es = (IEventSymbol)Model(v).GetDeclaredSymbol(v); Line((es.IsStatic ? "static " : "") + "var " + MemberName(es) + ": [" + EventType(es) + "] = []"); } break;
                case PropertyDeclarationSyntax p: Property(p, isStruct); break;
                case IndexerDeclarationSyntax x: Indexer(x); break;
                case MethodDeclarationSyntax d: Method(d); break;
                case ConstructorDeclarationSyntax c: Constructor(c, t, hasBase, isStruct); break;
                case DestructorDeclarationSyntax d:
                {
                    if (db.Syntax("destructor") is { } e) Use(e, null);
                    fn = new Fn { Owner = this, Symbol = Model(d).GetDeclaredSymbol(d), NoThrow = "deinit" };
                    Open("deinit"); if (d.Body != null) Statements(d.Body.Statements); Close(); fn = null; break;
                }
                case OperatorDeclarationSyntax o: Operator(o); break;
                case ConversionOperatorDeclarationSyntax o:
                {
                    var s = Model(o).GetDeclaredSymbol(o);
                    string body = FunctionBody(s, o.Body, o.ExpressionBody, null, null);
                    Open("static func " + ConversionName(s) + Signature(s)); Line(body); Close(); break;
                }
                default: Issue("syntax", m.Kind().ToString().Replace("Declaration", ""), m, "The converter does not handle this yet."); Line("// " + OneLine(m.ToString())); break;
            }
            fn = null;
        }

        void Field(ISymbol s, ExpressionSyntax init, string set)
        {
            var t = TypeOf(s);
            bool opt = IsOpt(s), moved = init != null && UsesPrimary(init);
            string value = "";
            if (init != null && !moved) { fn = null; var x = Into(init, s); opt = IsOpt(s); if (pre.Count > 0) { pre.Clear(); Issue("syntax", s.Name, init, "This starting value is too complicated for Swift.", "Set it in the constructor."); } value = " = " + Out(x); }
            else if (!moved) { string d = opt ? "nil" : DefaultValue(t); if (d != null) value = " = " + d; }
            bool constant = s is IFieldSymbol { IsConst: true } || s is IFieldSymbol { IsReadOnly: true } && init != null && !moved && !Of(s).Mutated && !Of(s).Reassigned;
            string access = Access(s);
            // A static field with no starting value: Swift needs one, so it starts empty and is filled in before it is used, as in C#.
            string bang = s.IsStatic && value == "" && !opt ? "!" : "";
            Line((access != "" ? access : set) + (s.IsStatic ? "static " : "") + (constant ? "let " : "var ") + MemberName(s) + ": " + TypeName(t, opt) + bang + value);
        }

        /// <summary>Whether Field gave it a "!": static, no starting value, and none by default.</summary>
        bool IsBang(ISymbol s)
        {
            if (s is not (IFieldSymbol { IsConst: false } or IPropertySymbol) || !s.IsStatic || !IsSource(s) || IsOpt(s)) return false;
            var t = TypeOf(s);
            if (t == null || DefaultValue(t) != null) return false;
            foreach (var r in s.DeclaringSyntaxReferences)
            {
                var n = r.GetSyntax();
                if (n is VariableDeclaratorSyntax { Initializer: not null } || n is PropertyDeclarationSyntax { Initializer: not null }) return false;
            }
            return true;
        }

        bool Overrides(ISymbol s) => s is IMethodSymbol { OverriddenMethod: not null } m && (IsSource(m.OverriddenMethod) || OverrideName(m) != null) || s is IPropertySymbol { OverriddenProperty: not null } p && IsSource(p.OverriddenProperty);
        string Front(ISymbol s) => Access(s) + (s.IsStatic ? "static " : "") + (Overrides(s) ? "override " : "");

        void Property(PropertyDeclarationSyntax d, bool isStruct)
        {
            var p = Model(d).GetDeclaredSymbol(d);
            if (p.IsOverride && !IsSource(p.OverriddenProperty)) Issue("known", Label(p.OverriddenProperty), d, "The base class does not know this property in Swift, so nothing uses it there.");
            if (IsAuto(p) && !(d.AccessorList?.Accessors.Any(a => a.Body != null || a.ExpressionBody != null) ?? false))
            {
                // Others may fill a list that they cannot replace. In Swift that needs the right to set it.
                bool readOnly = !Copies(p.Type) && !IsValue(p.Type) || !Of(p).Mutated;
                bool closed = !p.IsOverride && !p.IsVirtual && !(Copies(p.Type)) && Root(p) == (ISymbol)p && (p.SetMethod == null || p.SetMethod.DeclaredAccessibility == Reach.Private);
                if (p.IsOverride)
                {
                    string b = "_" + MemberName(p).Trim('`');
                    string dv = InitialValue(p) is { } iv ? Out(Into(iv, p)) : IsOpt(p) ? "nil" : DefaultValue(p.Type);
                    Line("private var " + b + ": " + TypeName(p.Type, IsOpt(p)) + (dv == null ? "" : " = " + dv));
                    Open("override var " + MemberName(p) + ": " + TypeName(p.Type, IsOpt(p))); Line("get { self." + b + " }"); if (p.SetMethod != null || p.OverriddenProperty.SetMethod != null || !p.OverriddenProperty.IsAbstract) Line("set { self." + b + " = newValue }"); Close();
                    return;
                }
                Field(p, d.Initializer?.Value, closed ? "private(set) " : "");
                return;
            }
            string name = MemberName(p);
            if (p.IsAbstract)
            {
                Open(Front(p) + "var " + name + ": " + TypeName(p.Type, IsOpt(p)));
                string stop = "fatalError(\"" + p.Name + " must be overridden\")";
                if (p.SetMethod != null) { Line("get { " + stop + " }"); Line("set { " + stop + " }"); } else Line(stop);
                Close(); return;
            }
            var get = d.AccessorList?.Accessors.FirstOrDefault(a => a.IsKind(SyntaxKind.GetAccessorDeclaration));
            var set = d.AccessorList?.Accessors.FirstOrDefault(a => a.Kind() is SyntaxKind.SetAccessorDeclaration or SyntaxKind.InitAccessorDeclaration);
            Accessors(p, Front(p) + "var " + name, get, set, d.ExpressionBody, d);
        }

        void Accessors(IPropertySymbol p, string head, AccessorDeclarationSyntax get, AccessorDeclarationSyntax set, ArrowExpressionClauseSyntax arrow, SyntaxNode node)
        {
            // A list that is only readable, but is changed through the property: give Swift a way to put it back.
            string back = null;
            if (set == null && Of(p).Mutated && IsValue(p.Type))
            {
                var value = arrow?.Expression ?? get?.ExpressionBody?.Expression ?? (get?.Body?.Statements.Count == 1 ? (get.Body.Statements[0] as ReturnStatementSyntax)?.Expression : null);
                if (value != null && Sym(value) is IFieldSymbol f && IsSource(f)) { MarkMutated(f); back = (f.IsStatic ? TypeName(f.ContainingType) : "self") + "." + MemberName(f); }
                else Issue("syntax", p.Name, node, "Something changes the collection that this property makes. In Swift that would change a copy.", "Change the collection where it is stored.");
            }
            string getter = get == null && arrow == null ? "fatalError(\"" + p.Name + " cannot be read\")" : FunctionBody(p.GetMethod, get?.Body, get?.ExpressionBody ?? arrow, set != null || back != null ? "a property that can be set" : null, null, p);
            string setter = set == null ? back == null ? null : back + " = newValue" : FunctionBody(p.SetMethod, set.Body, set.ExpressionBody, "a property setter", null, p);
            Open(head + ": " + TypeName(p.Type, IsOpt(p)));
            bool throws = Of(p).Throws && setter == null;
            if (setter == null && !throws) Line(getter);
            else
            {
                Open("get" + (throws ? " throws" : "")); Line(getter); Close();
                if (setter != null) { Open((p.ContainingType.IsValueType ? "" : "") + "set"); Line(setter == "" ? "_ = newValue" : setter); Close(); }
            }
            Close();
        }

        void Indexer(IndexerDeclarationSyntax x)
        {
            var p = Model(x).GetDeclaredSymbol(x);
            var get = x.AccessorList?.Accessors.FirstOrDefault(a => a.IsKind(SyntaxKind.GetAccessorDeclaration));
            var set = x.AccessorList?.Accessors.FirstOrDefault(a => a.IsKind(SyntaxKind.SetAccessorDeclaration));
            string head = Front(p) + "subscript(" + Parameters(p.Parameters, false) + ")";
            Accessors(p, head, get, set, x.ExpressionBody, x);
            // A subscript has "->" where a property has ":"
            w.Replace(head + ": ", head + " -> ");
        }

        string Parameters(IEnumerable<IParameterSymbol> ps, bool protocol)
        {
            return string.Join(", ", ps.Select(p =>
            {
                bool opt = IsOpt(p), inout = IsInout(p);
                string type = TypeName(p.Type, opt);
                bool closure = p.Type.TypeKind == TypeKind.Delegate && !opt && !inout;
                string value = "";
                if (p.HasExplicitDefaultValue && !protocol) { var d = DefaultArgument(p); value = " = " + d.S; if (d.Opt) type = TypeName(p.Type, true); }
                else if (p.IsParams && !protocol) value = " = []";
                return "_ " + LocalName(p) + ": " + (inout ? "inout " : "") + (closure && !protocol || closure ? "@escaping " : "") + type + value;
            }));
        }

        string Signature(IMethodSymbol m, bool protocol = false)
        {
            bool task = TaskResult(m.ReturnType, out var r);
            var ret = task ? r : m.ReturnsVoid ? null : m.ReturnType;
            string type = ret == null ? "" : IsIterator(m) ? IteratorType(m) : TypeName(ret, IsOpt(m));
            return "(" + Parameters(m.Parameters, protocol || m.IsOverride) + ")" + (task ? " async" : "") + (Of(m).Throws ? " throws" : "") + (type == "" ? "" : " -> " + type);
        }

        static bool IsIterator(IMethodSymbol m) => m.DeclaringSyntaxReferences.Select(r => r.GetSyntax()).Any(s => s.DescendantNodes(n => n == s || n is not (AnonymousFunctionExpressionSyntax or LocalFunctionStatementSyntax)).OfType<YieldStatementSyntax>().Any());
        string IteratorType(IMethodSymbol m) => "[" + ((m.ReturnType as INamedTypeSymbol)?.TypeArguments.FirstOrDefault() is { } a ? Inner(a) : "Any") + "]";

        string FunctionBody(IMethodSymbol m, BlockSyntax block, ArrowExpressionClauseSyntax arrow, string noThrow, Fn outer, IPropertySymbol property = null)
        {
            var (oldFn, oldPre) = (fn, pre);
            bool task = TaskResult(m.ReturnType, out var r), asyncVoid = m.IsAsync && m.ReturnsVoid;
            fn = new Fn { Owner = this, Symbol = m, Outer = outer, Async = task || asyncVoid, Return = task ? r : m.ReturnsVoid ? null : m.ReturnType, NoThrow = noThrow };
            pre = new();
            string body;
            try
            {
                body = Capture(() =>
                {
                    foreach (var p in m.Parameters.Where(p => !IsInout(p) && (Of(p).Reassigned || Of(p).Mutated) && !p.IsImplicitlyDeclared && m.MethodKind != MethodKind.PropertySet))
                    {
                        if (Copies(p.Type) && Of(p).Mutated) Note(p.Name, p.DeclaringSyntaxReferences[0].GetSyntax(), "This method changes the collection it is given. In Swift it changes a copy, so the caller does not see it.");
                        Line("var " + LocalName(p) + " = " + LocalName(p));
                    }
                    if (m.MethodKind == MethodKind.PropertySet) localNames[m.Parameters.Last()] = "newValue";
                    if (IsIterator(m))
                    {
                        if (block.DescendantNodes().OfType<WhileStatementSyntax>().Any(x => x.Condition.IsKind(SyntaxKind.TrueLiteralExpression) && !x.DescendantNodes().Any(q => q is BreakStatementSyntax or ReturnStatementSyntax or YieldStatementSyntax { Expression: null } or ThrowStatementSyntax)) || block.DescendantNodes().OfType<ForStatementSyntax>().Any(x => x.Condition == null)) Issue(db.Syntax("endless yield"), "endless yield", block);
                        if (db.Syntax("yield") is { } e) Use(e, null);
                        fn.Items = Temp("items");
                        Line("var " + fn.Items + ": " + IteratorType(m) + " = []");
                    }
                    if (block != null) { if (block.Statements.Count == 0) Comments(block.CloseBraceToken.LeadingTrivia); Statements(block.Statements); }
                    else if (arrow != null)
                    {
                        at = arrow;
                        if (Bare(arrow.Expression) is ThrowExpressionSyntax t) ThrowLine(t.Expression);
                        else if (fn.Return == null) { if (task && !m.IsAsync) Return(arrow.Expression); else ExpressionLine(arrow.Expression); }
                        else Return(arrow.Expression);
                    }
                    if (fn.Items != null) Line("return " + fn.Items);
                });
                if (asyncVoid) { if (db.Syntax("async void") is { } e) { at = m.DeclaringSyntaxReferences[0].GetSyntax(); Use(e, null); } body = "Task {\n" + Indent(body) + "\n}"; fn.Throws = false; }
                Record(fn, property ?? (ISymbol)m);
            }
            finally { fn = oldFn; pre = oldPre; }
            return body;
        }

        void Method(MethodDeclarationSyntax d)
        {
            var m = Model(d).GetDeclaredSymbol(d);
            if (m.IsPartialDefinition && m.PartialImplementationPart != null) return;
            if (d.Modifiers.Any(SyntaxKind.ExternKeyword) || d.AttributeLists.SelectMany(a => a.Attributes).Any(a => a.Name.ToString().Contains("DllImport") || a.Name.ToString().Contains("LibraryImport")))
            {
                if (ExternEntry(m) is { Swift: not null } stand)
                {
                    Use(stand, null);
                    string call = stand.Swift;
                    for (int i = 0; i < m.Parameters.Length; i++) call = call.Replace("{" + i + "}", LocalName(m.Parameters[i]));
                    Open("static func " + MemberName(m) + Signature(m)); Line((m.ReturnsVoid ? "" : "return ") + call); Close(); return;
                }
                if (!Of(m).Throws) { Of(m).Throws = true; changed = true; }
                Issue(ExternEntry(m) ?? db.Syntax("extern"), m.Name + " (P/Invoke)", d);
                Open("static func " + MemberName(m) + Signature(m)); Line((m.ReturnsVoid ? "" : "return ") + "try " + Fail(d, m.Name, m.ReturnType).S); Close(); return;
            }
            if (IsToString(m))
            {
                string text = FunctionBody(m, d.Body, d.ExpressionBody, "description", null);
                var b = m.ContainingType.BaseType;
                Open((HasText(b) || b != null && !IsSource(b) && b.SpecialType is not (SpecialType.System_Object or SpecialType.System_ValueType) && db.Type(b)?.Swift != null ? "override " : "") + "var description: String"); Line(text); Close(); return;
            }
            if (m.IsAbstract) { Open(Front(m) + "func " + MemberName(m) + Generics(m.TypeParameters) + Signature(m)); Line("fatalError(\"" + m.Name + " must be overridden\")"); Close(); return; }
            if (m.IsOverride && !Overrides(m) && m.Name is not ("Equals" or "GetHashCode")) Issue("known", "override " + m.Name, d, "The base class does not call this method in Swift, so it never runs by itself.", "Call it where it is needed.");
            if (m.Parameters.Any(p => p.RefKind == RefKind.Out) && m.IsAsync) Issue("syntax", "out", d, "Not possible in an async method.");
            string body = FunctionBody(m, d.Body, d.ExpressionBody, null, null);
            string key = MemberName(m) + "(" + string.Join(",", m.Parameters.Select(p => TypeName(p.Type))) + ")" + (m.IsStatic ? " static" : "");
            Clash(m, d, key);
            if (m.MethodKind == MethodKind.Ordinary && m.Name == "Main" && m.IsStatic) result.Start ??= (Of(m).Throws ? "try " : "") + (TaskResult(m.ReturnType, out _) ? "await " : "") + TypeName(m.ContainingType) + "." + MemberName(m) + "(" + (m.Parameters.Length > 0 ? "[]" : "") + ")";
            if (m.Name == "Main" && m.IsStatic && m.ReturnType.SpecialType == SpecialType.System_Int32) result.Start = result.Start.Contains("_ =") ? result.Start : "_ = " + result.Start;
            Open(Front(m) + (Of(m).Mutating && m.ContainingType.IsValueType ? "mutating " : "") + "func " + MemberName(m) + Generics(m.TypeParameters) + Signature(m));
            if (body != "") Line(body);
            Close();
        }

        /// <summary>Two versions of a method that differ only in int and long, for example, are the same in Swift.</summary>
        void Clash(IMethodSymbol m, SyntaxNode node, string key)
        {
            foreach (var o in m.ContainingType.GetMembers(m.Name).OfType<IMethodSymbol>().Where(o => !SymbolEqualityComparer.Default.Equals(o, m) && o.Parameters.Length == m.Parameters.Length && o.TypeParameters.Length == m.TypeParameters.Length && o.IsStatic == m.IsStatic && !o.IsImplicitlyDeclared))
                if (m.Parameters.Length > 0 && Quiet(() => o.Parameters.Zip(m.Parameters, (a, b) => TypeName(a.Type) == TypeName(b.Type)).All(x => x)) && o.Locations[0].SourceSpan.Start < m.Locations[0].SourceSpan.Start)
                    Issue("syntax", m.Name, node, "Two versions of this method have the same parameter types in Swift.", "Give one of them another name.");
        }

        static readonly HashSet<string> swiftOperators = new() { "+", "-", "*", "/", "%", "==", "!=", "<", ">", "<=", ">=", "&", "|", "^", "!", "~" };
        void Operator(OperatorDeclarationSyntax o)
        {
            var m = Model(o).GetDeclaredSymbol(o);
            string op = o.OperatorToken.Text;
            if (!swiftOperators.Contains(op)) { Issue("syntax", "operator " + op, o, "This operator cannot be defined in Swift.", "Make it a method."); Line("// " + OneLine(o.ToString())); return; }
            string body = FunctionBody(m, o.Body, o.ExpressionBody, null, null);
            Open("static " + (m.Parameters.Length == 1 ? "prefix " : "") + "func " + op + " " + Signature(m).Replace("_ ", "")); Line(body); Close();
        }

        // ---- constructors -------------------------------------------------------------------------------------

        /// <summary>The parameter types of every init of a helper class: "String?,Exception?".</summary>
        IEnumerable<string> HelperInits(string type)
        {
            while (type != null && db.Helpers.TryGetValue(type, out var h))
            {
                foreach (Match m in Regex.Matches(h.Code, @"(?m)^    (?:override )?init\(([^)]*)\)")) yield return string.Join(",", m.Groups[1].Value.Split(',').Where(p => p.Contains(':')).Select(p => Regex.Replace(p.Substring(p.IndexOf(':') + 1), "=.*", "").Trim()));
                var up = Regex.Match(h.Code, @"class " + type + @"\s*:\s*(\w+)");
                type = up.Success ? up.Groups[1].Value : null;
                if (type == "NSObject") yield return "";
            }
        }

        void SuperInit(IMethodSymbol up, SeparatedSyntaxList<ArgumentSyntax>? given, INamedTypeSymbol t)
        {
            if (up == null || up.Parameters.Length == 0 && (given?.Count ?? 0) == 0) { Stmt(Out(new E("super.init()") { Throws = up != null && IsSource(up) && Of(up).Throws })); return; }
            if (IsSource(up))
            {
                if (up.DeclaringSyntaxReferences.Select(r => r.GetSyntax()).OfType<ConstructorDeclarationSyntax>().Any(c => c.Initializer.IsThis())) Issue("syntax", "base(...)", at, "The base constructor calls another one with this(...), and Swift does not allow a subclass to use such a constructor.", "Let base(...) call the full constructor.");
                var args = Arguments(up.OriginalDefinition, Bind(up, given), 0, at);
                Stmt(Out(new E("super.init(" + string.Join(", ", args.Select(a => a.S)) + ")") { Throws = Of(up).Throws }.Plus(args.ToArray()))); return;
            }
            var entry = db.Member(up, "new");
            if (entry?.Swift == null) { Stmt("super.init()"); Stmt(Out(Todo(at, "new " + up.ContainingType.Name, null, entry, up.ContainingType))); return; }
            var made = Apply(entry, entry.Swift, null, null, up, Bind(up, given), at);
            Stmt(Out(made.With(Regex.Replace(made.S, @"^\w+\(", "super.init("))));
        }

        void Constructor(ConstructorDeclarationSyntax c, INamedTypeSymbol t, bool hasBase, bool isStruct)
        {
            var m = Model(c).GetDeclaredSymbol(c);
            if (m.IsStatic) { Issue(db.Syntax("static constructor"), "static " + t.Name + "()", c); Open("static func setUp()"); fn = new Fn { Owner = this, Symbol = m, NoThrow = "a static constructor" }; if (c.Body != null) Statements(c.Body.Statements); Close(); fn = null; return; }
            bool chained = c.Initializer.IsThis();
            int early = Early(c, new HashSet<ISymbol>(SymbolEqualityComparer.Default));
            fn = new Fn { Owner = this, Symbol = m };
            pre.Clear();
            string body = Capture(() =>
            {
                foreach (var p in m.Parameters.Where(p => Of(p).Reassigned || Of(p).Mutated)) { if (Copies(p.Type) && Of(p).Mutated) Note(p.Name, c, "The constructor changes the collection it is given. In Swift it changes a copy, so the caller does not see it."); Line("var " + LocalName(p) + " = " + LocalName(p)); }
                var all = c.Body?.Statements.ToList() ?? new List<StatementSyntax>();
                if (chained)
                {
                    var to = (IMethodSymbol)Sym(c.Initializer);
                    if (to != null) { var args = Arguments(to, Bind(to, c.Initializer.ArgumentList.Arguments), 0, c); Stmt(Out(new E("self.init(" + string.Join(", ", args.Select(a => a.S)) + ")") { Throws = Of(to).Throws }.Plus(args.ToArray()))); }
                    Statements(all);
                }
                else
                {
                    Statements(all.Take(hasBase ? early : 0));
                    at = (SyntaxNode)c.Initializer ?? c;
                    if (hasBase) SuperInit(c.Initializer == null ? t.BaseType.InstanceConstructors.FirstOrDefault(x => x.Parameters.Length == 0) : Sym(c.Initializer) as IMethodSymbol, c.Initializer?.ArgumentList.Arguments, t);
                    Statements(all.Skip(hasBase ? early : 0));
                }
                if (c.ExpressionBody != null) ExpressionLine(c.ExpressionBody.Expression);
                if (c.Body != null && c.Body.Statements.Count == 0) Comments(c.Body.CloseBraceToken.LeadingTrivia);
            });
            Record(fn, m); fn = null;
            string types = string.Join(",", m.Parameters.Select(p => TypeName(p.Type, IsOpt(p))));
            bool over = hasBase && t.BaseType.InstanceConstructors.Any(b => b.DeclaredAccessibility != Reach.Private && b.Parameters.Length == m.Parameters.Length && IsSource(b)
                && !b.DeclaringSyntaxReferences.Select(r => r.GetSyntax()).OfType<ConstructorDeclarationSyntax>().Any(x => x.Initializer.IsThis()) && Quiet(() => string.Join(",", b.Parameters.Select(p => TypeName(p.Type, IsSource(b) && IsOpt(p))))) == types);
            if (hasBase && !IsSource(t.BaseType)) over = HelperInits(db.Type(t.BaseType)?.Swift).Contains(types);
            Open(Access(m) + (over ? "override " : "") + (chained && !isStruct ? "convenience " : "") + "init(" + Parameters(m.Parameters, false) + ")" + (Of(m).Throws ? " throws" : ""));
            if (body != "") Line(body);
            Close();
        }

        // ---- JSON -----------------------------------------------------------------------------------------------

        void Coding(INamedTypeSymbol t, bool isStruct)
        {
            string JsonName(IPropertySymbol p) => p.GetAttributes().FirstOrDefault(a => a.AttributeClass?.Name is "JsonPropertyNameAttribute" or "JsonPropertyAttribute" && a.ConstructorArguments.Length > 0)?.ConstructorArguments[0].Value as string ?? p.Name;
            var ps = Stored(t).OfType<IPropertySymbol>().Where(p => p.DeclaredAccessibility == Reach.Public && !p.GetAttributes().Any(a => a.AttributeClass?.Name == "JsonIgnoreAttribute")).ToList();
            foreach (var p in ps.Where(p => Regex.IsMatch(Quiet(() => TypeName(p.Type)), @"\bAny\b"))) Issue("syntax", p.Name + " as JSON", p.DeclaringSyntaxReferences[0].GetSyntax(), "Swift must know the type to read it from JSON.", "Use JsonElement instead of object.");
            ps.RemoveAll(p => Regex.IsMatch(Quiet(() => TypeName(p.Type)), @"\bAny\b"));
            if (ps.Count == 0) { Issue("syntax", t.Name + " as JSON", at, "This type has no public properties to write or read."); return; }
            foreach (var f in Stored(t).Where(f => !ps.Contains(f, SymbolEqualityComparer.Default) && NeedsValue(f))) MarkNull(f);
            Line("");
            Open("enum CodingKeys: String, CodingKey"); foreach (var p in ps) Line("case " + MemberName(p) + " = " + Quote(JsonName(p))); Close(); Line("");
            Open((isStruct ? "" : "required ") + "init(from decoder: Decoder) throws");
            Line("let values = try decoder.container(keyedBy: CodingKeys.self)");
            foreach (var p in ps)
            {
                string type = TypeName(NotNull(p.Type)), n = MemberName(p);
                bool positional = p.DeclaringSyntaxReferences.Any(r => r.GetSyntax() is ParameterSyntax);
                if (IsOpt(p)) Line("self." + n + " = try values.decodeIfPresent(" + type + ".self, forKey: ." + n + ")");
                else if (positional && DefaultValue(p.Type) is { } d) Line("self." + n + " = try values.decodeIfPresent(" + type + ".self, forKey: ." + n + ") ?? " + d);
                else if (positional || NeedsValue(p)) Line("self." + n + " = try values.decode(" + type + ".self, forKey: ." + n + ")");
                else Line("if let value = try values.decodeIfPresent(" + type + ".self, forKey: ." + n + ") { self." + n + " = value }");
            }
            Close(); Line("");
            Open("func encode(to encoder: Encoder) throws");
            Line("var values = encoder.container(keyedBy: CodingKeys.self)");
            foreach (var p in ps) Line("try values.encode(self." + MemberName(p) + ", forKey: ." + MemberName(p) + ")");
            Close();
        }
    }

    static class SyntaxExtensions
    {
        public static bool IsThis(this ConstructorInitializerSyntax i) => i != null && i.IsKind(SyntaxKind.ThisConstructorInitializer);
    }
}
