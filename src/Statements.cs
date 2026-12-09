using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;

namespace Cs2Swift
{
    public partial class Converter
    {
        /// <summary>The function, closure or property that is being converted.</summary>
        class Fn
        {
            public Converter Owner;
            public ISymbol Symbol;
            public Fn Outer;
            public ITypeSymbol Return;
            public bool Async, Throws, Awaits, Closure;
            public string NoThrow;              // why errors cannot leave this place, for example "a property setter"
            public int Guard;                   // inside this many "do" blocks that catch everything
            public string Items;                // for "yield return": the array that collects the items
            public readonly HashSet<string> Names = new();

            public void MarkMutating()
            {
                if (Closure) { Outer?.MarkMutating(); return; }
                if (Symbol is not IMethodSymbol { MethodKind: MethodKind.Ordinary or MethodKind.ExplicitInterfaceImplementation, IsStatic: false } m || !m.ContainingType.IsValueType) return;
                if (!Owner.Of(m).Mutating) { Owner.Of(m).Mutating = true; Owner.changed = true; }
            }
        }
        Fn fn;
        List<string> pre = new();              // declarations that must come before the statement
        readonly List<Problem> todo = new();   // reported, but not yet marked in the Swift
        readonly Stack<string> caught = new();

        // ---- writing --------------------------------------------------------------------------------------

        /// <summary>The text with "try" and "await" in front, where needed.</summary>
        string Out(E x)
        {
            string front = "";
            if (x.Throws)
            {
                if (fn == null || fn.NoThrow != null && fn.Guard == 0)
                {
                    front = "try! ";
                    if (!x.S.StartsWith("CS.todo(")) Note("error in " + (fn?.NoThrow ?? "a starting value"), at, "If this fails, the app stops. Swift cannot pass an error out of " + (fn?.NoThrow ?? "a starting value") + ".");
                }
                else { front = "try "; if (fn.Guard == 0) fn.Throws = true; }
            }
            if (x.Async)
            {
                if (fn == null || !fn.Async) Issue("syntax", "await", at, "This waits in a place where Swift cannot wait.", "Make the method async.");
                else fn.Awaits = true;
                front += "await ";
            }
            return front + x.S;
        }

        void Flush() { var l = pre.ToList(); pre.Clear(); foreach (var p in l) Line(p); }
        bool Stmt(string s) { Flush(); Line(s); return true; }
        void Open2(string s) { Flush(); Open(s); }
        void Line2(E target, string op, E value) { if (target.S.StartsWith("CS.todo(", StringComparison.Ordinal)) { Stmt("_ = " + Out(target)); Stmt("_ = " + Out(value)); } else if (target.Throws || target.Async) Stmt(Out(new E(target.S + op + value.S).Plus(target, value))); else Stmt(target.S + op + Out(value)); }
        void Hoisted(string s) => pre.Add(s);

        string Temp(string name)
        {
            var top = fn;
            string n = name; int i = 2;
            while (top != null && (!top.Names.Add(n) || top.Symbol != null && Uses(top.Symbol, n))) n = name + i++;
            return n;
        }
        static bool Uses(ISymbol s, string name) => s.DeclaringSyntaxReferences.Any(r => r.GetSyntax().DescendantTokens().Any(t => t.IsKind(SyntaxKind.IdentifierToken) && t.ValueText == name));

        /// <summary>The Swift name for a new local variable. C# allows the same name in places that end up in one Swift block.</summary>
        string Declare(ISymbol s, bool hoisted = false)
        {
            if (localNames.TryGetValue(s, out var had)) return had;
            string n = LocalName(s);
            if (hoisted && fn != null)
            {
                int i = 2; string plain = n;
                while (!fn.Names.Add(n)) n = plain + i++;
            }
            return localNames[s] = n;
        }
        bool NeedsVar(ISymbol s) => Of(s).Mutated || Of(s).Reassigned;

        /// <summary>For "out var x" and "is Type x": declares x before the statement.</summary>
        E Hoist(DeclarationExpressionSyntax d)
        {
            if (d.Designation is not SingleVariableDesignationSyntax v)
            {
                string t = Temp("unused"); var ty = Model(d).GetTypeInfo(d).Type;
                Hoisted("var " + t + ": " + TypeName(ty, HasNoDefault(ty)) + " = " + (DefaultValue(ty) ?? "nil"));
                return new E(t);
            }
            return HoistVariable(v, null);
        }
        E HoistVariable(SingleVariableDesignationSyntax v, ITypeSymbol type)
        {
            var s = Model(v).GetDeclaredSymbol(v);
            type ??= TypeOf(s);
            bool none = HasNoDefault(type);
            if (none) MarkNull(s);
            MarkReassigned(s);
            bool first = !localNames.ContainsKey(s);
            string n = Declare(s, true);
            if (first) Hoisted("var " + n + ": " + TypeName(type, none || IsOpt(s)) + " = " + (none || IsOpt(s) ? "nil" : DefaultValue(type)));
            return new E(n) { Opt = none || IsOpt(s) };
        }

        readonly HashSet<string> commented = new();
        void Comments(SyntaxTriviaList trivia)
        {
            foreach (var t in trivia)
            {
                string s = t.ToFullString();
                if (!commented.Add(t.SyntaxTree?.FilePath + t.SpanStart) && s.Trim() != "") continue;      // "for (...) x(); // text" belongs to both
                if (t.IsKind(SyntaxKind.SingleLineCommentTrivia)) Line(s.TrimEnd());
                else if (t.IsKind(SyntaxKind.MultiLineCommentTrivia)) Line(Regex.Replace(s, @"\r?\n\s*", "\n "));
                else if (t.IsKind(SyntaxKind.SingleLineDocumentationCommentTrivia) || t.IsKind(SyntaxKind.MultiLineDocumentationCommentTrivia))
                {
                    s = Regex.Replace(s, @"(?m)^\s*(///|/\*\*|\*/|\*)\s?", "").Replace("*/", "");
                    s = Regex.Replace(s, "<see(?:also)? cref=\"(?:\\w:)?([^\"]+)\"\\s*/>|<paramref name=\"([^\"]+)\"\\s*/>", "`$1$2`");
                    s = Regex.Replace(s, "<param name=\"([^\"]+)\">", "- Parameter $1: "); s = s.Replace("<returns>", "- Returns: ");
                    s = Regex.Replace(s, @"</?\w[^>]*>", "");
                    foreach (var l in s.Split('\n').Select(l => l.Trim()).Where(l => l != "")) Line("/// " + System.Net.WebUtility.HtmlDecode(l));
                }
                else if (t.IsKind(SyntaxKind.RegionDirectiveTrivia)) Line("// MARK: - " + Regex.Replace(s.Trim(), @"^#\s*region\s*", ""));
            }
        }

        // ---- blocks ---------------------------------------------------------------------------------------

        /// <summary>goto: the labels that can be reached with "break" at this place.</summary>
        readonly Dictionary<ISymbol, string> jumps = new(SymbolEqualityComparer.Default);

        /// <summary>A jump forward becomes "name: do { ... break name ... }" around everything up to the label.</summary>
        bool Jump(List<StatementSyntax> list)
        {
            for (int k = list.Count - 1; k > 0; k--)
            {
                if (list[k] is not LabeledStatementSyntax l || Model(l).GetDeclaredSymbol(l) is not { } label || jumps.ContainsKey(label)) continue;
                bool Goes(StatementSyntax s) => s.DescendantNodesAndSelf().OfType<GotoStatementSyntax>().Any(g => g.Expression is IdentifierNameSyntax n && SymbolEqualityComparer.Default.Equals(Sym(n), label));
                int from = list.FindIndex(Goes);
                if (from < 0 || from >= k || list.Skip(k).Any(Goes)) continue;
                // What is made inside the { } cannot be used after it.
                var made = list.Skip(from).Take(k - from).OfType<LocalDeclarationStatementSyntax>().SelectMany(d => d.Declaration.Variables).Select(v => Model(v).GetDeclaredSymbol(v)).ToList();
                if (list.Skip(k).SelectMany(s => s.DescendantNodes().OfType<IdentifierNameSyntax>()).Any(n => made.Contains(Sym(n), SymbolEqualityComparer.Default))) continue;
                if (list.Skip(from).Take(k - from).SelectMany(s => s.DescendantNodes()).OfType<FinallyClauseSyntax>().Any(x => x.DescendantNodes().OfType<GotoStatementSyntax>().Any())) continue;
                string name = Ident(l.Identifier.ValueText);
                Statements(list.Take(from));
                jumps[label] = name;
                Open(name + ": do");
                Statements(list.Skip(from).Take(k - from));
                Close();
                Statements(list.Skip(k));
                jumps.Remove(label);
                return true;
            }
            return false;
        }

        void Statements(IEnumerable<StatementSyntax> list) { if (list.Any(s => s is LabeledStatementSyntax) && Jump(list.ToList())) return; foreach (var s in list) Statement(s); if (list.LastOrDefault()?.Parent is BlockSyntax b) Comments(b.CloseBraceToken.LeadingTrivia); }
        void Body(StatementSyntax s) { if (s is BlockSyntax b) { if (b.Statements.Count == 0) Comments(b.CloseBraceToken.LeadingTrivia); Statements(b.Statements); } else Statement(s); }

        void Statement(StatementSyntax s)
        {
            var old = at; at = s;
            Comments(s.GetLeadingTrivia());
            if (s is not BlockSyntax) Comments(s.GetTrailingTrivia());
            Safely(s, () => OneStatement(s));
            at = old;
        }

        /// <summary>A mistake in the converter costs one statement, not the whole result.</summary>
        void Safely(SyntaxNode node, Action a)
        {
            var (text, length, depth, f, before, guard, why, count) = (w, w.Length, indent, fn, pre, fn?.Guard ?? 0, fn?.NoThrow, caught.Count);
            try { a(); }
            catch (Exception x) when (x is NullReferenceException or InvalidCastException or ArgumentException or InvalidOperationException or KeyNotFoundException or IndexOutOfRangeException)
            {
                if (Environment.GetEnvironmentVariable("CS2SWIFT_DEBUG") == "1") Console.Error.WriteLine("INTERNAL " + OneLine(node.ToString()) + "\n" + x);
                (w, indent, fn, pre) = (text, depth, f, before);
                w.Length = length; pre.Clear();
                if (f != null) (f.Guard, f.NoThrow) = (guard, why);
                while (caught.Count > count) caught.Pop();
                Issue("syntax", "converter error", node, "The converter itself made a mistake here (" + x.GetType().Name + ").", "Write this line in another way, and send it to Claude to have the converter fixed.");
                if (node is StatementSyntax) Stmt(Out(Fail(node, "converter error", null))); else { Line("// " + OneLine(node.ToString())); pre.Clear(); }
            }
        }

        void OneStatement(StatementSyntax s)
        {
            switch (s)
            {
                case BlockSyntax b: Open("do"); Statements(b.Statements); Close(); break;
                case EmptyStatementSyntax: break;
                case ExpressionStatementSyntax e: ExpressionLine(e.Expression); break;
                case LocalDeclarationStatementSyntax d: Locals(d); break;
                case ReturnStatementSyntax r: Return(r.Expression); break;
                case IfStatementSyntax i: If(i, ""); break;
                case WhileStatementSyntax l: { var c = Val(l.Condition); Open2("while " + Cond(c)); Body(l.Statement); Close(); break; }
                case DoStatementSyntax l:
                {
                    var c = Val(l.Condition);
                    Flush(); Open("repeat"); Body(l.Statement); Close(" while " + Out(c)); break;
                }
                case ForStatementSyntax f: For(f); break;
                case ForEachStatementSyntax f: ForEach(f); break;
                case ForEachVariableStatementSyntax f: ForEachTuple(f); break;
                case BreakStatementSyntax: Line("break"); break;
                case ContinueStatementSyntax: Line("continue"); break;
                case SwitchStatementSyntax w: Switch(w); break;
                case ThrowStatementSyntax t: ThrowLine(t.Expression); break;
                case TryStatementSyntax t: Try(t); break;
                case UsingStatementSyntax u: Using(u); break;
                case LockStatementSyntax l:
                {
                    var x = Val(l.Expression);
                    var e = db.Syntax("lock"); if (e != null) Use(e, null);
                    Flush(); Open("do"); Line("objc_sync_enter(" + Out(x) + ")"); Line("defer { objc_sync_exit(" + x.S + ") }"); Body(l.Statement); Close(); break;
                }
                case YieldStatementSyntax y: if (y.Expression == null) Line("return " + fn.Items); else { var x = Item(y.Expression, (fn.Return as INamedTypeSymbol)?.TypeArguments.FirstOrDefault()); Stmt(fn.Items + ".append(" + Out(x) + ")"); } break;
                case CheckedStatementSyntax c:
                {
                    bool w = wrap; wrap = c.IsKind(SyntaxKind.UncheckedStatement);
                    Open("do"); Statements(c.Block.Statements); Close(); wrap = w; break;
                }
                case LocalFunctionStatementSyntax f: LocalFunction(f); break;
                case LabeledStatementSyntax l: Statement(l.Statement); break;
                case GotoStatementSyntax g:
                    if (g.Expression is IdentifierNameSyntax to && Sym(to) is { } label && jumps.TryGetValue(label, out var jump)) Line("break " + jump); else BadLine(s, "goto");
                    break;
                case FixedStatementSyntax or UnsafeStatementSyntax: BadLine(s, "unsafe"); break;
                default: Issue("syntax", s.Kind().ToString(), s, "The converter does not handle this yet."); Stmt(Out(Fail(s, s.Kind().ToString(), null))); break;
            }
        }

        void BadLine(StatementSyntax s, string name) { Issue(db.Syntax(name), name, s); Stmt(Out(Fail(s, name, null))); }

        /// <summary>A condition. { } at the top level would be read as the start of the block, so closures get ( ) around them.</summary>
        string Cond(E c) => Out(Regex.IsMatch(c.S, @"(^|[^(\w])\{ ") && !c.S.Contains("({") || c.S.Contains("> {") ? c.With("(" + c.S + ")") : c);

        void ExpressionLine(ExpressionSyntax e)
        {
            e = Bare(e);
            switch (e)
            {
                case AssignmentExpressionSyntax a: AssignLine(a); return;
                case PostfixUnaryExpressionSyntax { RawKind: (int)SyntaxKind.PostIncrementExpression or (int)SyntaxKind.PostDecrementExpression } p: StepLine(p.Operand, p.OperatorToken.Text, p); return;
                case PrefixUnaryExpressionSyntax { RawKind: (int)SyntaxKind.PreIncrementExpression or (int)SyntaxKind.PreDecrementExpression } p: StepLine(p.Operand, p.OperatorToken.Text, p); return;
                case ThrowExpressionSyntax t: ThrowLine(t.Expression); return;
            }
            var x = Expr(e);
            var inner = e is AwaitExpressionSyntax w ? Bare(w.Expression) : e;
            var t2 = e is AwaitExpressionSyntax ? Type(e) : Type(Innermost(inner));
            bool used = t2 != null && t2.SpecialType != SpecialType.System_Void && !x.S.StartsWith("Task<") && !x.S.StartsWith("CS.todo(") && !(x.S.StartsWith("print("));
            if (Sym(Innermost(inner)) is IMethodSymbol m && (SymbolEqualityComparer.Default.Equals(m.ReturnType, m.ContainingType) && m.ReturnType.Name is "StringBuilder" || !IsSource(m) && db.Member(m)?.Has("exits") == true || TaskResult(m.ReturnType, out var r) && r == null)) used = false;
            if (x.S == "()") { Flush(); return; }
            Stmt((used ? "_ = " : "") + Out(x));
        }

        void StepLine(ExpressionSyntax target, string op, SyntaxNode node)
        {
            var t = Type(target);
            var x = LValue(target);
            if (x == null || !IsNumber(NotNull(t ?? compilation.GetSpecialType(SpecialType.System_Object))) || x.Opt) { Stmt(Out(Bad(node, op, "The converter does not handle this here yet.", "Write x = x + 1."))); return; }
            if (t.SpecialType == SpecialType.System_Char) { Stmt(x.S + " = CS.char(Int(" + x.S + ".value) " + op[0] + " 1)"); return; }
            Line2(x, " " + op[0] + "= ", new E("1"));
        }

        void Locals(LocalDeclarationStatementSyntax d)
        {
            if (d.Declaration.Type is RefTypeSyntax) { BadLine(d, "ref local"); return; }
            if (d.AwaitKeyword != default) Issue("syntax", "await using", d, "Waiting while something is closed is not converted.");
            foreach (var v in d.Declaration.Variables) Variable(v, d.UsingKeyword != default);
        }

        void Variable(VariableDeclaratorSyntax v, bool dispose)
        {
            var s = (ILocalSymbol)Model(v).GetDeclaredSymbol(v);
            at = v;
            if (v.Initializer == null)
            {
                string n0 = Declare(s), d = DefaultValue(s.Type);
                bool o = IsOpt(s);
                Stmt("var " + n0 + ": " + TypeName(s.Type, o) + (o ? " = nil" : d != null ? " = " + d : ""));
                return;
            }
            var init = v.Initializer.Value;
            var x = Into(init, s);
            string n = Declare(s);
            bool opt = IsOpt(s);
            // Swift knows these types by itself.
            bool clear = !opt && (Bare(init) is LiteralExpressionSyntax && s.Type.SpecialType is SpecialType.System_String or SpecialType.System_Int32 or SpecialType.System_Boolean or SpecialType.System_Double
                || Bare(init) is BaseObjectCreationExpressionSyntax && SymbolEqualityComparer.Default.Equals(Type(init), s.Type) && !x.S.StartsWith("[") && !x.S.StartsWith("(") || init is InterpolatedStringExpressionSyntax
                || s.Type is IErrorTypeSymbol || (s.Type as INamedTypeSymbol)?.IsAnonymousType == true || Regex.IsMatch(x.S, @"^(\[\w+\]|\[\w+: \w+\]|Set<\w+>)\("));
            string type = clear ? "" : ": " + TypeName(s.Type, opt);
            Stmt((NeedsVar(s) ? "var " : "let ") + n + type + " = " + Out(x));
            if (dispose) Dispose(new E(n) { Opt = opt }, s.Type);
        }

        void Dispose(E x, ITypeSymbol t)
        {
            string call = null;
            if (IsSource(t))
            {
                var m = t.GetMembers().Concat(t.BaseType?.GetMembers() ?? default).OfType<IMethodSymbol>().FirstOrDefault(m => PlainName(m) == "Dispose" && m.Parameters.Length == 0);
                if (m != null) call = (Of(m).Throws ? "try? " : "") + x.S + (x.Opt ? "?" : "") + "." + MemberName(m) + "()";
            }
            else if (db.Type(t)?.Dispose is { } d) call = d.Replace("{this}", x.S + (x.Opt ? "?" : ""));
            if (call != null) Line("defer { " + call + " }");
        }

        void Using(UsingStatementSyntax u)
        {
            Open("do");
            if (u.Declaration != null) foreach (var v in u.Declaration.Variables) Variable(v, true);
            else { var x = Val(u.Expression); string n = x.S; if (!Regex.IsMatch(n, @"^[\w.]+$")) { n = Temp("resource"); Stmt("let " + n + " = " + Out(x)); } Dispose(new E(n), Type(u.Expression)); }
            Body(u.Statement);
            Close();
        }

        void Return(ExpressionSyntax e)
        {
            if (e == null) { Line("return"); return; }
            var m = fn.Symbol as IMethodSymbol;
            bool taskReturn = m != null && TaskResult(m.ReturnType, out _) && !m.IsAsync;
            if (taskReturn)
            {
                var v = Await(e);
                if (fn.Return == null) { if (v.S != "()") Stmt(Out(v)); Line("return"); return; }
                Stmt("return " + Out(v)); return;
            }
            // An object can hold null in Swift too: (nil as Any?) as Any, instead of stopping at nil!
            if (fn.Closure && fn.Return?.SpecialType == SpecialType.System_Object && fn.Return.NullableAnnotation != NullableAnnotation.Annotated && (IsNull(e) || Conv(e).Opt))
            { Stmt("return " + Out(IsNull(e) ? Nothing() : Conv(e) is var o ? o.With(o.In(Casting) + " as Any", Casting, false) : null)); return; }
            if (fn.Closure) { var c = Conv(e); Stmt("return " + Out(c.Opt && !IsNullableValue(fn.Return) && fn.Return?.NullableAnnotation != NullableAnnotation.Annotated ? Unwrap(c) : c)); return; }
            var target = m?.AssociatedSymbol ?? fn.Symbol;
            Stmt("return " + Out(Into(e, target)));
        }

        void ThrowLine(ExpressionSyntax e)
        {
            string x;
            E v = null;
            if (e == null) x = caught.Count > 0 ? caught.Peek() : "error"; else { v = Val(e); x = v.S; }
            if (fn.NoThrow != null && fn.Guard == 0)
            {
                Issue("syntax", "throw in " + fn.NoThrow, at, "Swift cannot pass an error out of " + fn.NoThrow + ". The app stops here instead.", "Use a method, such as setAge(_:), that can fail.");
                Stmt("fatalError(\"\\(" + x + ")\")"); return;
            }
            if (fn.Guard == 0) fn.Throws = true;
            Stmt("throw " + (v != null && (v.Throws || v.Async) ? Out(v) : x));
        }

        // ---- if -------------------------------------------------------------------------------------------

        void If(IfStatementSyntax i, string front)
        {
            string cond = BindingCondition(i);
            if (cond == null) { var c = Val(i.Condition); cond = Cond(c); }
            Flush();
            if (front == "") Open("if " + cond); else { indent--; Line("} else if " + cond + " {"); indent++; }
            Body(i.Statement);
            if (i.Else?.Statement is IfStatementSyntax next)
            {
                // Declarations for the next condition cannot stand between "}" and "else".
                int n = pre.Count; var probe = Capture(() => Quiet(() => { var names = new Dictionary<ISymbol, string>(localNames, SymbolEqualityComparer.Default); string b = BindingCondition(next); if (b == null) Val(next.Condition); bool needs = pre.Count > n; pre.RemoveRange(n, pre.Count - n); foreach (var k in localNames.Keys.Except(names.Keys, SymbolEqualityComparer.Default).ToList()) { fn?.Names.Remove(localNames[k]); localNames.Remove(k); } Line(needs ? "y" : "n"); return 0; }));
                Comments(next.GetLeadingTrivia());
                if (probe == "n") { If(next, "else"); return; }
                indent--; Line("} else {"); indent++; If(next, ""); Close(); return;
            }
            if (i.Else != null) { indent--; Line("} else {"); indent++; Body(i.Else.Statement); }
            Close();
        }

        /// <summary>if (x is Dog d &amp;&amp; d.Old) becomes "if let d = x as? Dog, d.old". Null when the condition has no variables like that.</summary>
        string BindingCondition(IfStatementSyntax i)
        {
            var parts = new List<ExpressionSyntax>();
            void Walk(ExpressionSyntax e) { e = Bare(e); if (e is BinaryExpressionSyntax { RawKind: (int)SyntaxKind.LogicalAndExpression } b) { Walk(b.Left); Walk(b.Right); } else parts.Add(e); }
            Walk(i.Condition);
            SingleVariableDesignationSyntax Variable(ExpressionSyntax e, out Entry entry)
            {
                entry = null;
                if (e is IsPatternExpressionSyntax { Pattern: DeclarationPatternSyntax { Designation: SingleVariableDesignationSyntax v } }) return v;
                if (e is InvocationExpressionSyntax c && Sym(c) is IMethodSymbol m && !IsSource(m) && (entry = db.Member(m))?.IfLet != null && c.ArgumentList.Arguments.LastOrDefault()?.Expression is DeclarationExpressionSyntax { Designation: SingleVariableDesignationSyntax o }) return o;
                return null;
            }
            // Only when the variable is not used after the if.
            bool Inside(SingleVariableDesignationSyntax v)
            {
                var s = Model(v).GetDeclaredSymbol(v);
                var scope = i.Ancestors().FirstOrDefault(a => a is MemberDeclarationSyntax or AnonymousFunctionExpressionSyntax) ?? i.SyntaxTree.GetRoot();
                return scope.DescendantNodes().OfType<IdentifierNameSyntax>().Where(n => n.Identifier.ValueText == v.Identifier.ValueText && SymbolEqualityComparer.Default.Equals(Sym(n), s)).All(n => n.SpanStart > v.SpanStart && n.Span.End <= i.Statement.Span.End);
            }
            if (!parts.Any(p => Variable(p, out _) is { } v && Inside(v))) return null;
            var text = new List<string>();
            foreach (var p in parts)
            {
                var v = Variable(p, out var entry);
                if (v == null || !Inside(v)) { text.Add(Cond(Val(p))); continue; }
                var s = Model(v).GetDeclaredSymbol(v);
                string n = Declare(s);
                E x;
                if (entry != null)
                {
                    var c = (InvocationExpressionSyntax)p;
                    var m = (IMethodSymbol)Sym(c);
                    var args = Bind(m, c.ArgumentList.Arguments);
                    x = Apply(entry, entry.IfLet, c.Expression is MemberAccessExpressionSyntax ma ? Receiver(ma) : null, (c.Expression as MemberAccessExpressionSyntax)?.Expression, m, args, c);
                }
                else
                {
                    var e = (IsPatternExpressionSyntax)p;
                    var l = Expr(e.Expression);
                    var t = TypeOf(s);
                    bool same = SymbolEqualityComparer.Default.Equals(NotNull(Type(e.Expression)), t) && l.Opt;
                    x = same ? l : l.With(l.In(Casting) + " as? " + TypeName(t), Casting);
                }
                text.Add((NeedsVar(s) ? "var " : "let ") + n + " = " + Cond(x));
            }
            return string.Join(", ", text);
        }

        // ---- patterns -------------------------------------------------------------------------------------

        E IsPattern(IsPatternExpressionSyntax i)
        {
            var x = Expr(i.Expression);
            if (i.Pattern is RecursivePatternSyntax or BinaryPatternSyntax && !Regex.IsMatch(x.S, @"^[\w.!?]+$"))
            {
                string n = Temp("value");
                if (i.Ancestors().Any(a => a is WhileStatementSyntax w && w.Condition.Span.Contains(i.Span) || a is ForStatementSyntax f && f.Condition?.Span.Contains(i.Span) == true)) return Bad(i, "pattern", "This pattern in a loop condition is not converted.", "Put the value in a variable first.");
                Hoisted("let " + n + ": " + TypeName(Type(i.Expression), x.Opt) + " = " + Out(x));
                x = new E(n) { Opt = x.Opt };
            }
            if (!x.Opt && Mentions(i.Pattern) && Sym(i.Expression) is { } s) MarkNull(s);
            return Pattern(x, Type(i.Expression), i.Pattern);
        }
        static bool Mentions(PatternSyntax p) => p is ConstantPatternSyntax c && IsNull(c.Expression) || p is UnaryPatternSyntax u && Mentions(u.Pattern) || p is BinaryPatternSyntax b && (Mentions(b.Left) || Mentions(b.Right));

        E Pattern(E x, ITypeSymbol t, PatternSyntax p)
        {
            switch (p)
            {
                case ParenthesizedPatternSyntax q: return Pattern(x, t, q.Pattern);
                case DiscardPatternSyntax: return new E("true");
                case ConstantPatternSyntax c:
                {
                    if (IsNull(c.Expression)) return x.With(x.In(Comparison + 1) + " == nil", Comparison, false);
                    if (Sym(c.Expression) is ITypeSymbol ct) return x.With(x.In(Casting) + " is " + TypeName(ct), Casting, false);
                    var v = Conv(c.Expression);
                    if (t?.SpecialType == SpecialType.System_Object) return new E("CS.same(" + x.S + ", " + v.S + ")").Plus(x, v);
                    return new E(x.In(Comparison + 1) + " == " + v.In(Comparison + 1), Comparison).Plus(x, v);
                }
                case TypePatternSyntax y: return x.With(x.In(Casting) + " is " + TypeName(Model(y).GetTypeInfo(y.Type).Type), Casting, false);
                case DeclarationPatternSyntax d:
                {
                    var ty = Model(d).GetTypeInfo(d.Type).Type;
                    if (d.Designation is not SingleVariableDesignationSyntax v) return x.With(x.In(Casting) + " is " + TypeName(ty), Casting, false);
                    var h = HoistVariable(v, ty);
                    return x.With("CS.bind(&" + h.S + ", " + (SymbolEqualityComparer.Default.Equals(ty, t) ? x.S : x.In(Casting) + " as? " + TypeName(ty)) + ")", Primary, false);
                }
                case VarPatternSyntax { Designation: SingleVariableDesignationSyntax vv }: { var h = HoistVariable(vv, t); return x.With("CS.bind(&" + h.S + ", " + x.S + ")", Primary, false); }
                case RelationalPatternSyntax r: { var v = Val(r.Expression); bool o = x.Opt; return o ? new E("CS.lift(" + x.S + ", " + v.S + ", { a, b in a " + r.OperatorToken.Text + " b }) ?? false", Coalesce).Plus(x, v) : new E(x.In(Comparison + 1) + " " + r.OperatorToken.Text + " " + v.In(Comparison + 1), Comparison).Plus(x, v); }
                case UnaryPatternSyntax u: { if (u.Pattern is ConstantPatternSyntax { Expression: var n } && IsNull(n)) return x.With(x.In(Comparison + 1) + " != nil", Comparison, false); var v = Pattern(x, t, u.Pattern); return v.With("!(" + v.S + ")", Prefix); }
                case BinaryPatternSyntax b:
                {
                    var (l, r) = (Pattern(x, t, b.Left), Pattern(x, t, b.Right));
                    bool and = b.IsKind(SyntaxKind.AndPattern);
                    return new E(l.In(and ? And : Or) + (and ? " && " : " || ") + r.In((and ? And : Or) + 1), and ? And : Or).Plus(l, r);
                }
                case RecursivePatternSyntax r when r.PositionalPatternClause == null || (t as INamedTypeSymbol)?.IsTupleType == true:
                {
                    var tests = new List<E>();
                    var self = Unwrap(x);
                    var ty = r.Type == null ? t : Model(r).GetTypeInfo(r.Type).Type;
                    if (r.Type != null && !SymbolEqualityComparer.Default.Equals(ty, t)) { tests.Add(x.With(x.In(Casting) + " is " + TypeName(ty), Casting, false)); self = self.With("(" + self.In(Casting) + " as! " + TypeName(ty) + ")"); }
                    else if (x.Opt) tests.Add(x.With(x.In(Comparison + 1) + " != nil", Comparison, false));
                    if (r.PositionalPatternClause != null) { int k = 0; foreach (var sp in r.PositionalPatternClause.Subpatterns) { var el = ((INamedTypeSymbol)t).TupleElements[k]; tests.Add(Pattern(self.With(self.In(Primary) + "." + k), el.Type, sp.Pattern)); k++; } }
                    foreach (var sp in r.PropertyPatternClause?.Subpatterns ?? default)
                    {
                        var e = sp.ExpressionColon?.Expression ?? sp.NameColon?.Name;
                        if (e is not IdentifierNameSyntax) return Bad(r.Parent, "pattern", "A pattern with a.b inside is not converted.", "Use && and normal comparisons.");
                        var s = Sym(e);
                        if (s == null) { Issue("missing", OneLine((ty == null ? "" : ty.Name + ".") + e), e, "This name is not part of .NET and is not in the opened files.", "Open the file that contains it, or check the spelling."); return Fail(p, "pattern", compilation.GetSpecialType(SpecialType.System_Boolean)); }
                        if (Mentions(sp.Pattern)) MarkNull(s);
                        tests.Add(Pattern(IsSource(s) ? self.With(self.In(Primary) + "." + MemberName(s), Primary, IsOpt(s)) : LibraryValue(s, self, null, e, s.Name), TypeOf(s), sp.Pattern));
                    }
                    if (r.Designation is SingleVariableDesignationSyntax v) { var h = HoistVariable(v, ty); tests.Add(new E("CS.bind(&" + h.S + ", " + self.S + ")")); }
                    tests.RemoveAll(z => z.S == "true");
                    return tests.Count == 0 ? new E("true") : tests.Count == 1 ? tests[0] : new E(string.Join(" && ", tests.Select(z => z.In(And + 1))), And).Plus(tests.ToArray());
                }
            }
            Issue("syntax", "pattern", p, "This kind of pattern is not converted.", "Use && and normal comparisons.");
            return Fail(p, "pattern", compilation.GetSpecialType(SpecialType.System_Boolean));
        }

        /// <summary>The text after "case", when Swift has a direct form for the pattern.</summary>
        string CaseOf(PatternSyntax p, ITypeSymbol t, string subject, bool opt, ExpressionSyntax when)
        {
            string where = null;
            string Where() => when == null ? "" : " where " + Out(Val(when));
            switch (p)
            {
                case ConstantPatternSyntax c when Sym(c.Expression) is not ITypeSymbol && t?.SpecialType != SpecialType.System_Object: return (IsNull(c.Expression) ? "nil" : Val(c.Expression).S) + Where();
                case BinaryPatternSyntax { RawKind: (int)SyntaxKind.OrPattern } b when when == null && Simple(b): return CaseOf(b.Left, t, subject, opt, null) + ", " + CaseOf(b.Right, t, subject, opt, null);
                case DeclarationPatternSyntax { Designation: SingleVariableDesignationSyntax v }:
                {
                    var s = Model(v).GetDeclaredSymbol(v);
                    string n = Declare(s);
                    return (NeedsVar(s) ? "var " : "let ") + n + " as " + TypeName(TypeOf(s)) + Where();
                }
                case DiscardPatternSyntax when when == null: return null;
                case VarPatternSyntax { Designation: SingleVariableDesignationSyntax v2 }: { var s = Model(v2).GetDeclaredSymbol(v2); if (opt) MarkNull(s); return "let " + Declare(s) + Where(); }
                case TypePatternSyntax or ConstantPatternSyntax or DeclarationPatternSyntax when TypeIn(p) is { } ty: return "is " + TypeName(ty) + Where();
            }
            int hoists = pre.Count;
            var test = Pattern(new E(subject) { Opt = opt }, t, p);
            if (when != null) { var w = Val(when); test = test.S == "true" ? w : new E(test.In(And) + " && " + w.In(And + 1), And).Plus(test, w); }
            where = Out(test);
            return "_ where " + where;
        }
        static bool Simple(PatternSyntax p) => p is ConstantPatternSyntax || p is BinaryPatternSyntax { RawKind: (int)SyntaxKind.OrPattern } b && Simple(b.Left) && Simple(b.Right);
        ITypeSymbol TypeIn(PatternSyntax p) => p switch { TypePatternSyntax t => Model(p).GetTypeInfo(t.Type).Type, DeclarationPatternSyntax d => Model(p).GetTypeInfo(d.Type).Type, ConstantPatternSyntax c => Sym(c.Expression) as ITypeSymbol, _ => null };

        // ---- switch ---------------------------------------------------------------------------------------

        (string Name, E X) Subject(ExpressionSyntax e, bool needed)
        {
            var x = Expr(e);
            if (!needed || Regex.IsMatch(x.S, @"^[\w.]+$")) return (x.S, x);
            string n = Temp("value");
            Stmt("let " + n + ": " + TypeName(Type(e), x.Opt) + " = " + Out(x));
            return (n, new E(n) { Opt = x.Opt });
        }

        void Switch(SwitchStatementSyntax s)
        {
            var labels = s.Sections.SelectMany(x => x.Labels).OfType<CasePatternSwitchLabelSyntax>().ToList();
            var t = Type(s.Expression) ?? Model(s.Expression).GetTypeInfo(s.Expression).ConvertedType;
            var (name, x) = Subject(s.Expression, labels.Count > 0);
            if (!x.Opt && (s.Sections.SelectMany(q => q.Labels).OfType<CaseSwitchLabelSyntax>().Any(l => IsNull(l.Value)) || labels.Any(l => Mentions(l.Pattern))) && Sym(s.Expression) is { } sy) MarkNull(sy);
            // Work out the labels first: they may need declarations before the switch.
            var cases = s.Sections.Select(sec => (Sec: sec, Labels: sec.Labels.Where(l => l is not DefaultSwitchLabelSyntax).Select(l => { at = l; return l is CaseSwitchLabelSyntax c ? Val2(c.Value) : CaseOf(((CasePatternSwitchLabelSyntax)l).Pattern, t, name, x.Opt, ((CasePatternSwitchLabelSyntax)l).WhenClause?.Condition); }).ToList(), Default: sec.Labels.Any(l => l is DefaultSwitchLabelSyntax))).ToList();
            foreach (var g in s.DescendantNodes().OfType<GotoStatementSyntax>().Where(g => !g.IsKind(SyntaxKind.GotoStatement))) { }
            Flush();
            Line("switch " + Cond(x) + " {");
            foreach (var (sec, texts, isDefault) in cases.OrderBy(c => c.Default ? 1 : 0))
            {
                foreach (var l in sec.Labels) Comments(l.GetLeadingTrivia());
                Line(isDefault || texts.Contains(null) ? "default:" : "case " + string.Join(", ", texts) + ":");
                indent++;
                var body = sec.Statements.Count == 1 && sec.Statements[0] is BlockSyntax b ? b.Statements.ToList() : sec.Statements.ToList();
                if (body.LastOrDefault() is BreakStatementSyntax && body.Count > 1) body.RemoveAt(body.Count - 1);
                Statements(body);
                if (body.Count == 0 || body.All(q => q is LocalFunctionStatementSyntax or EmptyStatementSyntax)) Line("break");
                indent--;
            }
            if (!cases.Any(c => c.Default || c.Labels.Contains(null))) { Line("default:"); Line("    break"); }
            Line("}");
        }
        string Val2(ExpressionSyntax e) => IsNull(e) ? "nil" : Val(e).S;

        E SwitchValue(SwitchExpressionSyntax s)
        {
            var t = Model(s).GetTypeInfo(s).Type ?? Model(s).GetTypeInfo(s).ConvertedType;
            var st = Type(s.GoverningExpression) ?? Model(s.GoverningExpression).GetTypeInfo(s.GoverningExpression).ConvertedType;
            var outer = fn;
            var inner = new Fn { Owner = this, Symbol = outer?.Symbol, Outer = outer, Closure = true, Async = outer?.Async ?? false, Return = t };
            var oldPre = pre; pre = new();
            fn = inner;
            bool opt = false;
            string body;
            try
            {
                body = Capture(() =>
                {
                    var (name, x) = Subject(s.GoverningExpression, true);
                    if (!x.Opt && s.Arms.Any(a => Mentions(a.Pattern)) && Sym(s.GoverningExpression) is { } sy) MarkNull(sy);
                    var arms = s.Arms.Select(a => { at = a; return (Text: CaseOf(a.Pattern, st, name, x.Opt, a.WhenClause?.Condition), Arm: a); }).ToList();
                    Flush();
                    Line("switch " + Cond(x) + " {");
                    foreach (var (text, arm) in arms)
                    {
                        Line(text == null ? "default:" : "case " + text + ":");
                        indent++;
                        if (Bare(arm.Expression) is ThrowExpressionSyntax th) ThrowLine(th.Expression);
                        else { var v = Conv(arm.Expression); opt |= v.Opt; Stmt("return " + Out(v)); }
                        indent--;
                    }
                    if (!arms.Any(a => a.Text == null)) { Line("default:"); Line("    throw InvalidOperationException(\"No case of the switch fits.\")"); fn.Throws = true; }
                    Line("}");
                });
            }
            finally { fn = outer; pre = oldPre; }
            return new E("({ () " + (inner.Awaits ? "async " : "") + (inner.Throws ? "throws " : "") + "-> " + TypeName(t, opt) + " in\n" + Indent(body) + "\n})()") { Throws = inner.Throws, Async = inner.Awaits, Opt = opt || IsNullableValue(t) };
        }

        // ---- loops ----------------------------------------------------------------------------------------

        void For(ForStatementSyntax f)
        {
            if (Counting(f) is { } range)
            {
                var v = f.Declaration.Variables[0];
                Open2("for " + Declare(Model(v).GetDeclaredSymbol(v)) + " in " + range); Body(f.Statement); Close(); return;
            }
            Open("do");
            if (f.Declaration != null) foreach (var v in f.Declaration.Variables) { MarkReassigned(Model(v).GetDeclaredSymbol(v)); Variable(v, false); }
            foreach (var i in f.Initializers) ExpressionLine(i);
            var c = f.Condition == null ? new E("true") : Val(f.Condition);
            string steps = Capture(() => { foreach (var i in f.Incrementors) ExpressionLine(i); });
            bool own = f.Declaration != null && f.Incrementors.Count > 0 && !steps.Contains('\n') && !Regex.IsMatch(steps, @"\b(try|await)\b") && !f.Statement.DescendantNodes().OfType<AnonymousFunctionExpressionSyntax>().Any();
            if (f.Incrementors.Count == 0) { Open2("while " + Cond(c)); Body(f.Statement); Close(); }
            else if (own) { Open2("while " + Cond(c)); Line("defer { " + steps + " }"); Body(f.Statement); Close(); }
            else
            {
                // The step must run before the next check, also after "continue", but not after "break".
                string first = Temp("first");
                Stmt("var " + first + " = true");
                Open("while true"); Line("if " + first + " { " + first + " = false } else {"); indent++; Line(steps); Close();
                if (f.Condition != null) Line("if !(" + Out(c) + ") { break }");
                Body(f.Statement); Close();
            }
            Close();
        }

        /// <summary>for (int i = 0; i &lt; n; i++) as a Swift range, if nothing in the loop changes i or n.</summary>
        string Counting(ForStatementSyntax f)
        {
            if (f.Declaration?.Variables.Count != 1 || f.Declaration.Variables[0].Initializer == null || f.Incrementors.Count != 1 || Bare(f.Condition ?? f.Declaration.Variables[0].Initializer.Value) is not BinaryExpressionSyntax c) return null;
            var v = f.Declaration.Variables[0];
            var s = (ILocalSymbol)Model(v).GetDeclaredSymbol(v);
            if (s.Type.SpecialType is not (SpecialType.System_Int32 or SpecialType.System_Int64) || Bare(c.Left) is not IdentifierNameSyntax l || !SymbolEqualityComparer.Default.Equals(Sym(l), s)) return null;
            var (step, down) = f.Incrementors[0] switch
            {
                PostfixUnaryExpressionSyntax p when p.Operand.ToString() == s.Name => ("1", p.IsKind(SyntaxKind.PostDecrementExpression)),
                PrefixUnaryExpressionSyntax p when p.Operand.ToString() == s.Name => ("1", p.IsKind(SyntaxKind.PreDecrementExpression)),
                AssignmentExpressionSyntax a when a.Left.ToString() == s.Name && a.Kind() is SyntaxKind.AddAssignmentExpression or SyntaxKind.SubtractAssignmentExpression && a.Right is LiteralExpressionSyntax { Token.Value: int n } && n > 0 => (n.ToString(), a.IsKind(SyntaxKind.SubtractAssignmentExpression)),
                _ => (null, false)
            };
            if (step == null) return null;
            bool through = c.Kind() is SyntaxKind.LessThanOrEqualExpression or SyntaxKind.GreaterThanOrEqualExpression;
            if (c.Kind() is not (SyntaxKind.LessThanExpression or SyntaxKind.LessThanOrEqualExpression) && !down || c.Kind() is not (SyntaxKind.GreaterThanExpression or SyntaxKind.GreaterThanOrEqualExpression) && down) return null;
            if (Assigns(f.Statement, s.Name) || Steps(f.Statement, s.Name)) return null;
            if (!Steady(c.Right, f.Statement)) return null;
            if (Type(c.Right) is not { } rt || rt.SpecialType is not (SpecialType.System_Int32 or SpecialType.System_Int64)) return null;
            var (from, to) = (Val(v.Initializer.Value), Val(c.Right));
            if (from.Throws || to.Throws || from.Async || to.Async || to.S.Contains("{")) return null;
            if (!down && step == "1")
            {
                bool numbers = int.TryParse(from.S, out int a) && int.TryParse(to.S, out int b) && a <= b;
                if (numbers || from.S == "0" && !through && to.S.EndsWith(".count")) return from.S + (through ? "..." : "..<") + to.S;
            }
            return "stride(from: " + from.S + ", " + (through ? "through: " : "to: ") + to.S + ", by: " + (down ? "-" : "") + step + ")";
        }
        static bool Steps(SyntaxNode n, string name) => n.DescendantNodes().Any(x => x is PostfixUnaryExpressionSyntax p && p.Operand.ToString() == name || x is PrefixUnaryExpressionSyntax q && q.Operand.ToString() == name && q.Kind() is SyntaxKind.PreIncrementExpression or SyntaxKind.PreDecrementExpression);

        /// <summary>Does this have the same value in every round of the loop?</summary>
        bool Steady(ExpressionSyntax e, StatementSyntax body)
        {
            e = Bare(e);
            switch (e)
            {
                case LiteralExpressionSyntax: return true;
                case BinaryExpressionSyntax b: return Steady(b.Left, body) && Steady(b.Right, body);
                case IdentifierNameSyntax n: return Sym(n) is ILocalSymbol or IParameterSymbol or IFieldSymbol { IsConst: true } && !Assigns(body, n.ToString()) && !Steps(body, n.ToString());
                case MemberAccessExpressionSyntax m when m.Name.Identifier.ValueText is "Length" or "Count" && Bare(m.Expression) is IdentifierNameSyntax id:
                {
                    if (Sym(id) is not (ILocalSymbol or IParameterSymbol) && !(Sym(id) is IFieldSymbol { IsReadOnly: true } && Type(id) is IArrayTypeSymbol)) return false;
                    if (Assigns(body, id.ToString())) return false;
                    if (Type(id) is IArrayTypeSymbol || Type(id)?.SpecialType == SpecialType.System_String) return true;
                    // A list: nothing in the loop may call one of its methods that change it, or hand it to someone else.
                    return !body.DescendantNodes().OfType<IdentifierNameSyntax>().Any(x => x.Identifier.ValueText == id.Identifier.ValueText && !(x.Parent is ElementAccessExpressionSyntax || x.Parent is MemberAccessExpressionSyntax { Name.Identifier.ValueText: "Count" or "Contains" or "IndexOf" }));
                }
            }
            return false;
        }

        void ForEach(ForEachStatementSyntax f)
        {
            if (f.AwaitKeyword != default) { BadLine(f, "await foreach"); return; }
            var s = (ILocalSymbol)Model(f).GetDeclaredSymbol(f);
            var info = Model(f).GetForEachStatementInfo(f);
            if (info.ElementType?.SpecialType == SpecialType.System_Object && s.Type.SpecialType == SpecialType.System_Object && Type(f.Expression) is { } ft && ft is not IArrayTypeSymbol && db.Type(ft)?.Has("nullitems") == true) MarkNull(s);
            string n = Declare(s);
            string source = Source(f.Expression);
            bool cast = info.ElementType != null && !SymbolEqualityComparer.Default.Equals(info.ElementType, s.Type);
            if (cast)
            {
                string item = Temp("item");
                Open2("for " + item + " in " + source);
                // foreach (string a in list) where a can be null: String?, and a null item stays null.
                if (IsOpt(s) && !IsNumber(s.Type) && !s.Type.IsValueType) Line((NeedsVar(s) ? "var " : "let ") + n + ": " + TypeName(s.Type, true) + " = " + item + " as! " + TypeName(s.Type, true));
                else Line((NeedsVar(s) ? "var " : "let ") + n + " = " + (IsNumber(info.ElementType) && IsNumber(s.Type) ? Number(new E(item), info.ElementType, s.Type, true).S : TypeName(Type(f.Expression)) == "[" + TypeName(s.Type) + "]" ? item : item + " as! " + TypeName(s.Type)));
            }
            else if (IsOpt(s) && !(TypeName(Type(f.Expression) ?? s.Type) ?? "").EndsWith("?]"))
            {
                // The code treats the item as something that can be null, so it gets an optional type.
                string item = Temp("item");
                Open2("for " + item + " in " + source);
                Line((NeedsVar(s) ? "var " : "let ") + n + ": " + TypeName(s.Type, true) + " = " + item);
            }
            else Open2("for " + (NeedsVar(s) ? "var " : "") + n + " in " + source);
            Body(f.Statement);
            Close();
        }

        string Source(ExpressionSyntax e)
        {
            var x = Unwrap(Expr(e));
            var t = Type(e);
            if (t != null && IsSource(t)) { var g = t.GetMembers("GetEnumerator").Concat(t.AllInterfaces.SelectMany(i => i.GetMembers("GetEnumerator"))).OfType<IMethodSymbol>().FirstOrDefault(); if (g != null && IsSource(g)) x = x.With(x.In(Primary) + "." + MemberName(g) + "()").Plus(new E("") { Throws = Of(g).Throws }); }
            else if (t?.SpecialType == SpecialType.System_String) x = x.With(x.In(Primary) + ".unicodeScalars");
            else if (t != null && t is not IArrayTypeSymbol && db.Type(t) is { } entry && entry.Swift != null && Regex.IsMatch(entry.Swift, @"^\[.*: ") && db.Syntax("foreach dictionary") is { } note) { Use(note, null); }
            if (t != null && db.Type(t)?.Array is { } array && array.StartsWith("{this}.")) x = ToArray(x, t);
            return Cond(x);
        }

        void ForEachTuple(ForEachVariableStatementSyntax f)
        {
            var vars = f.Variable is DeclarationExpressionSyntax { Designation: ParenthesizedVariableDesignationSyntax p } ? p.Variables.ToList() : f.Variable is TupleExpressionSyntax t ? t.Arguments.Select(a => (a.Expression as DeclarationExpressionSyntax)?.Designation).ToList() : null;
            if (vars == null || vars.Any(v => v is not SingleVariableDesignationSyntax and not DiscardDesignationSyntax)) { Stmt(Out(Bad(f, "foreach", "Taking items apart this way is not converted."))); return; }
            Open2("for (" + string.Join(", ", vars.Select(v => v is SingleVariableDesignationSyntax s ? Declare(Model(s).GetDeclaredSymbol(s)) : "_")) + ") in " + Source(f.Expression));
            Body(f.Statement);
            Close();
        }

        // ---- try ------------------------------------------------------------------------------------------

        void Try(TryStatementSyntax t)
        {
            if (t.Finally != null)
            {
                Open("do");
                var f = fn; var (why, guard) = (f.NoThrow, f.Guard);
                bool wasAsync = f.Async;
                f.NoThrow = "a finally block"; f.Guard = 0; f.Async = false;
                string body = Capture(() => Statements(t.Finally.Block.Statements));
                f.NoThrow = why; f.Guard = guard; f.Async = wasAsync;
                Open("defer"); if (body != "") Line(body); Close();
            }
            if (t.Catches.Count == 0) { Statements(t.Block.Statements); Close(); return; }
            bool IsAll(CatchClauseSyntax c) => c.Filter == null && (c.Declaration == null || Model(c).GetTypeInfo(c.Declaration.Type).Type is { Name: "Exception" } x && !IsSource(x));
            bool all = t.Catches.Any(IsAll);
            Open("do");
            if (all) fn.Guard++;
            Statements(t.Block.Statements);
            if (all) fn.Guard--; else fn.Throws |= fn.Guard == 0 && fn.NoThrow == null;
            foreach (var c in t.Catches)
            {
                at = c;
                var type = c.Declaration == null ? null : Model(c).GetTypeInfo(c.Declaration.Type).Type;
                bool any = type == null || type.Name == "Exception" && !IsSource(type);
                var v = c.Declaration == null || c.Declaration.Identifier.IsKind(SyntaxKind.None) ? null : Model(c).GetDeclaredSymbol(c.Declaration);
                bool used = v != null && c.Block.DescendantNodes().OfType<IdentifierNameSyntax>().Any(n => SymbolEqualityComparer.Default.Equals(Sym(n), v));
                if (type != null && db.Syntax("catch " + type.Name) is { } never)
                {
                    if (Mentions("new " + type.Name) || Mentions("Convert.")) Note("catch (" + type.Name + ")", c.Declaration, "This catches the ones that the program or a Convert method throws. " + never.Unsupported);
                    else Issue(never, "catch (" + type.Name + ")", c.Declaration);
                }
                else if (any && db.Syntax("catch") is { } note) Use(note, null);
                string name = v == null ? "error" : LocalName(v), filter = "";
                if (c.Filter != null)
                {
                    if (any && v != null) localNames[v] = "CS.exception(error)";
                    var e = Val(c.Filter.FilterExpression);
                    if (e.Throws || e.Async) Issue("syntax", "when", c.Filter, "This check can fail, which Swift does not allow here.", "Check it inside the catch.");
                    filter = " where " + e.S;
                    if (any && v != null) localNames.Remove(v);
                }
                indent--;
                if (!any && !used && filter == "" && !c.Block.DescendantNodes().OfType<ThrowStatementSyntax>().Any(x => x.Expression == null)) Line("} catch is " + TypeName(type) + " {");
                else Line(any ? filter == "" ? "} catch {" : "} catch let error" + filter + " {" : "} catch let " + (v != null && (used || filter != "") ? name : filter == "" ? "error" : name) + " as " + TypeName(type) + filter + " {");
                indent++;
                if (any && used) Line("let " + name + " = CS.exception(error)");
                caught.Push(any || v == null || !used && filter == "" ? "error" : name);
                Statements(c.Block.Statements);
                caught.Pop();
            }
            Close();
            if (t.Finally != null) Close();
        }

        // ---- functions inside functions ---------------------------------------------------------------------

        void LocalFunction(LocalFunctionStatementSyntax f)
        {
            var m = (IMethodSymbol)Model(f).GetDeclaredSymbol(f);
            var outer = fn;
            string body = FunctionBody(m, f.Body, f.ExpressionBody, null, outer);
            Open("func " + Declare(m) + Generics(m.TypeParameters) + Signature(m));
            if (body != "") Line(body);
            Close();
        }
    }
}
