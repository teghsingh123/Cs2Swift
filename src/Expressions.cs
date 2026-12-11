using System;
using System.Collections.Generic;
using System.Collections.Immutable;
using System.Globalization;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;

namespace Cs2Swift
{
    public partial class Converter
    {
        /// <summary>A piece of Swift: its text, how tightly it binds, and whether it can fail, must be awaited or is an optional.</summary>
        class E
        {
            public string S;
            public int P = Primary;
            public bool Throws, Async, Opt, Literal;
            /// <summary>A static field declared with ! (no starting value): in "\( )" Swift shows it as Optional(...).</summary>
            public bool Bang;
            public E(string s, int p = Primary) { S = s; P = p; }
            public E With(string s, int p = Primary, bool? opt = null) => new(s, p) { Throws = Throws, Async = Async, Opt = opt ?? Opt };
            public E Plus(params E[] others) { foreach (var o in others.Where(o => o != null)) { Throws |= o.Throws; Async |= o.Async; } return this; }
            public string In(int min) => P < min ? "(" + S + ")" : S;
        }
        // How tightly Swift operators bind. Not the same order as in C#.
        const int Primary = 20, Prefix = 19, Shift = 16, Times = 15, Add = 14, Casting = 12, Coalesce = 11, Comparison = 10, And = 8, Or = 7, Ternary = 5, Assign = 3, Lowest = 0;

        SemanticModel Model(SyntaxNode n) => models[n.SyntaxTree];
        ISymbol Sym(SyntaxNode n) => Model(n).GetSymbolInfo(n).Symbol;
        ITypeSymbol Type(SyntaxNode n) => n is ExpressionSyntax e ? Model(n).GetTypeInfo(e).Type : null;
        static ExpressionSyntax Bare(ExpressionSyntax e) { while (e is ParenthesizedExpressionSyntax p) e = p.Expression; return e; }
        static bool IsNull(ExpressionSyntax e) => Bare(e).IsKind(SyntaxKind.NullLiteralExpression);

        static string Quote(string s)
        {
            var sb = new StringBuilder("\"");
            foreach (char c in s)
                switch (c)
                {
                    case '"': sb.Append("\\\""); break;
                    case '\\': sb.Append("\\\\"); break;
                    case '\n': sb.Append("\\n"); break;
                    case '\r': sb.Append("\\r"); break;
                    case '\t': sb.Append("\\t"); break;
                    case '\0': sb.Append("\\0"); break;
                    default: if (c < ' ' || c == 0x7f || c >= 0xE000 && c <= 0xF8FF || c == 0xFEFF || c >= 0x2028 && c <= 0x2029) sb.Append("\\u{" + ((int)c).ToString("X") + "}"); else sb.Append(c); break;
                }
            return sb.Append('"').ToString();
        }

        static E Constant(object v, ITypeSymbol t)
        {
            E L(string s, int p = Primary) => new(s, s.StartsWith("-") ? Prefix : p) { Literal = true };
            if (v == null) return new E("nil") { Opt = true };
            switch (v)
            {
                case string s: return L(Quote(s));
                case char c: return char.IsSurrogate(c) ? new E("CS.char(" + (int)c + ")") : L(Quote(c.ToString()));
                case bool b: return L(b ? "true" : "false");
                case double d:
                    if (double.IsNaN(d)) return L("Double.nan");
                    if (double.IsInfinity(d)) return L(d > 0 ? "Double.infinity" : "-Double.infinity");
                    string r = d.ToString("R", CultureInfo.InvariantCulture);
                    return L(Regex.IsMatch(r, @"^-?\d+$") ? r + ".0" : r);
                case float f: return L(f.ToString("R", CultureInfo.InvariantCulture) is var q && Regex.IsMatch(q, @"^-?\d+$") ? q + ".0" : q);
                case decimal m: return m == Math.Truncate(m) && Math.Abs(m) < long.MaxValue ? L(Math.Truncate(m).ToString(CultureInfo.InvariantCulture)) : L("Decimal(string: \"" + m.ToString(CultureInfo.InvariantCulture) + "\")!");
                default: return L(Convert.ToString(v, CultureInfo.InvariantCulture));
            }
        }

        // ---- using a value somewhere -----------------------------------------------------------------------

        /// <summary>The expression as the type C# converts it to at this place.</summary>
        E Conv(ExpressionSyntax e)
        {
            var info = Model(e).GetTypeInfo(e);
            var conv = Model(e).GetConversion(e);
            var x = Expr(e);
            if (conv.IsUserDefined && conv.MethodSymbol != null) return UserConversion(conv.MethodSymbol, x, e);
            return Change(x, info.Type, info.ConvertedType, e, false);
        }

        E UserConversion(IMethodSymbol m, E x, SyntaxNode node)
        {
            if (IsSource(m)) return new E(TypeName(m.ContainingType) + "." + ConversionName(m) + "(" + Unwrap(x).S + ")") { Throws = Of(m).Throws, Opt = IsOpt(m) }.Plus(x);
            var entry = db.Member(m);
            return entry?.Swift != null ? Apply(entry, entry.Swift, null, null, m, new List<Arg> { new() { Raw = x } }, node) : Todo(node, m.ContainingType.Name + " conversion", m.ReturnType, entry);
        }
        static string ConversionName(IMethodSymbol m) => "to" + char.ToUpper(m.ReturnType.Name[0]) + m.ReturnType.Name.Substring(1) + "From" + m.Parameters[0].Type.Name;

        /// <summary>The expression, with "!" if it is an optional. Like C#, the program stops there if it is null.</summary>
        E Val(ExpressionSyntax e) => IsNull(e) && Model(e).GetTypeInfo(e).ConvertedType?.SpecialType == SpecialType.System_Object ? Nothing() : Unwrap(Conv(e));

        /// <summary>null as one of the items of a list of objects. From then on a check for null must look inside the object.</summary>
        E Nothing() { if (!objectNulls) { objectNulls = true; changed = true; } return new E("(nil as Any?) as Any", Casting); }
        bool objectNulls;
        bool LooksInside(ExpressionSyntax e) => objectNulls && Type(e)?.SpecialType == SpecialType.System_Object;
        /// <summary>The expression as an item of a collection, which can be null when they are objects.</summary>
        E Item(ExpressionSyntax e, ITypeSymbol item)
        {
            if (item != null && item.SpecialType != SpecialType.System_Object || IsNull(e)) return Val(e);
            var x = Conv(e);
            return !x.Opt ? x : Nothing() is var _ ? x.With(x.In(Casting) + " as Any", Casting, false) : x;
        }
        static E Unwrap(E x) => x.Opt ? x.With(x.In(Primary) + "!", Primary, false) : x;

        /// <summary>The expression, to be stored in this variable, property or parameter, or returned from this method.</summary>
        E Into(ExpressionSyntax e, ISymbol target)
        {
            var x = Conv(e);
            CopyNote(e, target);
            // From a static field with "!" that may still be empty: the local starts as null in C#, so it must be optional.
            if (!x.Opt && IsBang(Sym(Bare(e))) && target is ILocalSymbol && IsSource(target) && !IsOpt(target) && !(TypeOf(target)?.IsValueType ?? false)) { MarkNull(target); return x; }
            if (!x.Opt || target == null || IsOpt(target)) return x;
            if (IsSource(target) && !(TypeOf(target)?.IsValueType ?? false) && (IsNull(e) || !KnownNotNull(e))) { MarkNull(target); return x; }
            return Unwrap(x);
        }

        void CopyNote(ExpressionSyntax e, ISymbol target)
        {
            e = Bare(e);
            if (target == null || !Copies(Type(e)) || e is not (IdentifierNameSyntax or MemberAccessExpressionSyntax or ElementAccessExpressionSyntax)) return;
            var from = e is ElementAccessExpressionSyntax el ? Sym(el.Expression) : Sym(e);
            if (from == null || !(from is ILocalSymbol or IParameterSymbol or IFieldSymbol or IPropertySymbol) || target is IMethodSymbol) return;
            bool mine = IsSource(target) && Of(target).Mutated && !IsInout(target), theirs = IsSource(from) && Of(from).Mutated;
            if (mine || theirs && target is not IParameterSymbol)
                Note("copied collection", e, "Swift copies the collection here. In C# both names mean the same collection, so later changes to one show in the other; in Swift they do not.");
        }

        E Change(E x, ITypeSymbol from, ITypeSymbol to, SyntaxNode node, bool cast)
        {
            if (from == null || to == null || from.SpecialType == SpecialType.System_Void || SymbolEqualityComparer.Default.Equals(from, to)) return x;
            var (f, t) = (NotNull(from), NotNull(to));
            if (x.Opt && x.S != "nil" && IsNumber(f) && IsNumber(t) && Number(new E("v"), f, t, cast).S != "v") return x.With(x.In(Primary) + ".map({ v in " + Number(new E("v"), f, t, cast).S + " })");
            if (IsNumber(f) && IsNumber(t))
            {
                // 1 / 2 is 0 in C#, but Double(1 / 2) is 0.5 in Swift, so calculated constants are written as their value.
                if (node is ExpressionSyntax c && Bare(c) is not (IdentifierNameSyntax or MemberAccessExpressionSyntax) && Model(c).GetConstantValue(c) is { HasValue: true, Value: not null } k && Fold(k.Value, t) is { } folded) return folded;
                return Number(x, f, t, cast);
            }
            if (t.SpecialType == SpecialType.System_Object || t.TypeKind == TypeKind.TypeParameter || t.TypeKind == TypeKind.Interface && x.Literal)
            {
                if (x.Literal && f.SpecialType is not (SpecialType.System_String or SpecialType.System_Int32 or SpecialType.System_Int64 or SpecialType.System_Double or SpecialType.System_Boolean)) return x.With("(" + x.S + " as " + TypeName(f) + ")");
                return x;
            }
            if (ToArray(x, f) is { } array && (t is IArrayTypeSymbol || t.TypeKind == TypeKind.Interface && db.Type(t)?.Swift?.StartsWith("[{T0}]") == true)) return array;
            return x;
        }

        /// <summary>A Set, dictionary or string as an array of its items; null when it is an array already.</summary>
        E ToArray(E x, ITypeSymbol t)
        {
            var a = t == null || IsSource(t) || t is IArrayTypeSymbol ? null : db.Type(t)?.Array;
            return a == null ? null : x.With(a.Replace("{this}", Unwrap(x).In(Primary)), Primary, false);
        }

        static bool IsNumber(ITypeSymbol t) => t != null && (numbers.ContainsKey(t.SpecialType) || t.SpecialType == SpecialType.System_Char);
        static bool IsInteger(ITypeSymbol t) => t.SpecialType is >= SpecialType.System_SByte and <= SpecialType.System_UInt64;
        static bool IsFloat(ITypeSymbol t) => t.SpecialType is SpecialType.System_Double or SpecialType.System_Single;

        static E Fold(object v, ITypeSymbol t)
        {
            try
            {
                if (v is char ch) v = (int)ch;
                return t.SpecialType switch
                {
                    SpecialType.System_Double => Constant(Convert.ToDouble(v), t), SpecialType.System_Single => Constant(Convert.ToSingle(v), t), SpecialType.System_Decimal => Constant(Convert.ToDecimal(v), t),
                    SpecialType.System_Char => Constant(Convert.ToChar(v), t), SpecialType.System_Int32 => Constant(Convert.ToInt32(v), t), _ => v is double or float or decimal ? null : Constant(v, t)
                };
            }
            catch (OverflowException) { return null; }
        }

        E Number(E x, ITypeSymbol f, ITypeSymbol t, bool cast)
        {
            if (SymbolEqualityComparer.Default.Equals(f, t)) return x;
            string Call(string name, string s) => name + "(" + s + ")";
            if (f.SpecialType == SpecialType.System_Char) return x.With(Call(numbers[t.SpecialType], (x.Literal ? "(" + x.S + " as Unicode.Scalar)" : x.In(Primary)) + ".value"));
            if (t.SpecialType == SpecialType.System_Char) return x.With(Call("CS.char", Number(x, f, compilation.GetSpecialType(SpecialType.System_Int32), true).S));
            string a = numbers[f.SpecialType], b = numbers[t.SpecialType];
            if (a == b) return cast && t.SpecialType == SpecialType.System_Int32 ? x.With(Call("CS.int32", x.S)) : x;
            if (f.SpecialType == SpecialType.System_Decimal) return b == "Double" ? x.With(Call("CS.double", x.S)) : b == "Float" ? x.With("Float(CS.double(" + x.S + "))") : x.With(b == "Int" ? Call("CS.int", x.S) : b + "(CS.int(" + x.S + "))");
            if (IsInteger(t) && IsFloat(f)) return x.With(b == "Int" || b == "UInt64" ? Call(b, x.S) : b + "(truncatingIfNeeded: Int(" + x.S + "))");
            if (IsInteger(t) && cast) return x.With(t.SpecialType == SpecialType.System_Int32 ? a is "UInt32" or "UInt64" ? "CS.int32(" + "Int(truncatingIfNeeded: " + x.S + "))" : "Int(" + x.S + ")" : b + "(truncatingIfNeeded: " + x.S + ")");
            return x.With(Call(b, x.S));
        }

        // ---- null checks around a place --------------------------------------------------------------------

        /// <summary>Is there a check around or before this place that makes sure the value is not null?</summary>
        static bool KnownNotNull(ExpressionSyntax e)
        {
            e = Bare(e);
            if (e is not (IdentifierNameSyntax or MemberAccessExpressionSyntax)) return false;
            string text = e.ToString();
            for (SyntaxNode n = e; n.Parent != null && n is not (MemberDeclarationSyntax or AnonymousFunctionExpressionSyntax or LocalFunctionStatementSyntax); n = n.Parent)
                switch (n.Parent)
                {
                    case IfStatementSyntax s when n == s.Statement && Implies(s.Condition, true, text) || s.Else != null && n == s.Else && Implies(s.Condition, false, text): return !Assigns(n, text);
                    case WhileStatementSyntax s when n == s.Statement && Implies(s.Condition, true, text): return !Assigns(n, text);
                    case ConditionalExpressionSyntax c when n == c.WhenTrue && Implies(c.Condition, true, text) || n == c.WhenFalse && Implies(c.Condition, false, text): return true;
                    case BinaryExpressionSyntax b when n == b.Right && (b.IsKind(SyntaxKind.LogicalAndExpression) && Implies(b.Left, true, text) || b.IsKind(SyntaxKind.LogicalOrExpression) && Implies(b.Left, false, text)): return true;
                    case BlockSyntax block:
                        foreach (var s in block.Statements.TakeWhile(s => s != n).Reverse())
                        {
                            if (s is IfStatementSyntax { Else: null } i && Leaves(i.Statement) && Implies(i.Condition, false, text)) return true;
                            if (s is ExpressionStatementSyntax { Expression: AssignmentExpressionSyntax a } && a.Left.ToString() == text) return Bare(a.Right) is BaseObjectCreationExpressionSyntax or InterpolatedStringExpressionSyntax || a.Right is LiteralExpressionSyntax && !IsNull(a.Right);
                            if (Assigns(s, text)) return false;
                        }
                        break;
                }
            return false;
        }

        static bool Leaves(StatementSyntax s) => s is BlockSyntax b ? b.Statements.Count > 0 && Leaves(b.Statements.Last()) : s is ReturnStatementSyntax or ThrowStatementSyntax or ContinueStatementSyntax or BreakStatementSyntax;
        static bool Assigns(SyntaxNode n, string text) => n.DescendantNodesAndSelf().Any(x => x is AssignmentExpressionSyntax a && a.Left.ToString() == text || x is ArgumentSyntax g && !g.RefKindKeyword.IsKind(SyntaxKind.None) && g.Expression.ToString() == text);

        static bool Implies(ExpressionSyntax c, bool value, string text)
        {
            c = Bare(c);
            switch (c)
            {
                case PrefixUnaryExpressionSyntax p when p.IsKind(SyntaxKind.LogicalNotExpression): return Implies(p.Operand, !value, text);
                case BinaryExpressionSyntax b:
                    if (b.IsKind(SyntaxKind.LogicalAndExpression)) return value && (Implies(b.Left, true, text) || Implies(b.Right, true, text));
                    if (b.IsKind(SyntaxKind.LogicalOrExpression)) return !value && (Implies(b.Left, false, text) || Implies(b.Right, false, text));
                    if (b.IsKind(SyntaxKind.IsExpression)) return value && Bare(b.Left).ToString() == text;
                    if (!b.IsKind(value ? SyntaxKind.NotEqualsExpression : SyntaxKind.EqualsExpression)) return false;
                    return IsNull(b.Right) && Bare(b.Left).ToString() == text || IsNull(b.Left) && Bare(b.Right).ToString() == text;
                case IsPatternExpressionSyntax i when Bare(i.Expression).ToString() == text:
                    bool isNull = i.Pattern is ConstantPatternSyntax k && IsNull(k.Expression), not = i.Pattern is UnaryPatternSyntax { Pattern: ConstantPatternSyntax u } && IsNull(u.Expression);
                    return isNull ? !value : not ? value : value && i.Pattern is DeclarationPatternSyntax or RecursivePatternSyntax;
                case InvocationExpressionSyntax v when !value && Regex.IsMatch(v.Expression.ToString(), @"(?i)\bstring\.IsNullOr(Empty|WhiteSpace)$") && v.ArgumentList.Arguments.Count == 1: return Bare(v.ArgumentList.Arguments[0].Expression).ToString() == text;
                case MemberAccessExpressionSyntax m when value && m.Name.ToString() == "HasValue": return m.Expression.ToString() == text;
            }
            return false;
        }

        // ---- things that could not be converted -------------------------------------------------------------

        T Quiet<T>(Func<T> f)
        {
            int n = result.Problems.Count, k = todo.Count;
            var r = f();
            result.Problems.RemoveRange(n, result.Problems.Count - n);
            todo.RemoveRange(k, todo.Count - k);
            return r;
        }

        /// <summary>Reports it, and puts something in its place that compiles but fails with an error when it is reached.</summary>
        E Todo(SyntaxNode node, string name, ITypeSymbol type, Entry entry = null, ITypeSymbol owner = null)
        {
            NotConverted(entry, name, owner, node);
            return Fail(node, name, type);
        }
        E Fail(SyntaxNode node, string name, ITypeSymbol type)
        {
            if (type != null && TaskResult(type, out var r)) type = r;
            string t = type == null || type is IErrorTypeSymbol ? "Void" : Quiet(() => TypeName(type));
            if (type is IErrorTypeSymbol) t = node.Parent is ExpressionStatementSyntax ? "Void" : "Any";
            return new E("CS.todo(" + Quote(name + " (C# line " + LineOf(node) + ")") + ", as: " + (t.Contains("->") || t.StartsWith("any ") || t.EndsWith("?") ? "(" + t + ")" : t) + ".self)") { Throws = true };
        }
        E Bad(SyntaxNode node, string name, string message, string instead = null) { Issue("syntax", name, node, message, instead); return Fail(node, name, node is ExpressionSyntax e ? Model(e).GetTypeInfo(e).ConvertedType ?? Type(e) : null); }
        E BadSyntax(SyntaxNode node, string name) { Issue(db.Syntax(name), name, node); return Fail(node, name, node is ExpressionSyntax e ? Model(e).GetTypeInfo(e).ConvertedType ?? Type(e) : null); }

        // ---- every kind of expression ------------------------------------------------------------------------

        E Expr(ExpressionSyntax e)
        {
            switch (e)
            {
                case ParenthesizedExpressionSyntax p: return Expr(p.Expression);
                case LiteralExpressionSyntax l: return Literal(l);
                case InterpolatedStringExpressionSyntax i: return Interpolated(i);
                case IdentifierNameSyntax or GenericNameSyntax: { var r = Name(e, null, null); r.Bang = IsBang(Sym(e)); return r; }
                case MemberAccessExpressionSyntax m: { var r = Member(m); r.Bang = IsBang(Sym(e)); return r; }
                case ThisExpressionSyntax: return new E("self");
                case BaseExpressionSyntax: return new E("super");
                case PredefinedTypeSyntax or NullableTypeSyntax or ArrayTypeSyntax or QualifiedNameSyntax or AliasQualifiedNameSyntax: return new E(TypeName(Type(e) ?? Sym(e) as ITypeSymbol));
                case InvocationExpressionSyntax v: return Invocation(v, false);
                case BaseObjectCreationExpressionSyntax o: return Creation(o);
                case AnonymousObjectCreationExpressionSyntax a: return Anonymous(a);
                case ArrayCreationExpressionSyntax a: return NewArray(a);
                case ImplicitArrayCreationExpressionSyntax a: return ArrayOf(a.Initializer, Model(a).GetTypeInfo(a).Type, a);
                case InitializerExpressionSyntax i: return ArrayOf(i, Model(i).GetTypeInfo(i).ConvertedType, i);
                case CollectionExpressionSyntax c: return Collection(c);
                case ElementAccessExpressionSyntax x: return Element(x);
                case AssignmentExpressionSyntax a: return AssignValue(a);
                case PostfixUnaryExpressionSyntax p: return Postfix(p);
                case PrefixUnaryExpressionSyntax p: return Unary(p);
                case BinaryExpressionSyntax b: return Binary(b);
                case ConditionalExpressionSyntax c:
                {
                    var type = Model(c).GetTypeInfo(c);
                    var (q, a, b) = (Val(c.Condition), Conv(c.WhenTrue), Conv(c.WhenFalse));
                    // x ? list : (object)text: in Swift both sides become Any.
                    if (type.Type?.SpecialType == SpecialType.System_Object)
                    {
                        E Boxed(E s, ExpressionSyntax n) => IsNull(n) ? Nothing() : Type(n is CastExpressionSyntax { Expression: var inner } && Type(n)?.SpecialType == SpecialType.System_Object ? inner : n) is { SpecialType: not SpecialType.System_Object } ? s.With(s.In(Casting + 1) + " as Any", Casting, false) : s;
                        (a, b) = (Boxed(a, c.WhenTrue), Boxed(b, c.WhenFalse));
                    }
                    // Both sides of ?: have the same type in C#, but the conversion of the whole is applied outside.
                    return new E(q.In(Ternary + 1) + " ? " + a.In(Ternary + 1) + " : " + b.In(Ternary), Ternary) { Opt = a.Opt || b.Opt }.Plus(q, a, b);
                }
                case ConditionalAccessExpressionSyntax c: return Chain(c);
                case MemberBindingExpressionSyntax or ElementBindingExpressionSyntax: return Binding(e);
                case CastExpressionSyntax c: return Cast(c);
                case AnonymousFunctionExpressionSyntax l: return Lambda(l, false, false);
                case AwaitExpressionSyntax a: return Await(a.Expression);
                case TupleExpressionSyntax t:
                {
                    var named = (Model(t).GetTypeInfo(t).ConvertedType as INamedTypeSymbol)?.TupleElements;
                    var parts = t.Arguments.Select((a, i) => (Name: named != null && i < named.Value.Length && named.Value[i].IsExplicitlyNamedTupleElement ? Ident(Camel(named.Value[i].Name)) + ": " : "", E: Val(a.Expression))).ToList();
                    return new E("(" + string.Join(", ", parts.Select(p => p.Name + p.E.S)) + ")").Plus(parts.Select(p => p.E).ToArray());
                }
                case DeclarationExpressionSyntax d: return Hoist(d);
                case IsPatternExpressionSyntax i: return IsPattern(i);
                case SwitchExpressionSyntax s: return SwitchValue(s);
                case ThrowExpressionSyntax t: { var x = Val(t.Expression); Use(db.Syntax("throw expression"), null); return new E("CS.raise(" + x.S + ")") { Throws = true }.Plus(x); }
                case DefaultExpressionSyntax d: return DefaultOf(Type(d), d);
                case TypeOfExpressionSyntax t: return new E(TypeName(Model(t).GetTypeInfo(t.Type).Type) + ".self");
                case CheckedExpressionSyntax c:
                {
                    bool old = wrap; wrap = c.IsKind(SyntaxKind.UncheckedExpression);
                    try { return Expr(c.Expression); } finally { wrap = old; }
                }
                case QueryExpressionSyntax q: return Query(q);
                case WithExpressionSyntax x:
                {
                    var from = Val(x.Expression);
                    if (!IsValue(Type(x))) return Bad(x, "with", "'with' is only converted for records that are not part of a class hierarchy.", "Write a method that makes the copy.");
                    return Initialized(from, x.Initializer, Type(x));
                }
                case SizeOfExpressionSyntax s: if (Model(s).GetConstantValue(s) is { HasValue: true } size) return Constant(size.Value, Type(s)); return new E("MemoryLayout<" + TypeName(Model(s).GetTypeInfo(s.Type).Type) + ">.size");
                case RangeExpressionSyntax r: return Bad(r, "range", "A range can only be used directly inside [ ].");
                case RefExpressionSyntax: return BadSyntax(e, "ref local");
                case StackAllocArrayCreationExpressionSyntax or ImplicitStackAllocArrayCreationExpressionSyntax: return BadSyntax(e, "stackalloc");
                default: return Bad(e, e.Kind().ToString().Replace("Expression", ""), "The converter does not handle this yet.");
            }
        }

        bool wrap;   // inside "unchecked"

        E Literal(LiteralExpressionSyntax l)
        {
            if (l.IsKind(SyntaxKind.NullLiteralExpression)) return new E("nil") { Opt = true };
            if (l.IsKind(SyntaxKind.DefaultLiteralExpression)) return DefaultOf(Model(l).GetTypeInfo(l).ConvertedType, l);
            string text = l.Token.Text;
            // Keep 0xFF, 0b101 and 1_000 the way they were written.
            if (l.IsKind(SyntaxKind.NumericLiteralExpression) && l.Token.Value is int or long or uint or ulong && Regex.IsMatch(text, @"^(0[xXbB][0-9a-fA-F_]+|\d[\d_]*)[uUlL]*$")) return new E(Regex.Replace(text, "[uUlL]+$", "").Replace("0X", "0x").Replace("0B", "0b")) { Literal = true };
            return Constant(l.Token.Value, Type(l));
        }

        E DefaultOf(ITypeSymbol t, SyntaxNode node)
        {
            string d = t == null ? null : DefaultValue(t);
            if (d == null) return new E("nil") { Opt = true };
            return d == "nil" ? new E("nil") { Opt = true } : new E(d) { Literal = !d.EndsWith(")") && !d.StartsWith(".") && !d.StartsWith("[") };
        }

        // ---- text -----------------------------------------------------------------------------------------

        static readonly HashSet<SpecialType> plainText = new() { SpecialType.System_Int32, SpecialType.System_Int64, SpecialType.System_Int16, SpecialType.System_Byte, SpecialType.System_SByte, SpecialType.System_UInt16, SpecialType.System_UInt32, SpecialType.System_UInt64 };

        /// <summary>The value as text, the way C# shows it: 1.0 as "1", true as "True", null as "".</summary>
        E Str(E x, ITypeSymbol t)
        {
            if (x.Bang && !x.Opt) x = x.With(x.S, x.P, true);
            if (t?.SpecialType == SpecialType.System_String) return x.Opt ? x.With(x.In(Coalesce + 1) + " ?? \"\"", Coalesce, false) : x;
            if (!x.Opt && t != null && plainText.Contains(t.SpecialType)) return x.With("String(" + x.S + ")");
            if (!x.Opt && t?.SpecialType == SpecialType.System_Char) return x.With(x.Literal ? x.S : "String(" + x.S + ")");
            return x.With("CS.str(" + x.S + ")", Primary, false);
        }

        /// <summary>The same for inside "\( )".</summary>
        string Part(E x, ITypeSymbol t)
        {
            if (x.Bang && !x.Opt) x = x.With(x.S, x.P, true);
            if (!x.Opt && t != null && (plainText.Contains(t.SpecialType) || t.SpecialType == SpecialType.System_Char)) return "\\(" + x.S + ")";
            return "\\(" + Str(x, t).S + ")";
        }

        E Interpolated(InterpolatedStringExpressionSyntax s)
        {
            var all = new E("");
            var sb = new StringBuilder("\"");
            foreach (var c in s.Contents)
            {
                if (c is InterpolatedStringTextSyntax t) { sb.Append(Quote(t.TextToken.ValueText.Replace("{{", "{").Replace("}}", "}"))[1..^1]); continue; }
                var i = (InterpolationSyntax)c;
                var x = Expr(i.Expression);
                var type = Type(i.Expression);
                all.Plus(x);
                string part = i.FormatClause != null ? "\\(CS.format(" + x.S + ", " + Quote(i.FormatClause.FormatStringToken.ValueText) + "))" : type?.SpecialType == SpecialType.System_String && x.Literal ? x.S[1..^1] : Part(x, type);
                if (i.AlignmentClause != null) { var a = Expr(i.AlignmentClause.Value); part = "\\(CS.align(" + (part.StartsWith("\\(") ? part[2..^1] is var inner && (type?.SpecialType == SpecialType.System_String || inner.StartsWith("CS.")) ? inner : "\"" + part + "\"" : Quote(part)) + ", " + a.S + "))"; }
                sb.Append(part);
            }
            return all.With(sb.Append('"').ToString());
        }

        // ---- names ----------------------------------------------------------------------------------------

        readonly Dictionary<ISymbol, string> localNames = new(SymbolEqualityComparer.Default);
        string LocalName(ISymbol s) => localNames.TryGetValue(s, out var n) ? n : functions.Contains(s.Name) ? s.Name + "_" : Ident(s.Name);

        /// <param name="self">What is in front of the dot; null for a name on its own.</param>
        E Name(ExpressionSyntax node, E self, ExpressionSyntax selfNode)
        {
            var info = Model(node).GetSymbolInfo(node);
            var s = info.Symbol ?? (info.CandidateReason == CandidateReason.MemberGroup || info.CandidateSymbols.Length > 0 && info.CandidateSymbols[0] is IMethodSymbol ? info.CandidateSymbols.FirstOrDefault() : null);
            string label = node.ToString();
            if (s == null) return Unresolved(node, selfNode);
            switch (s)
            {
                case ILocalSymbol l:
                    if (l.IsConst && fn == null) return Constant(l.ConstantValue, l.Type);
                    return new E(LocalName(l)) { Opt = IsOpt(l) };
                case IParameterSymbol p:
                    if (IsPrimary(p) && !inPrimary) return new E("self." + MemberNameOfPrimary(p)) { Opt = IsOpt(p) };
                    return new E(LocalName(p)) { Opt = IsOpt(p) };
                case IRangeVariableSymbol r: return new E(Ident(r.Name));
                case ITypeSymbol t: return new E(TypeName(t));
                case INamespaceSymbol: return new E("");
                case IDiscardSymbol: return new E("_");
                case IMethodSymbol m: return Group(m, self, selfNode, node, false);
            }
            bool type = selfNode != null && Sym(selfNode) is ITypeSymbol && s.IsStatic;
            if (self == null && !s.IsStatic) self = new E("self");
            if (s is IFieldSymbol { ContainingType.IsTupleType: true } tf) return self.With(self.In(Primary) + "." + (tf.IsExplicitlyNamedTupleElement ? Ident(Camel(tf.Name)) : Regex.Replace(tf.Name, "^Item", "") is var d && int.TryParse(d, out int n) ? (n - 1).ToString() : Ident(Camel(tf.Name))), Primary, IsNullableValue(tf.Type));
            if (s.ContainingType.IsAnonymousType) return self.With(s.ContainingType.GetMembers().OfType<IPropertySymbol>().Count() == 1 ? self.S : self.In(Primary) + "." + Ident(Camel(s.Name)), Primary, IsNullableValue(TypeOf(s)));
            if (IsSource(s))
            {
                string name = MemberName(s);
                string front = s.IsStatic ? TypeName(s.ContainingType) : self.In(Primary);
                var x = new E(front + "." + name) { Opt = IsOpt(s), Throws = s is IPropertySymbol && Of(s).Throws };
                return s.IsStatic ? x : x.Plus(self);
            }
            return LibraryValue(s, self, selfNode, node, label);
        }

        E Unresolved(ExpressionSyntax node, ExpressionSyntax selfNode)
        {
            var owner = selfNode == null ? null : Type(selfNode);
            if (owner is IDynamicTypeSymbol) return BadSyntax(node, "dynamic");
            string label = selfNode != null && owner is not (null or IErrorTypeSymbol) ? owner.Name + "." + node : (selfNode == null ? "" : selfNode + ".") + node;
            if (!(owner is IErrorTypeSymbol && selfNode is IdentifierNameSyntax))
                Issue("missing", OneLine(label), node, "This name is not part of .NET and is not in the opened files.", "Open the file that contains it, or check the spelling.");
            else Issue("missing", owner.Name == "" || owner.Name == "var" ? OneLine(label) : owner.Name, node, "This type is not part of .NET and is not in the opened files.", "Open the file that contains it, or add it to database\\custom.txt.");
            return Fail(node, OneLine(label), null).With("CS.todo(" + Quote(OneLine(label) + " (C# line " + LineOf(node) + ")") + ", as: Any.self)");
        }

        /// <summary>The name for the report; with the parameters when other versions of the method are known.</summary>
        string Label(ISymbol s)
        {
            string name = ShortLabel(s), key = Database.FullName(s.ContainingType);
            if (s is not IMethodSymbol m || IsSource(s)) return name;
            bool others = db.Entries.TryGetValue(m.MethodKind == MethodKind.Constructor ? "new " + key : "member " + key + "." + s.Name, out var list) && list.Any(e => e.Swift != null);
            return others ? name + "(" + string.Join(", ", (m.ReducedFrom != null ? m.OriginalDefinition : m.OriginalDefinition).Parameters.Select(Database.ParamName)) + ")" : name;
        }
        static string ShortLabel(ISymbol s) => s is IMethodSymbol { MethodKind: MethodKind.Constructor } c ? "new " + c.ContainingType.Name : s.ContainingType.Name + "." + (s is IPropertySymbol { IsIndexer: true } ? "[ ]" : s.Name);

        /// <summary>A property, field, constant or enum value of a .NET type.</summary>
        E LibraryValue(ISymbol s, E self, ExpressionSyntax selfNode, SyntaxNode node, string label)
        {
            if (s.ContainingType.OriginalDefinition.SpecialType == SpecialType.System_Nullable_T)
            {
                var raw = selfNode == null ? self : Expr(selfNode);
                return s.Name == "HasValue" ? raw.With(raw.In(Comparison + 1) + " != nil", Comparison, false) : raw.With(raw.In(Primary) + "!", Primary, false);
            }
            var entry = db.Member(s);
            if (entry?.Swift != null) return Apply(entry, entry.Swift, self, selfNode, null, null, node, s);
            if (s is IFieldSymbol { ContainingType.TypeKind: TypeKind.Enum } f && db.Type(s.ContainingType) is { Swift: not null } t)
            {
                if (db.Helpers.TryGetValue(t.Swift, out var h) && Regex.IsMatch(h.Code, @"\b(case|let)\b[^\n]*\b" + Regex.Escape(Camel(f.Name)) + @"\b")) { Use(t, f); return new E(t.Swift + "." + Ident(Camel(f.Name))); }
            }
            if (s is IFieldSymbol { HasConstantValue: true } k && s.ContainingType.TypeKind != TypeKind.Enum && entry?.Unsupported == null && IsNumber(k.Type)) return Constant(k.ConstantValue, k.Type);
            return Todo(node, Label(s), TypeOf(s), entry ?? db.Type(s.ContainingType) ?? db.Area(s.ContainingType), s.ContainingType);
        }

        E Member(MemberAccessExpressionSyntax m)
        {
            if (m.IsKind(SyntaxKind.PointerMemberAccessExpression)) return BadSyntax(m, "unsafe");
            return Name(m.Name, Receiver(m), m.Expression);
        }

        /// <summary>What is in front of the dot; null for a type or namespace.</summary>
        E Receiver(MemberAccessExpressionSyntax m)
        {
            if (Sym(m.Expression) is INamespaceOrTypeSymbol && !(Type(m.Expression) is { } && Sym(m.Expression) is not ITypeSymbol)) return null;
            if (Sym(m) is { ContainingType.OriginalDefinition.SpecialType: SpecialType.System_Nullable_T }) return Expr(m.Expression);
            // (list = list ?? new List<int>()).Add(x): Swift would add to a copy, so the assignment comes first.
            if (Bare(m.Expression) is AssignmentExpressionSyntax set && set.IsKind(SyntaxKind.SimpleAssignmentExpression) && fn != null && Type(set.Left) is { } lt && Copies(lt) && AssignValue(set) is { } done)
            {
                Hoisted("_ = " + Out(done));
                MutateRoot(set.Left);
                return Unwrap(Expr(set.Left));
            }
            return Unwrap(Expr(m.Expression));
        }

        /// <summary>A method used as a value: list.ForEach(Print).</summary>
        E Group(IMethodSymbol m, E self, ExpressionSyntax selfNode, ExpressionSyntax node, bool rethrows)
        {
            if (m.MethodKind == MethodKind.ReducedExtension || !IsSource(m))
            {
                // Written as a closure that makes the call.
                var target = (Model(node).GetTypeInfo(node).ConvertedType ?? Model(node.Parent).GetTypeInfo(node.Parent).ConvertedType) as INamedTypeSymbol;
                var ps = (target?.DelegateInvokeMethod ?? m).Parameters;
                var args = ps.Select((p, i) => new Arg { Raw = new E("$" + i), Type = p.Type }).ToList();
                E call;
                if (IsSource(m)) call = new E(TypeName(m.ContainingType) + "." + MemberName(m) + "(" + string.Join(", ", new[] { self.S }.Concat(args.Select(a => a.Raw.S))) + ")") { Throws = Of(m).Throws };
                else
                {
                    var entry = db.Member(m);
                    if (entry?.Swift == null) return Todo(node, Label(m), target, entry ?? db.Type(m.ContainingType) ?? db.Area(m.ContainingType), m.ContainingType);
                    call = Apply(entry, entry.Swift, self, selfNode, m, args, node);
                }
                return Surface(new E("{ " + (call.Throws ? "try " : "") + (call.Async ? "await " : "") + call.S + " }"), call.Throws, rethrows);
            }
            string front = m.MethodKind == MethodKind.LocalFunction ? "" : m.IsStatic ? TypeName(m.ContainingType) + "." : (self ?? new E("self")).In(Primary) + ".";
            string name = m.MethodKind == MethodKind.LocalFunction ? LocalName(m) : MemberName(m);
            if (m.Parameters.Any(IsInout)) Issue("syntax", m.Name, node, "This method changes a collection that is passed to it, so in Swift it cannot be used as a value.", "Return the changed collection instead.");
            if (IsOpt(m) && !m.ReturnType.IsValueType) return Surface(new E("{ " + (Of(m).Throws ? "try " : "") + front + name + "(" + string.Join(", ", m.Parameters.Select((p, i) => "$" + i)) + ")! }"), Of(m).Throws, rethrows);
            return Surface(new E(front + name), Of(m).Throws && !TaskResult(m.ReturnType, out _), rethrows);
        }

        /// <summary>A closure that can fail: the function it is given to fails too, or every closure type must allow it.</summary>
        E Surface(E x, bool throws, bool rethrows)
        {
            if (!throws) return x;
            if (rethrows) x.Throws = true;
            else if (!delegatesThrow) { delegatesThrow = true; changed = true; }
            return x;
        }

        // ---- calls ----------------------------------------------------------------------------------------

        class Arg { public ExpressionSyntax Node; public E Raw; public ITypeSymbol Type; public List<ExpressionSyntax> Many; }

        /// <summary>The arguments in the order of the parameters; null for one that was left out.</summary>
        List<Arg> Bind(IMethodSymbol m, SeparatedSyntaxList<ArgumentSyntax>? given) => Bind(m.Parameters, given);
        List<Arg> Bind(IReadOnlyList<IParameterSymbol> ps, SeparatedSyntaxList<ArgumentSyntax>? given)
        {
            var args = ps.Select(_ => (Arg)null).ToList();
            if (given == null) return args;
            int i = 0;
            foreach (var a in given.Value)
            {
                int at = a.NameColon != null ? Enumerable.Range(0, ps.Count).FirstOrDefault(k => ps[k].Name == a.NameColon.Name.Identifier.ValueText) : Math.Min(i, ps.Count - 1);
                i++;
                if (at < 0) continue;
                var p = ps[at];
                if (p.IsParams && !(given.Value.Count == ps.Count && Whole(a.Expression, p)))
                {
                    args[at] ??= new Arg { Many = new() };
                    args[at].Many.Add(a.Expression);
                }
                else args[at] = new Arg { Node = a.Expression };
            }
            return args;
        }
        /// <summary>Is this argument the array itself, not one of the values for a "params" parameter?</summary>
        bool Whole(ExpressionSyntax e, IParameterSymbol p)
        {
            var info = Model(e).GetTypeInfo(e);
            return SymbolEqualityComparer.Default.Equals(info.ConvertedType, p.Type) || info.Type is IArrayTypeSymbol && p.Type is IArrayTypeSymbol { ElementType.SpecialType: not SpecialType.System_Object };
        }

        E Invocation(InvocationExpressionSyntax v, bool awaited)
        {
            var info = Model(v).GetSymbolInfo(v);
            if (v.Expression is IdentifierNameSyntax { Identifier.ValueText: "nameof" } && Model(v).GetConstantValue(v) is { HasValue: true } name) return Constant(name.Value, null);
            if (info.Symbol is not IMethodSymbol m)
            {
                if (Type(v) is IDynamicTypeSymbol || v.Expression is MemberAccessExpressionSyntax d && Type(d.Expression) is IDynamicTypeSymbol) return BadSyntax(v, "dynamic");
                if (info.CandidateSymbols.FirstOrDefault() is IMethodSymbol near)
                {
                    Issue("syntax", near.Name, v, "The C# does not say clearly which version of this method is meant, or the arguments do not fit.", "Check that this line compiles in C#, and that the files it needs were opened.");
                    return Fail(v, near.Name, near.ReturnType);
                }
                var left = v.Expression is MemberAccessExpressionSyntax ma ? Unresolved(ma.Name, ma.Expression) : Unresolved(v.Expression, null);
                return Fail(v, OneLine(v.Expression.ToString()), v.Parent is ExpressionStatementSyntax ? null : compilation.GetSpecialType(SpecialType.System_Object));
            }
            if (ArrayCopyByName(v, m) is { } copy) return copy;
            var x = Call(v, m);
            if (!TaskResult(m.ReturnType, out var r) || awaited || m.MethodKind == MethodKind.DelegateInvoke && x.S.StartsWith("Task")) return x;
            bool ready = m.Name == "FromResult" && m.ContainingType.Name == "Task";
            if (!x.Async && !ready) return x;
            // C# reads the arguments when the task starts; a capture list copies the local variables, which Swift also asks for.
            var copied = v.DescendantNodesAndSelf().OfType<IdentifierNameSyntax>().Select(i => Sym(i))
                .Where(sy => sy is ILocalSymbol or IParameterSymbol && sy.DeclaringSyntaxReferences.All(d => !v.Span.Contains(d.Span)))
                .Distinct(SymbolEqualityComparer.Default).Select(sy => LocalName(sy)).Where(n => n != "self").ToList();
            string list = copied.Count > 0 ? "[" + string.Join(", ", copied) + "] in " : "";
            return new E("Task<" + (r == null ? "Void" : TypeName(r)) + ", Error> { " + list + (x.Throws ? "try " : "") + (x.Async ? "await " : "") + x.S + " }");
        }

        /// <summary>
        /// Ps2Cs writes [Array]::Copy(a, i, b, j, n) as PS.CallStatic(typeof(Array), "Copy", ...). A Swift array is a value,
        /// so copying by name could not fill b: this copies into the variable itself, and gives null as the C# does.
        /// </summary>
        E ArrayCopyByName(InvocationExpressionSyntax v, IMethodSymbol m)
        {
            if (fn == null || m.Name != "CallStatic" || m.ContainingType?.Name != "PS") return null;
            var a = v.ArgumentList.Arguments;
            if (a.Count != 7 && a.Count != 5) return null;
            if (a[0].Expression is not TypeOfExpressionSyntax t || Model(t).GetTypeInfo(t.Type).Type?.ToDisplayString() != "System.Array") return null;
            if (Model(v).GetConstantValue(a[1].Expression).Value as string != "Copy") return null;
            bool full = a.Count == 7;
            var dest = a[full ? 4 : 3].Expression;
            if (Type(dest) is not IArrayTypeSymbol at || Sym(dest) is not (ILocalSymbol or IFieldSymbol)) return null;
            var from = a[2].Expression;
            var parts = new List<E>();
            string Use(E x) { parts.Add(x); return x.S; }
            string Int(ExpressionSyntax e) => Type(e)?.SpecialType == SpecialType.System_Int32 ? Use(Unwrap(Val(e))) : "(try PS.to(" + Use(Val(e)) + ") as Int)";
            string source = SymbolEqualityComparer.Default.Equals(Type(from), at) ? Use(Unwrap(Val(from))) : "(try PS.to(" + Use(Val(from)) + ") as " + TypeName(at) + ")";
            var to = Val(dest);
            parts.Add(to);
            string target = "&" + to.S + (to.Opt ? "!" : "");
            string call = full
                ? "try CS.copyItems(" + source + ", " + Int(a[3].Expression) + ", " + target + ", " + Int(a[5].Expression) + ", " + Int(a[6].Expression) + ")"
                : "try CS.copyItems(" + source + ", 0, " + target + ", 0, " + Int(a[4].Expression) + ")";
            Hoisted(call);
            return Nothing().Plus(parts.ToArray());
        }

        E Call(InvocationExpressionSyntax v, IMethodSymbol m)
        {
            ExpressionSyntax selfNode = v.Expression is MemberAccessExpressionSyntax ma ? ma.Expression : null;
            E self = v.Expression is MemberAccessExpressionSyntax mx ? Receiver(mx) : v.Expression is MemberBindingExpressionSyntax ? new E(Chained) : null;
            if (self == null && !m.IsStatic && m.MethodKind is not (MethodKind.LocalFunction or MethodKind.DelegateInvoke)) self = new E("self");

            if (m.MethodKind == MethodKind.DelegateInvoke)
            {
                // action(x) or action.Invoke(x)
                bool viaInvoke = v.Expression is MemberAccessExpressionSyntax { Name.Identifier.ValueText: "Invoke" } or MemberBindingExpressionSyntax { Name.Identifier.ValueText: "Invoke" };
                var target = viaInvoke ? selfNode : v.Expression;
                var what = viaInvoke ? self : Unwrap(Expr(v.Expression));
                if (target != null && Sym(target) is IEventSymbol ev && IsSource(ev)) return Raise(new E("self").With((ev.IsStatic ? TypeName(ev.ContainingType) : "self") + "." + MemberName(ev)), m, v);
                // An object parameter of a delegate is Any? in Swift, so a null is passed on as it is.
                var given = Bind(m, v.ArgumentList.Arguments).Select((a, i) => a.Node != null && a.Raw == null && a.Many == null && m.Parameters[i].RefKind == RefKind.None && m.Parameters[i].Type.SpecialType == SpecialType.System_Object && !IsNull(a.Node) ? Conv(a.Node) : ArgFor(a, m.Parameters[i], false)).ToArray();
                bool task = TaskResult(m.ReturnType, out _);
                return new E(what.In(Primary) + "(" + string.Join(", ", given.Select(g => g.S)) + ")") { Throws = delegatesThrow || task || m.ContainingType is { } dt && !IsSource(dt) && db.Type(dt)?.Has("throws") == true, Async = task }.Plus(given).Plus(what);
            }
            if (IsSource(m)) return UserCall(m, self, selfNode, v.ArgumentList.Arguments, v);

            // ToString() and Equals() of the program's own types
            var entry = db.Member(m);
            if (m.Name == "ToString" && m.Parameters.Length == 0 && selfNode is BaseExpressionSyntax) return new E("String(describing: type(of: self))");
            if (entry?.Swift == null) return Todo(v, Label(m), m.ReturnType, entry ?? db.Type(m.ContainingType) ?? db.Area(m.ContainingType), m.ContainingType);
            var args = Bind(m, v.ArgumentList.Arguments);
            return Apply(entry, entry.Swift, self, selfNode, m, args, v);
        }

        static bool Mentions(ITypeSymbol t, ITypeParameterSymbol p) => SymbolEqualityComparer.Default.Equals(t, p) || t is INamedTypeSymbol n && n.TypeArguments.Any(a => Mentions(a, p)) || t is IArrayTypeSymbol a2 && Mentions(a2.ElementType, p);

        E UserCall(IMethodSymbol m, E self, ExpressionSyntax selfNode, SeparatedSyntaxList<ArgumentSyntax> given, SyntaxNode node)
        {
            var def = m.ReducedFrom ?? m;
            var args = Arguments(def, Bind(m, given), m.ReducedFrom != null ? 1 : 0, node);
            // Swift written by hand that changes its first argument in place: pass the variable with &.
            if (args.Count > 0 && given.Count > 0 && SwapInout(m) && Bare(given[0].Expression) is IdentifierNameSyntax or MemberAccessExpressionSyntax && Sym(given[0].Expression) is ILocalSymbol or IFieldSymbol or IParameterSymbol or IPropertySymbol { SetMethod: not null })
            {
                var target = given[0].Expression;
                MutateRoot(target);
                if (Sym(target) is { } ts) MarkReassigned(ts);
                args[0] = Expr(target) is var tx ? tx.With("&" + tx.S, Primary, false) : args[0];
            }
            string front = m.MethodKind == MethodKind.LocalFunction ? LocalName(m) : (m.IsStatic || m.ReducedFrom != null ? TypeName(m.ContainingType) : self.In(Primary)) + "." + MemberName(m);
            if (m.ReducedFrom != null)
            {
                var first = def.Parameters[0];
                if (IsInout(first)) { if (selfNode != null) MutateRoot(selfNode); self = self.With("&" + self.S); }
                else if (selfNode != null) { var arr = first.Type.TypeKind == TypeKind.Interface ? ToArray(self, Type(selfNode)) : null; if (arr != null) self = arr; }
                args.Insert(0, self);
            }
            else if (Of(m).Mutating && selfNode != null) MutateRoot(selfNode);
            else if (Of(m).Mutating && fn != null) fn.MarkMutating();
            if (IsToString(m)) return self.With(self.In(Primary) + ".description", Primary, false);
            bool task = TaskResult(m.ReturnType, out _);
            var call = new E(front + "(" + string.Join(", ", args.Select(a => a.S)) + ")") { Throws = Of(m).Throws, Async = task, Opt = IsOpt(m) }.Plus(args.ToArray()).Plus(m.IsStatic ? null : self);
            // To<long>(v): Swift finds T only from where the result goes, so say it: (PS.to(v) as Int)
            var def2 = m.OriginalDefinition;
            if (m.IsGenericMethod && !task && def2.TypeParameters.Any(tp => !def2.Parameters.Any(p => Mentions(p.Type, tp)) && Mentions(def2.ReturnType, tp)))
                return call.With("(" + call.S + " as " + TypeName(m.ReturnType, IsOpt(m)) + ")", Primary);
            return call;
        }

        /// <summary>Arguments for one of the program's own methods, in order and without labels.</summary>
        List<E> Arguments(IMethodSymbol def, List<Arg> args, int skip, SyntaxNode node)
        {
            int last = args.FindLastIndex(a => a != null);
            var list = new List<E>();
            for (int i = 0; i < args.Count; i++)
            {
                var p = def.Parameters[i + skip];
                if (args[i] != null) list.Add(ArgFor(args[i], p, true));
                else if (p.IsParams) list.Add(new E("[]"));
                else if (i < last || !p.HasExplicitDefaultValue) list.Add(p.HasExplicitDefaultValue ? DefaultArgument(p) : Fail(node, p.Name, p.Type));
            }
            return list;
        }
        E DefaultArgument(IParameterSymbol p)
        {
            if (p.ExplicitDefaultValue == null) { var d = DefaultOf(p.Type, null); if (d.Opt) MarkNull(p); return d; }
            if (p.Type.TypeKind == TypeKind.Enum) return EnumValue(p.ExplicitDefaultValue, (INamedTypeSymbol)p.Type);
            return Constant(p.ExplicitDefaultValue, p.Type);
        }
        E EnumValue(object v, INamedTypeSymbol t)
        {
            var f = t.GetMembers().OfType<IFieldSymbol>().FirstOrDefault(x => x.HasConstantValue && x.ConstantValue.Equals(v));
            if (f != null && IsSource(t)) return new E(TypeName(t) + "." + MemberName(f));
            if (f != null && db.Type(t)?.Swift is { } n) return new E(n + "." + Ident(Camel(f.Name)));
            return new E(TypeName(t) + "(rawValue: " + v + ")" + (IsFlags(t) ? "" : "!"));
        }

        E ArgFor(Arg a, IParameterSymbol p, bool user)
        {
            if (a.Raw != null) return a.Raw;
            if (a.Many != null)
            {
                var items = a.Many.Select(x => p.Type is not IArrayTypeSymbol { ElementType.SpecialType: SpecialType.System_Object } ? Val(x) : user ? Item(x, null) : Conv(x)).ToArray();
                return new E("[" + string.Join(", ", items.Select(i => i.S)) + "]").Plus(items);
            }
            if (p.RefKind is RefKind.Ref or RefKind.Out) return ByRef(a.Node, p);
            if (user && IsInout(p))
            {
                if (Bare(a.Node) is not (IdentifierNameSyntax or MemberAccessExpressionSyntax or ElementAccessExpressionSyntax) || IsNull(a.Node))
                {
                    if (!Copies(Type(a.Node))) return Bad(a.Node, p.Name, "The method changes this collection, so Swift needs a variable here.", "Put the value in a variable first.");
                    var t = Val(a.Node);
                    string temp = Temp("list");
                    Hoisted("var " + temp + ": " + TypeName(p.Type) + " = " + Out(t));
                    return new E("&" + temp);
                }
                MutateRoot(a.Node);
                return Val(a.Node) is var y ? y.With("&" + y.S) : null;
            }
            return user ? Into(a.Node, p) : Val(a.Node);
        }

        E ByRef(ExpressionSyntax e, IParameterSymbol p)
        {
            if (e is DeclarationExpressionSyntax d) return Hoist(d) is var h ? h.With("&" + h.S, Primary, false) : null;
            if (Sym(e) is IDiscardSymbol || e is IdentifierNameSyntax { Identifier.ValueText: "_" })
            {
                string t = Temp("unused");
                bool none = HasNoDefault(p.Type);
                Hoisted("var " + t + ": " + TypeName(p.Type, none) + " = " + (none ? "nil" : DefaultValue(p.Type)));
                return new E("&" + t);
            }
            var s = Sym(e);
            MutateRoot(e);
            if (s != null) MarkReassigned(s);
            // Both sides must have exactly the same type.
            if (s != null && IsSource(p) && IsOpt(p) != IsOpt(s)) { if (IsOpt(p)) MarkNull(s); else MarkNull(p); }
            else if (s != null && !IsSource(p) && HasNoDefault(p.Type)) MarkNull(s);
            return Expr(e) is var x ? x.With("&" + x.S, Primary, false) : null;
        }

        /// <summary>A collection parameter that the method changes. Swift must pass it with &amp; for the caller to see the change.</summary>
        bool IsInout(ISymbol s) => s is IParameterSymbol p && (p.RefKind is RefKind.Ref or RefKind.Out || p.ContainingSymbol is IMethodSymbol { IsExtern: true } em && p.Type is IArrayTypeSymbol && ExternEntry(em)?.Swift?.Contains("&{" + p.Ordinal + "}") == true || p.ContainingSymbol is IMethodSymbol { MethodKind: not (MethodKind.AnonymousFunction or MethodKind.Constructor) } && Copies(p.Type) && Of(p).Mutated && !Of(p).Reassigned && IsSource(p));

        // ---- filling in a database entry -------------------------------------------------------------------

        /// <summary>
        /// A Dictionary or HashSet made with StringComparer.OrdinalIgnoreCase and the like: Swift has no comparer,
        /// so its keys are kept in lower case, and every key given to it is made lower case too.
        /// </summary>
        bool FoldsKeys(ExpressionSyntax selfNode, ISymbol member, IParameterSymbol p)
        {
            if (selfNode == null || p == null || p.OriginalDefinition.Type is not ITypeParameterSymbol { Name: "TKey" or "T" }) return false;
            var owner = member?.ContainingType?.OriginalDefinition;
            if (owner?.Name is not ("Dictionary" or "HashSet") || owner.ContainingNamespace?.ToDisplayString() != "System.Collections.Generic") return false;
            return Sym(Bare(selfNode)) is ILocalSymbol or IFieldSymbol or IPropertySymbol && FoldsCase(InitialValue(Sym(Bare(selfNode))));
        }
        static bool FoldsCase(ExpressionSyntax made) => made is BaseObjectCreationExpressionSyntax { ArgumentList.Arguments: { Count: > 0 } a } && a.Last().ToString().Contains("IgnoreCase");

        static readonly Regex holes = new(@"\{([&=]?)(this|value|\d|T\d|C\d|R|\*)(\?|:s)?(?:\|([^{}]*))?\}");

        E Apply(Entry e, string template, E self, ExpressionSyntax selfNode, IMethodSymbol m, List<Arg> args, SyntaxNode node, ISymbol symbol = null, E value = null)
        {
            var old = at; at = node;
            Use(e, node);
            at = old;
            symbol ??= m;
            var parts = new List<E>();
            bool linq = m != null && m.IsExtensionMethod && m.ContainingNamespace?.ToDisplayString() == "System.Linq";
            // Enumerable.Where(list, f) is the same as list.Where(f)
            if (linq && m.ReducedFrom == null && m.MethodKind == MethodKind.Ordinary && args.Count > 0 && args[0]?.Node != null) { selfNode = args[0].Node; self = Val(selfNode); args = args.Skip(1).ToList(); }
            else if (linq && m.ReducedFrom == null && args.Count > 0 && args[0]?.Raw != null) { self = args[0].Raw; args = args.Skip(1).ToList(); }
            ImmutableArray<IParameterSymbol>? given = m == null ? null : m.ReducedFrom != null ? m.Parameters : linq ? m.Parameters.RemoveAt(0) : m.Parameters;
            var ps = given?.ToArray();
            if (linq && self != null && selfNode != null && !symbol.Name.StartsWith("ThenBy")) self = ToArray(self, Type(selfNode)) ?? self;
            if (e.Has("mutates") && selfNode != null) MutateRoot(selfNode);
            else if (e.Has("mutates") && self?.S == "self") fn?.MarkMutating();
            if (e.Has("equatable")) { if (symbol.ContainingType is { } ct) foreach (var t in ct.TypeArguments) MarkHashable(t); if (m != null) for (int k = 0; k < m.TypeArguments.Length; k++) if (m.TypeParameters[k].Name == "TKey" || !m.TypeParameters.Any(x => x.Name == "TKey")) MarkHashable(m.TypeArguments[k]); }
            if (e.Has("codable") && m != null) { foreach (var t in m.TypeArguments) MarkCodable(t); if (args.Count > 0 && args[0]?.Node != null && Type(args[0].Node) is { } at0) MarkCodable(at0); }
            if (self != null && !symbol.IsStatic) parts.Add(self);

            E Argument(int i, string kind)
            {
                if (i >= args.Count || args[i] == null) return null;
                var a = args[i];
                if (a.Node != null)
                {
                    var bare = Bare(a.Node);
                    bool swallow = e.Has("nothrow");
                    if (bare is AnonymousFunctionExpressionSyntax l)
                    {
                        var c = Lambda(l, true, swallow);
                        if (l.AsyncKeyword != default && !swallow) Issue("syntax", "async lambda", l, "Swift cannot use 'await' inside this call.", "Use a loop with 'await' in it.");
                        if (swallow) c.Throws = false;
                        return c;
                    }
                    if (Model(bare).GetTypeInfo(bare).Type == null && Sym(bare) is IMethodSymbol g) { var c = Group(g, bare is MemberAccessExpressionSyntax gm ? Receiver(gm) : null, (bare as MemberAccessExpressionSyntax)?.Expression, bare, true); if (swallow) c.Throws = false; return c; }
                    if (Type(bare) is { TypeKind: TypeKind.Delegate } dt && !swallow && (delegatesThrow || TypeName(dt).Contains("throws"))) parts.Add(new E("") { Throws = true });
                    if (ps[i].RefKind is RefKind.Out or RefKind.Ref) return ByRef(a.Node, ps[i]);
                    if (kind == ":s") return Str(Expr(a.Node), Type(a.Node));
                    var x = Conv(a.Node);
                    if (kind == "?" ) return x;
                    if (ps[i].Type.SpecialType == SpecialType.System_Object && ps[i].OriginalDefinition.Type.TypeKind == TypeKind.TypeParameter && (x.Opt || x.S == "nil")) return Item(a.Node, null);
                    if (a.Node is LiteralExpressionSyntax && ps[i].OriginalDefinition.Type.TypeKind == TypeKind.TypeParameter) return x;
                    return Unwrap(x);
                }
                if (a.Many != null && kind == ":s") { var all = a.Many.Select(x => Str(Expr(x), Type(x))).ToArray(); return new E("[" + string.Join(", ", all.Select(x => x.S)) + "]").Plus(all); }
                if (a.Raw != null) return kind == ":s" ? Str(a.Raw, a.Type) : a.Raw;
                return ArgFor(a, ps[i], false);
            }

            template = Bared(template);
            string text = template;
            var sb = new StringBuilder();
            int pos = 0;
            foreach (Match h in holes.Matches(template))
            {
                sb.Append(template, pos, h.Index - pos);
                pos = h.Index + h.Length;
                string what = h.Groups[2].Value, kind = h.Groups[3].Value;
                bool closed = (h.Index == 0 || "([,:&".Contains(template[..h.Index].TrimEnd().LastOrDefault())) && (pos == template.Length && h.Index > 0 || pos < template.Length && "),]".Contains(template[pos]));
                E x;
                if (what == "this")
                {
                    x = self ?? new E("self");
                    if (h.Groups[1].Value != "" && selfNode != null) MutateRoot(selfNode);
                    if (kind == "?" && selfNode != null) x = Expr(selfNode);
                    if (kind == ":s") x = Str(selfNode != null && self.S != Chained ? Expr(selfNode) : x, selfNode == null ? symbol.ContainingType : Type(selfNode));
                    if (h.Groups[1].Value == "&") sb.Append('&');
                }
                else if (what == "value") x = value;
                else if (what == "*") { var all = Enumerable.Range(0, args.Count).Select(i => Argument(i, "")).Where(a => a != null).ToArray(); parts.AddRange(all); sb.Append(string.Join(", ", all.Select(a => a.S))); continue; }
                else if (what[0] == 'R') { var rt = m?.ReturnType ?? TypeOf(symbol); if (TaskResult(rt, out var r)) rt = r; sb.Append(rt == null ? "Void" : TypeName(rt)); continue; }
                else if (what[0] == 'T') { sb.Append(Inner(m.TypeArguments[what[1] - '0'])); continue; }
                else if (what[0] == 'C') { sb.Append(what[1] - '0' < symbol.ContainingType.TypeArguments.Length ? Inner(symbol.ContainingType.TypeArguments[what[1] - '0']) : "Void"); continue; }
                else
                {
                    int i = what[0] - '0';
                    x = Argument(i, kind);
                    var keyParam = (ps ?? (symbol as IPropertySymbol)?.Parameters.ToArray()) is { } kp && i < kp.Length ? kp[i] : null;
                    if (x != null && FoldsKeys(selfNode, symbol, keyParam)) x = x.With("CS.str(" + x.S + ").lowercased()", Primary, false);
                    // {&0} passes the variable with &; {=0} only says that the template changes it.
                    if (h.Groups[1].Value != "" && args[i]?.Node != null) { MutateRoot(args[i].Node); if (h.Groups[1].Value == "=" && Sym(args[i].Node) is { } changedSym) MarkReassigned(changedSym); if (h.Groups[1].Value == "&") sb.Append('&'); }
                    if (x == null)
                    {
                        string d = h.Groups[4].Success ? h.Groups[4].Value : ps != null && i < ps.Length ? ps[i].IsParams ? "[]" : ps[i].HasExplicitDefaultValue ? DefaultArgument(ps[i]).S : null : null;
                        x = new E(d ?? "nil");
                    }
                }
                parts.Add(x);
                bool dot = pos < template.Length && template[pos] == '.';
                bool isChar = x.Literal && (what == "this" ? symbol.ContainingType.SpecialType == SpecialType.System_Char : char.IsDigit(what[0]) && ps != null && what[0] - '0' < ps.Length && ps[what[0] - '0'].Type.SpecialType == SpecialType.System_Char);
                sb.Append(dot && isChar ? "(" + x.S + " as Unicode.Scalar)" : closed ? x.S : x.In(Primary));
            }
            text = sb.Append(template, pos, template.Length - pos).ToString();
            var result = new E(text, Tightness(template)) { Throws = e.Has("throws"), Async = e.Has("async"), Opt = e.Has("optional") || (symbol is IMethodSymbol or IPropertySymbol or IFieldSymbol && TypeOf(symbol) is { } rt2 && IsNullableValue(rt2)) };
            if (e.Has("optional") && TypeOf(symbol) is { IsValueType: true } vt && !IsNullableValue(vt))
                result = new E(result.In(Coalesce + 1) + " ?? " + (DefaultValue(vt) ?? "nil"), Coalesce) { Throws = result.Throws, Async = result.Async };
            // flags: hoist: made on a line of its own first, so that a Task can take it without copying the variables inside it.
            if (e.Has("hoist") && fn != null && !result.Throws && !result.Async)
            {
                string temp = Temp("part");
                Hoisted("let " + temp + " = " + result.S);
                return new E(temp).Plus(parts.ToArray());
            }
            return result.Plus(parts.ToArray());
        }

        /// <summary>The template without the ( ) around all of it; they come back when they are needed.</summary>
        static string Bared(string t)
        {
            if (!t.StartsWith("(") || !t.EndsWith(")") || t.Contains(" as ") || t == "()") return t;
            int depth = 0;
            for (int i = 0; i < t.Length; i++)
            {
                if (t[i] == '(') depth++;
                else if (t[i] == ')' && --depth == 0 && i < t.Length - 1) return t;
                else if (t[i] == ',' && depth == 1) return t;      // a tuple
            }
            return t[1..^1];
        }

        /// <summary>Does the text of a template need ( ) around it when something is put before or after it?</summary>
        static int Tightness(string t)
        {
            t = holes.Replace(t, "x");
            int depth = 0; bool text = false;
            for (int i = 0; i < t.Length; i++)
            {
                if (t[i] == '"' && (i == 0 || t[i - 1] != '\\')) text = !text;
                if (text) continue;
                if ("([{".Contains(t[i])) depth++;
                else if (")]}".Contains(t[i])) depth--;
                else if (t[i] == ' ' && depth == 0 && !(i + 1 < t.Length && t[i + 1] == '{')) return t.Contains(" == ") || t.Contains(" != ") ? Comparison - 1 : Lowest + 1;
            }
            return t.StartsWith("!") || t.StartsWith("-") ? Prefix : Primary;
        }

        // ---- await ----------------------------------------------------------------------------------------

        E Await(ExpressionSyntax e)
        {
            e = Bare(e);
            if (e is InvocationExpressionSyntax { Expression: MemberAccessExpressionSyntax { Name.Identifier.ValueText: "ConfigureAwait" } c }) return Await(c.Expression);
            if (e is InvocationExpressionSyntax v)
            {
                var x = Invocation(v, true);
                if (x.Async || x.S.StartsWith("CS.todo") || Sym(v) is IMethodSymbol { ContainingType.Name: "Task", Name: "FromResult" }) return x;
                return new E(x.In(Primary) + ".value") { Async = true, Throws = true }.Plus(x);
            }
            if (e is ConditionalAccessExpressionSyntax) return Bad(e, "await ?.", "Waiting for something that may be null is not converted.", "Check for null first.");
            if (Sym(e) is IPropertySymbol { Name: "CompletedTask" }) return new E("()");
            var t = Val(e);
            return new E(t.In(Primary) + ".value") { Async = true, Throws = true, Opt = false }.Plus(t);
        }

        // ---- a?.b -----------------------------------------------------------------------------------------

        const string Chained = "\u0001";

        E Chain(ConditionalAccessExpressionSyntax c)
        {
            var left = Expr(c.Expression);
            if (!left.Opt && !c.Expression.ToString().StartsWith(".")) { if (Sym(c.Expression) is { } s) MarkNull(s); }
            string what = left.In(Primary);
            // object?.Event.Invoke(...) and Event?.Invoke(...)
            if (c.WhenNotNull is InvocationExpressionSyntax { Expression: MemberBindingExpressionSyntax { Name.Identifier.ValueText: "Invoke" } } raise && Sym(c.Expression) is IEventSymbol ev)
                return IsSource(ev) ? Raise(left, (IMethodSymbol)Sym(raise), raise) : Todo(c, Label(ev), null, db.Member(ev, "event"), ev.ContainingType);
            var right = Expr(c.WhenNotNull);
            bool isVoid = Sym(Innermost(c.WhenNotNull)) is IMethodSymbol { ReturnsVoid: true };
            string text = right.S;
            if (!left.Opt) return right.With(text.Replace(Chained, what), right.P).Plus(left);       // the next pass knows that it is an optional
            if (text.StartsWith(Chained, StringComparison.Ordinal) && text.Count(x => x == Chained[0]) == 1 && right.P >= Primary)
            {
                string rest = text.Substring(1);
                return new E(what + (rest.StartsWith("(") ? "?" : "?") + rest) { Opt = !isVoid }.Plus(left, right);
            }
            if (right.Async) return Bad(c, "?.", "Waiting for something that may be null is not converted.", "Check for null first.");
            return new E(what + (right.Opt ? ".flatMap" : ".map") + "({ v in " + (right.Throws ? "try " : "") + text.Replace(Chained, "v") + " })") { Opt = !isVoid }.Plus(left, right);
        }
        static ExpressionSyntax Innermost(ExpressionSyntax e) { while (e is ConditionalAccessExpressionSyntax c) e = c.WhenNotNull; return e; }

        E Binding(ExpressionSyntax e)
        {
            if (e is MemberBindingExpressionSyntax m) return Name(m.Name, new E(Chained), null);
            var b = (ElementBindingExpressionSyntax)e;
            var outer = b.Ancestors().OfType<ConditionalAccessExpressionSyntax>().First(c => c.WhenNotNull.Span.Contains(b.Span));
            return ElementOf(new E(Chained), outer.Expression, Type(outer.Expression), Sym(b) as IPropertySymbol, b.ArgumentList.Arguments, b);
        }

        // ---- operators ------------------------------------------------------------------------------------

        E Cast(CastExpressionSyntax c)
        {
            var (from, to) = (Type(c.Expression), Type(c));
            var conv = Model(c).ClassifyConversion(c.SpanStart, Bare(c.Expression), Model(c).GetTypeInfo(c.Type).Type ?? to, true);
            var x = Expr(c.Expression);
            at = c;
            if (conv.IsUserDefined && conv.MethodSymbol != null) return UserConversion(conv.MethodSymbol, x, c);
            if (from == null) return x.Literal || x.S == "nil" ? x : x;
            if (SymbolEqualityComparer.Default.Equals(from, to)) return x;
            var (f, t) = (NotNull(from), NotNull(to));
            if (t.TypeKind == TypeKind.Enum && IsNumber(f))
            {
                if (Model(c.Expression).GetConstantValue(c.Expression) is { HasValue: true } k && IsSource(t) && t.GetMembers().OfType<IFieldSymbol>().FirstOrDefault(m => m.HasConstantValue && Convert.ToInt64(m.ConstantValue) == Convert.ToInt64(k.Value)) is { } named) return new E(TypeName(t) + "." + MemberName(named));
                if (!IsFlags(t)) Note("(" + t.Name + ")", c, "A number that is not one of the values of " + t.Name + " stops the app here. C# allows any number.");
                return Unwrap(x) is var n ? n.With(TypeName(t) + "(rawValue: " + Number(n, f, compilation.GetSpecialType(SpecialType.System_Int32), false).S + ")" + (IsFlags(t) ? "" : "!"), Primary, false) : null;
            }
            if (f.TypeKind == TypeKind.Enum && IsNumber(t)) return Unwrap(x) is var v ? Number(v.With(v.In(Primary) + ".rawValue"), compilation.GetSpecialType(SpecialType.System_Int32), t, true) : null;
            if (IsNumber(f) && IsNumber(t))
            {
                if (IsNullableValue(from) && !IsNullableValue(to)) x = Unwrap(x);
                var r = Change(x, from, to, c, true);
                return !r.Literal || t.SpecialType is SpecialType.System_Int32 or SpecialType.System_Double ? r : r.With(TypeName(t) + "(" + r.S + ")");
            }
            if (Copies(t) && Copies(f) || conv.IsIdentity || conv.IsImplicit && t.SpecialType != SpecialType.System_Object && !conv.IsUnboxing) return Change(x, from, to, c, true);
            if (t.SpecialType == SpecialType.System_Object) return x;
            if (IsNullableValue(from) && SymbolEqualityComparer.Default.Equals(f, to)) return Unwrap(x);
            Use(db.Syntax("cast"), null);
            bool keep = x.Opt && !t.IsValueType && !(c.Parent is MemberAccessExpressionSyntax || c.Parent is ParenthesizedExpressionSyntax { Parent: MemberAccessExpressionSyntax });
            if (keep) return x.With(x.In(Casting + 1) + " as! " + TypeName(t) + "?", Casting, true);
            bool compared = c.Parent is BinaryExpressionSyntax cb && cb.Left == c && cb.Kind() is SyntaxKind.LessThanExpression or SyntaxKind.LessThanOrEqualExpression or SyntaxKind.GreaterThanExpression or SyntaxKind.GreaterThanOrEqualExpression;
            return Unwrap(x) is var y ? compared ? y.With("(" + y.In(Casting) + " as! " + TypeName(t) + ")", Primary) : y.With(y.In(Casting) + " as! " + TypeName(t), Casting) : null;
        }

        static readonly Dictionary<SyntaxKind, (string Op, int P)> operators = new()
        {
            [SyntaxKind.AddExpression] = ("+", Add), [SyntaxKind.SubtractExpression] = ("-", Add), [SyntaxKind.MultiplyExpression] = ("*", Times), [SyntaxKind.DivideExpression] = ("/", Times), [SyntaxKind.ModuloExpression] = ("%", Times),
            [SyntaxKind.BitwiseAndExpression] = ("&", Times), [SyntaxKind.BitwiseOrExpression] = ("|", Add), [SyntaxKind.ExclusiveOrExpression] = ("^", Add), [SyntaxKind.LeftShiftExpression] = ("<<", Shift), [SyntaxKind.RightShiftExpression] = (">>", Shift), [SyntaxKind.UnsignedRightShiftExpression] = (">>>", Shift),
            [SyntaxKind.EqualsExpression] = ("==", Comparison), [SyntaxKind.NotEqualsExpression] = ("!=", Comparison), [SyntaxKind.LessThanExpression] = ("<", Comparison), [SyntaxKind.LessThanOrEqualExpression] = ("<=", Comparison), [SyntaxKind.GreaterThanExpression] = (">", Comparison), [SyntaxKind.GreaterThanOrEqualExpression] = (">=", Comparison),
            [SyntaxKind.LogicalAndExpression] = ("&&", And), [SyntaxKind.LogicalOrExpression] = ("||", Or)
        };

        E Binary(BinaryExpressionSyntax b)
        {
            var kind = b.Kind();
            if (kind == SyntaxKind.CoalesceExpression) return CoalesceOf(b);
            if (kind == SyntaxKind.AsExpression) { var l = Expr(b.Left); /* as? takes an optional as it is: null gives null, as in C# */ return new E(l.In(Casting) + " as? " + TypeName(NotNull(Model(b).GetTypeInfo(b.Right).Type)), Casting) { Opt = true }.Plus(l); }
            if (kind == SyntaxKind.IsExpression)
            {
                var l = Expr(b.Left);
                if (Sym(b.Right) is not ITypeSymbol t) { var r = Conv(b.Right); return new E(l.In(Comparison + 1) + " == " + r.In(Comparison + 1), Comparison).Plus(l, r); }
                return new E(l.In(Casting) + " is " + TypeName(t), Casting).Plus(l);
            }
            if (kind == SyntaxKind.AddExpression && Type(b)?.SpecialType == SpecialType.System_String) return Concat(b);
            if (IsNull(b.Right) || IsNull(b.Left))
            {
                var node = IsNull(b.Right) ? b.Left : b.Right;
                if (Sym(node) is IEventSymbol evt && IsSource(evt)) return Expr(node) is var list ? list.With((kind == SyntaxKind.EqualsExpression ? "" : "!") + list.In(Primary) + ".isEmpty", kind == SyntaxKind.EqualsExpression ? Primary : Prefix, false) : null;
                var x = Expr(node);
                if (!x.Opt && Sym(node) is { } s && !(TypeOf(s)?.IsValueType ?? true)) MarkNull(s);
                if (LooksInside(node)) x = x.With("CS.plain(" + x.S + ")");
                return x.With(x.In(Comparison + 1) + " " + operators[kind].Op + " nil", Comparison, false);
            }
            var method = Sym(b) as IMethodSymbol;
            if (method != null && method.MethodKind == MethodKind.UserDefinedOperator && !IsNumber(method.ContainingType) && method.ContainingType.SpecialType is SpecialType.None or SpecialType.System_DateTime)
            {
                var (p, q) = (Val(b.Left), Val(b.Right));
                if (IsSource(method)) return new E(p.In(operators[kind].P) + " " + operators[kind].Op + " " + q.In(operators[kind].P + 1), operators[kind].P) { Throws = Of(method).Throws, Opt = IsOpt(method) }.Plus(p, q);
                var entry = db.Member(method);
                if (entry?.Swift == null) return Todo(b, method.ContainingType.Name + " " + b.OperatorToken.Text, method.ReturnType, entry ?? db.Type(method.ContainingType), method.ContainingType);
                return Apply(entry, entry.Swift, null, null, method, new List<Arg> { new() { Raw = p }, new() { Raw = q } }, b);
            }
            if (operators[kind].P == Comparison && Type(b.Left)?.SpecialType == SpecialType.System_Char && Type(b.Right)?.SpecialType == SpecialType.System_Char)
            {
                var (p, q) = (Expr(b.Left), Expr(b.Right));
                if (p.Literal && q.Literal) p = p.With(p.S + " as Unicode.Scalar", Casting);
                return new E(p.In(Comparison + 1) + " " + operators[kind].Op + " " + q.In(Comparison + 1), Comparison).Plus(p, q);
            }
            return Operate(kind, Conv(b.Left), Conv(b.Right), Model(b).GetTypeInfo(b.Left).ConvertedType, Model(b).GetTypeInfo(b.Right).ConvertedType, b);
        }

        E Operate(SyntaxKind kind, E l, E r, ITypeSymbol lt, ITypeSymbol rt, SyntaxNode node)
        {
            var (op, p) = operators[kind];
            var t = NotNull(lt ?? rt);
            E Make(string o, int prec) => new E(l.In(prec == Comparison ? prec + 1 : prec) + " " + o + " " + r.In(prec + 1), prec).Plus(l, r);
            if (kind is SyntaxKind.EqualsExpression or SyntaxKind.NotEqualsExpression)
            {
                bool not = kind == SyntaxKind.NotEqualsExpression;
                if (t.TypeKind == TypeKind.Delegate) return Bad(node, "comparing delegates", "Swift cannot compare functions.", "Keep a separate name or number to compare.");
                if (t.SpecialType == SpecialType.System_Object || rt?.SpecialType == SpecialType.System_Object || t.TypeKind == TypeKind.TypeParameter || !IsSource(t) && !IsValue(t) && db.Type(t)?.Has("class") != true) return new E((not ? "!" : "") + "CS.same(" + l.S + ", " + r.S + ")", not ? Prefix : Primary).Plus(l, r);
                if (Copies(t)) { Note("==", node, "C# checks here if it is the very same collection. Swift compares what is in it."); return Make(op, p); }
                if (!IsValue(t) && !(t is INamedTypeSymbol { IsRecord: true })) return t.TypeKind == TypeKind.Interface && !ClassOnly((INamedTypeSymbol)t) ? new E((not ? "!" : "") + "CS.same(" + l.S + ", " + r.S + ")", not ? Prefix : Primary).Plus(l, r) : Make(not ? "!==" : "===", p);
                return Make(op, p);
            }
            if (kind is SyntaxKind.LogicalAndExpression or SyntaxKind.LogicalOrExpression)
            {
                l = Unwrap(l); r = Unwrap(r);
                // Swift cannot wait on the right side of && and ||.
                if (r.Async) return new E(kind == SyntaxKind.LogicalAndExpression ? l.In(Ternary + 1) + " ? " + r.In(Ternary + 1) + " : false" : l.In(Ternary + 1) + " ? true : " + r.In(Ternary + 1), Ternary).Plus(l, r);
                return Make(op, p);
            }
            if (l.Opt || r.Opt)
            {
                // With a null on either side, C# compares to false and calculates to null.
                bool compare = p == Comparison;
                var inner = Operate(kind, new E("a"), new E("b"), NotNull(lt), NotNull(rt), node);
                return new E("CS.lift(" + l.S + ", " + r.S + ", { a, b in " + inner.S + " })" + (compare ? " ?? false" : ""), compare ? Coalesce : Primary) { Opt = !compare }.Plus(l, r);
            }
            if (t.SpecialType == SpecialType.System_Boolean) return op == "^" ? Make("!=", Comparison) : new E("CS." + (op == "&" ? "and" : "or") + "(" + l.S + ", " + r.S + ")").Plus(l, r);
            if (t.TypeKind == TypeKind.Enum)
            {
                if (IsFlags(t)) return op switch { "|" => new E(l.In(Primary) + ".union(" + r.S + ")").Plus(l, r), "&" => new E(l.In(Primary) + ".intersection(" + r.S + ")").Plus(l, r), "^" => new E(l.In(Primary) + ".symmetricDifference(" + r.S + ")").Plus(l, r), _ => Bad(node, op, "Not converted for a [Flags] enum.") };
                if (op is "+" or "-") return Bad(node, "enum " + op, "Calculating with enum values is not converted.", "Cast to int first.");
                l = l.With(l.In(Primary) + ".rawValue"); if (rt?.TypeKind == TypeKind.Enum) r = r.With(r.In(Primary) + ".rawValue");
                return Make(op, p);
            }
            if (kind == SyntaxKind.ModuloExpression && (IsFloat(t) || t.SpecialType == SpecialType.System_Decimal)) return t.SpecialType == SpecialType.System_Decimal ? new E("CS.remainder(" + l.S + ", " + r.S + ")").Plus(l, r) : new E(l.In(Primary) + ".truncatingRemainder(dividingBy: " + r.S + ")").Plus(l, r);
            bool unsigned = t.SpecialType is SpecialType.System_UInt32 or SpecialType.System_UInt64, small = t.SpecialType is SpecialType.System_Int32;
            if (kind is SyntaxKind.LeftShiftExpression or SyntaxKind.RightShiftExpression or SyntaxKind.UnsignedRightShiftExpression)
            {
                string bits = t.SpecialType is SpecialType.System_Int32 or SpecialType.System_UInt32 ? "31" : "63";
                string amount = int.TryParse(r.S, out int a) && a >= 0 && a <= int.Parse(bits) ? r.S : "(" + r.S + " & " + bits + ")";
                if (kind == SyntaxKind.UnsignedRightShiftExpression) return small ? new E("CS.int32(Int(UInt32(truncatingIfNeeded: " + l.S + ") >> " + amount + "))").Plus(l, r) : new E(l.In(Shift) + " >> " + amount, Shift).Plus(l, r);
                var s = new E(l.In(Shift) + " " + op + " " + amount, Shift).Plus(l, r);
                return small && op == "<<" ? s.With("CS.int32(" + s.S + ")") : s;
            }
            if (op is "+" or "-" or "*" && IsInteger(t))
            {
                if (unsigned) return Make("&" + op, p);
                if (wrap) return Make("&" + op, p) is var e && small ? e.With("CS.int32(" + e.S + ")") : e;
                if (op == "*" && db.Syntax("integer arithmetic") is { } note) { var old = at; at = node; Use(note, null); at = old; }
            }
            return Make(op, p);
        }

        E CoalesceOf(BinaryExpressionSyntax b)
        {
            var l = Expr(b.Left);
            if (!l.Opt && Sym(b.Left) is { } s) MarkNull(s);
            if (LooksInside(b.Left)) l = l.With("CS.plain(" + l.S + ")", Primary, true);
            var (lt, t) = (Type(b.Left), Type(b));
            if (lt != null && t != null && IsNumber(NotNull(lt)) && !SymbolEqualityComparer.Default.Equals(NotNull(lt), NotNull(t))) l = Change(l, lt, t, b.Left, false);
            var r = Conv(b.Right);
            if (r.Async) return Bad(b, "??", "Swift cannot wait on the right side of ??.", "Put the awaited value in a variable first.");
            return new E(l.In(Coalesce + 1) + " ?? " + r.In(Coalesce), Coalesce) { Opt = r.Opt }.Plus(l, r);
        }

        /// <summary>"a" + b + "c" becomes "a\(b)c".</summary>
        E Concat(BinaryExpressionSyntax b)
        {
            var parts = new List<ExpressionSyntax>();
            void Walk(ExpressionSyntax e)
            {
                var x = Bare(e);
                if (x is BinaryExpressionSyntax { RawKind: (int)SyntaxKind.AddExpression } c && Type(c)?.SpecialType == SpecialType.System_String) { Walk(c.Left); Walk(c.Right); } else parts.Add(x);
            }
            Walk(b);
            var list = parts.Select(p => (E: Expr(p), T: Type(p))).ToList();
            var sb = new StringBuilder("\"");
            foreach (var (x, t) in list) sb.Append(x.S == "nil" ? "" : x.Literal && t?.SpecialType is SpecialType.System_String or SpecialType.System_Char ? x.S[1..^1] : x.S.StartsWith("\"") && t?.SpecialType == SpecialType.System_String && !x.Opt && x.P == Primary && IsOneLiteral(x.S) ? x.S[1..^1] : Part(x, t));
            return new E(sb.Append('"').ToString()) { Literal = list.All(x => x.E.Literal) && false }.Plus(list.Select(x => x.E).ToArray());
        }
        static bool IsOneLiteral(string s) => StripText(s) is var t && t.StartsWith("\"") && t.EndsWith("\"") && t.Count(c => c == '"') % 2 == 0 && Regex.Replace(t, @"\((?>[^()]+|(?<o>\()|(?<-o>\)))*\)", "") == "\"\"";

        E Unary(PrefixUnaryExpressionSyntax p)
        {
            switch (p.Kind())
            {
                case SyntaxKind.LogicalNotExpression:
                {
                    var x = Val(p.Operand);
                    if (p.Operand is ParenthesizedExpressionSyntax { Expression: BinaryExpressionSyntax } or IsPatternExpressionSyntax || x.P < Prefix) return x.With("!(" + x.S + ")", Prefix);
                    return x.With(x.S.StartsWith("!") ? x.S.Substring(1) : "!" + x.S, x.S.StartsWith("!") ? Primary : Prefix);
                }
                case SyntaxKind.UnaryMinusExpression:
                case SyntaxKind.UnaryPlusExpression:
                {
                    if (Model(p).GetConstantValue(p) is { HasValue: true } k && Bare(p.Operand) is LiteralExpressionSyntax) return Constant(k.Value, Type(p));
                    if (Sym(p) is IMethodSymbol { MethodKind: MethodKind.UserDefinedOperator } m && !IsSource(m) && !IsNumber(m.ContainingType))
                        return db.Member(m) is { Swift: not null } en ? Apply(en, en.Swift, null, null, m, new List<Arg> { new() { Raw = Val(p.Operand) } }, p) : Todo(p, m.ContainingType.Name + " -", m.ReturnType, db.Member(m), m.ContainingType);
                    var x = Conv(p.Operand);
                    if (p.IsKind(SyntaxKind.UnaryPlusExpression)) return x;
                    if (x.Opt) return x.With(x.In(Primary) + ".map({ v in -v })");
                    return x.With("-" + (x.S.StartsWith("-") ? "(" + x.S + ")" : x.In(Primary)), Prefix);
                }
                case SyntaxKind.BitwiseNotExpression:
                {
                    var x = Val(p.Operand);
                    if (Type(p)?.TypeKind == TypeKind.Enum) return x.With("CS.without(" + x.S + ")");
                    return x.With("~" + x.In(Primary), Prefix);
                }
                case SyntaxKind.PreIncrementExpression: return Step(p.Operand, "preIncrement", p);
                case SyntaxKind.PreDecrementExpression: return Step(p.Operand, "preDecrement", p);
                case SyntaxKind.IndexExpression: return Bad(p, "^", "An index from the end can only be used directly inside [ ].");
                default: return BadSyntax(p, "unsafe");
            }
        }

        E Postfix(PostfixUnaryExpressionSyntax p)
        {
            if (p.IsKind(SyntaxKind.SuppressNullableWarningExpression)) return Expr(p.Operand) is var x && x.S == "nil" ? x : Unwrap(x);
            return Step(p.Operand, p.IsKind(SyntaxKind.PostIncrementExpression) ? "postIncrement" : "postDecrement", p);
        }
        E Step(ExpressionSyntax target, string how, SyntaxNode node)
        {
            if (!IsNumber(Type(target))) return Bad(node, "++", "++ and -- inside another expression are only converted for numbers.");
            var x = LValue(target);
            if (x == null) return Bad(node, "++", "This property cannot be changed inside another expression in Swift.", "Put it on a line of its own.");
            return x.With("CS." + how + "(&" + x.S + ")", Primary, false);
        }

        // ---- changing things ------------------------------------------------------------------------------

        /// <summary>Something that can be on the left of "=", or null if Swift sets it in another way.</summary>
        E LValue(ExpressionSyntax e)
        {
            e = Bare(e);
            var s = Sym(e);
            if (s is IPropertySymbol p && !IsSource(p) && !p.ContainingType.IsAnonymousType && db.Member(p) is var entry)
            {
                if (entry?.Set == null) return null;
                if (entry.Set != "yes") return null;
            }
            MarkReassigned(s);
            MutateRoot(e);
            var x = Expr(e);
            // dictionary[key]! cannot be assigned to
            return s is IPropertySymbol { IsIndexer: true } && x.S.EndsWith("!") && !x.Opt ? x.With(x.S) : x;
        }

        /// <summary>The variable that holds this value is changed, because Swift keeps structs and collections inside the variable.</summary>
        void MutateRoot(ExpressionSyntax e)
        {
            e = Bare(e);
            switch (e)
            {
                case IdentifierNameSyntax:
                    var s = Sym(e);
                    if (s == null) return;
                    MarkMutated(s);
                    if (s is ILocalSymbol && s.DeclaringSyntaxReferences.FirstOrDefault()?.GetSyntax() is ForEachStatementSyntax f && Copies(TypeOf(s)))
                        Issue("syntax", s.Name, e, "This changes a collection that comes from a foreach. In Swift that is a copy, so the original would not change.", "Use a for loop and change list[i] directly.");
                    if (s is IFieldSymbol or IPropertySymbol && !s.IsStatic && fn != null && s.ContainingType.IsValueType) fn.MarkMutating();
                    break;
                case MemberAccessExpressionSyntax m:
                    if (Sym(m) is { } ms) MarkMutated(ms);
                    if (Sym(m.Expression) is not INamespaceOrTypeSymbol && IsValue(Type(m.Expression))) MutateRoot(m.Expression);
                    break;
                case ElementAccessExpressionSyntax x: if (IsValue(Type(x.Expression))) MutateRoot(x.Expression); break;
                case PostfixUnaryExpressionSyntax p: MutateRoot(p.Operand); break;
                case ThisExpressionSyntax: if (fn != null) fn.MarkMutating(); break;
                case InvocationExpressionSyntax or ConditionalExpressionSyntax or BinaryExpressionSyntax or CastExpressionSyntax:
                    if (Copies(Type(e))) Issue("syntax", OneLine(e.ToString()), e, "This changes a collection that another method returned. In Swift that is a copy, so the original would not change.", "Change the collection where it is stored.");
                    break;
            }
        }

        /// <summary>An assignment as a statement.</summary>
        void AssignLine(AssignmentExpressionSyntax a)
        {
            var left = Bare(a.Left);
            var s = Sym(left);
            if (left is TupleExpressionSyntax or DeclarationExpressionSyntax) { Deconstruct(a); return; }
            if (s is IDiscardSymbol || left is IdentifierNameSyntax { Identifier.ValueText: "_" } && s == null) { var d = Expr(a.Right); Stmt("_ = " + Out(d)); return; }
            if (s is IEventSymbol ev) { EventLine(a, ev); return; }
            if (a.IsKind(SyntaxKind.CoalesceAssignmentExpression))
            {
                MarkNull(s);
                var t = LValue(left);
                if (t == null) { Stmt(Out(Bad(a, "??=", "This property cannot be set that way in Swift."))); return; }
                var v = Into(a.Right, s);
                Open2("if " + Out(t.With(t.S, Primary, false)) + " == nil"); Stmt(t.S + " = " + Out(v)); Close(); return;
            }
            if (s is IPropertySymbol { SetMethod: null } g && IsSource(g) && g.ContainingType.TypeKind != TypeKind.Interface && !g.IsIndexer) { }   // set in the constructor
            bool simple = a.IsKind(SyntaxKind.SimpleAssignmentExpression);
            if (s is IPropertySymbol p && !IsSource(p) && !p.ContainingType.IsAnonymousType)
            {
                var entry = db.Member(p);
                if (entry?.Set == null) { Stmt(Out(Todo(a, "setting " + Label(p), null, entry?.Swift != null ? null : entry ?? db.Type(p.ContainingType) ?? db.Area(p.ContainingType), p.ContainingType))); return; }
                if (entry.Set == "none") { var old = at; at = a; Use(entry, a); at = old; Line("// Left out, it has no meaning on an iPhone: " + OneLine(a.ToString())); return; }
                if (entry.Set != "yes" || p.IsIndexer)
                {
                    var self = left is MemberAccessExpressionSyntax m ? Receiver(m) : left is ElementAccessExpressionSyntax el ? Unwrap(Expr(el.Expression)) : new E("self");
                    var selfNode = left is MemberAccessExpressionSyntax m2 ? m2.Expression : (left as ElementAccessExpressionSyntax)?.Expression;
                    if (selfNode != null && IsValue(Type(selfNode))) MutateRoot(selfNode);
                    var args = left is ElementAccessExpressionSyntax el2 ? Bind(p.Parameters, el2.ArgumentList.Arguments) : null;
                    E value = simple ? Val(a.Right) : Compound(a, Unwrap(Expr(left)));
                    if (simple && (IsNullableValue(p.Type) || p.Type.SpecialType == SpecialType.System_Object)) value = Conv(a.Right);
                    if (value == null) return;
                    if (IsNull(a.Right) && p.IsIndexer && entry.Swift?.EndsWith("]!") == true) Note("null", a, "Setting a dictionary item to null removes it in Swift.");
                    string template = entry.Set == "yes" ? entry.Swift.TrimEnd('!') + " = {value}" : entry.Set;
                    var only = new Entry { Form = entry.Form, Kind = entry.Kind, Key = entry.Key, Imports = entry.Imports, Notes = entry.Set == "yes" && p.IsIndexer ? new() : entry.Notes };
                    if ((entry.Has("throws") || entry.Has("setthrows")) && entry.Set != "yes") only.Flags.Add("throws");
                    var setter = ApplyIndexed(only, template, self, selfNode, p, args, a, value);
                    Stmt(Out(setter));
                    return;
                }
            }
            if (IsNull(a.Right)) MarkNull(s);
            if (!simple)
            {
                var opSymbol = Sym(a) as IMethodSymbol;
                var target = LValue(left);
                var lt = Type(left);
                if (lt?.SpecialType == SpecialType.System_String && a.IsKind(SyntaxKind.AddAssignmentExpression))
                {
                    var add = Str(Expr(a.Right), Type(a.Right));
                    if (target.Opt) Stmt(target.S + " = " + Out(add.With("(" + target.S + " ?? \"\") + " + add.In(Add + 1), Add)));
                    else Line2(target, " += ", add);
                    return;
                }
                string op = a.OperatorToken.Text.TrimEnd('=');
                bool plain = IsNumber(lt) && SymbolEqualityComparer.Default.Equals(lt, opSymbol?.ReturnType) && op is "+" or "-" or "*" or "/" or "%" or "&" or "|" or "^" or ">>" && !(op == "%" && !IsInteger(lt)) && !wrap
                    && lt.SpecialType is not (SpecialType.System_UInt32 or SpecialType.System_UInt64) && lt.SpecialType != SpecialType.System_Boolean && !target.Opt;
                var same = opSymbol != null && IsSource(opSymbol);
                if (plain)
                {
                    var r = Val(a.Right);
                    var want = opSymbol.Parameters.Length > 1 ? opSymbol.Parameters[1].Type : lt;
                    if (Model(a.Right).GetTypeInfo(a.Right).ConvertedType is { } ct && !SymbolEqualityComparer.Default.Equals(ct, want)) r = Change(r, ct, want, a.Right, false);
                    Line2(target, " " + op + "= ", r);
                    return;
                }
                var all = Compound(a, target);
                if (all != null) Line2(target, " = ", all);
                return;
            }
            var x = LValue(left);
            if (x == null) { Stmt(Out(Todo(a, OneLine(left.ToString()), null))); return; }
            var value2 = Into(a.Right, s is IPropertySymbol { IsIndexer: true } && !IsSource(s) ? null : s);
            if (s == null && left is ElementAccessExpressionSyntax) value2 = Unwrap(value2);   // an item of an array
            if (s is IPropertySymbol sp && !sp.IsIndexer && IsSource(sp) && value2.Async) { }
            Line2(x, " = ", value2);
        }

        E ApplyIndexed(Entry e, string template, E self, ExpressionSyntax selfNode, IPropertySymbol p, List<Arg> args, SyntaxNode node, E value)
        {
            if (args != null) for (int i = 0; i < args.Count; i++) { var v = ArgFor(args[i], p.Parameters[i], false); if (FoldsKeys(selfNode, p, p.Parameters[i])) v = v.With("CS.str(" + v.S + ").lowercased()", Primary, false); template = template.Replace("{" + i + "}", "\u0002" + i); value.Plus(v); args[i] = new Arg { Raw = v }; }
            var r = Apply(e, template, self, selfNode, null, null, node, p, value);
            if (args != null) for (int i = 0; i < args.Count; i++) r.S = r.S.Replace("\u0002" + i, args[i].Raw.S);
            r.Opt = false;
            return r;
        }

        /// <summary>The right side of "x = x op y" for "x op= y", with the conversions C# does.</summary>
        E Compound(AssignmentExpressionSyntax a, E target)
        {
            var m = Sym(a) as IMethodSymbol;
            var lt = Type(a.Left);
            var kind = a.Kind() switch
            {
                SyntaxKind.AddAssignmentExpression => SyntaxKind.AddExpression, SyntaxKind.SubtractAssignmentExpression => SyntaxKind.SubtractExpression, SyntaxKind.MultiplyAssignmentExpression => SyntaxKind.MultiplyExpression, SyntaxKind.DivideAssignmentExpression => SyntaxKind.DivideExpression,
                SyntaxKind.ModuloAssignmentExpression => SyntaxKind.ModuloExpression, SyntaxKind.AndAssignmentExpression => SyntaxKind.BitwiseAndExpression, SyntaxKind.OrAssignmentExpression => SyntaxKind.BitwiseOrExpression, SyntaxKind.ExclusiveOrAssignmentExpression => SyntaxKind.ExclusiveOrExpression,
                SyntaxKind.LeftShiftAssignmentExpression => SyntaxKind.LeftShiftExpression, SyntaxKind.RightShiftAssignmentExpression => SyntaxKind.RightShiftExpression, _ => SyntaxKind.None
            };
            if (kind == SyntaxKind.None || m == null && lt?.TypeKind != TypeKind.Enum)
            {
                if (lt?.TypeKind == TypeKind.Delegate) { Stmt(Out(Bad(a, "delegate " + a.OperatorToken.Text, "Adding functions together is only converted for events.", "Use 'event', or keep a list of functions."))); return null; }
                Stmt(Out(Bad(a, a.OperatorToken.Text, "The converter does not handle this yet."))); return null;
            }
            if (lt.SpecialType == SpecialType.System_String) { var add = Str(Expr(a.Right), Type(a.Right)); return add.With(target.In(Add) + " + " + add.In(Add + 1), Add).Plus(target); }
            var r = Conv(a.Right);
            if (m != null && m.MethodKind == MethodKind.UserDefinedOperator && !IsNumber(m.ContainingType) && m.ContainingType.SpecialType is SpecialType.None or SpecialType.System_DateTime)
            {
                if (IsSource(m)) return new E(target.In(operators[kind].P) + " " + operators[kind].Op + " " + r.In(operators[kind].P + 1), operators[kind].P) { Throws = Of(m).Throws }.Plus(target, r);
                var entry = db.Member(m);
                if (entry?.Swift == null) { Stmt(Out(Todo(a, m.ContainingType.Name + " " + a.OperatorToken.Text, null, entry, m.ContainingType))); return null; }
                return Apply(entry, entry.Swift, null, null, m, new List<Arg> { new() { Raw = target }, new() { Raw = r } }, a);
            }
            var rt = Model(a.Right).GetTypeInfo(a.Right).ConvertedType;
            var (pl, pr) = m == null ? (lt, rt) : (m.Parameters[0].Type, m.Parameters[1].Type);
            var left = Change(target, lt, pl, null, false);
            if (!SymbolEqualityComparer.Default.Equals(rt, pr)) r = Change(r, rt, pr, a.Right, false);
            var res = Operate(kind, left, r, pl, pr, a);
            return m == null ? res : Change(res, m.ReturnType, lt, null, true) is var z && SymbolEqualityComparer.Default.Equals(m.ReturnType, lt) ? res : z;
        }

        void Deconstruct(AssignmentExpressionSyntax a)
        {
            var right = Val(a.Right);
            var type = Type(a.Right) ?? Model(a.Right).GetTypeInfo(a.Right).ConvertedType;
            if (type is not INamedTypeSymbol { IsTupleType: true }) { if (a.Right is not TupleExpressionSyntax) { Stmt(Out(Bad(a, "deconstruction", "Only tuples can be taken apart this way."))); return; } }
            if (a.Left is DeclarationExpressionSyntax { Designation: ParenthesizedVariableDesignationSyntax p })
            {
                var names = p.Variables.Select(v => v is SingleVariableDesignationSyntax s ? Declare(Model(s).GetDeclaredSymbol(s)) : "_").ToList();
                bool change = p.Variables.OfType<SingleVariableDesignationSyntax>().Any(v => NeedsVar(Model(v).GetDeclaredSymbol(v)));
                foreach (var v in p.Variables) if (v is ParenthesizedVariableDesignationSyntax) Issue("syntax", "deconstruction", v, "A tuple inside a tuple cannot be taken apart here.");
                Stmt((change ? "var" : "let") + " (" + string.Join(", ", names) + ") = " + Out(right));
                return;
            }
            var t = (TupleExpressionSyntax)a.Left;
            if (t.Arguments.All(x => x.Expression is DeclarationExpressionSyntax))
            {
                var ds = t.Arguments.Select(x => ((DeclarationExpressionSyntax)x.Expression).Designation).ToList();
                bool change = ds.OfType<SingleVariableDesignationSyntax>().Any(v => NeedsVar(Model(v).GetDeclaredSymbol(v)));
                Stmt((change ? "var" : "let") + " (" + string.Join(", ", ds.Select(d => d is SingleVariableDesignationSyntax s ? Declare(Model(s).GetDeclaredSymbol(s)) : "_")) + ") = " + Out(right));
                return;
            }
            var lefts = t.Arguments.Select(x => x.Expression is IdentifierNameSyntax { Identifier.ValueText: "_" } ? new E("_") : x.Expression is DeclarationExpressionSyntax d ? Hoist(d) : LValue(x.Expression)).ToList();
            if (lefts.Contains(null)) { Stmt(Out(Bad(a, "deconstruction", "One of these properties cannot be set this way in Swift."))); return; }
            Stmt("(" + string.Join(", ", lefts.Select(l => l.S)) + ") = " + Out(right.Plus(lefts.ToArray())));
        }

        /// <summary>An assignment inside another expression: while ((line = r.ReadLine()) != null)</summary>
        E AssignValue(AssignmentExpressionSyntax a)
        {
            var s = Sym(a.Left);
            if (a.Left is TupleExpressionSyntax || s is IEventSymbol) return Bad(a, "assignment", "This assignment inside another expression is not converted.", "Put it on a line of its own.");
            if (a.IsKind(SyntaxKind.CoalesceAssignmentExpression)) MarkNull(s);
            var x = LValue(a.Left);
            if (x != null && s is IPropertySymbol { IsIndexer: true } ip && a.IsKind(SyntaxKind.SimpleAssignmentExpression) && !x.Throws && !x.Async)
            {
                bool missing = !IsSource(ip) && x.S.EndsWith("]!");
                var given = IsSource(ip) ? Into(a.Right, ip) : Item(a.Right, ip.Type);
                return new E("CS.set(&" + (missing ? x.S[..^1] : x.S) + ", " + given.S + ")" + (missing ? "!" : "")) { Opt = x.Opt }.Plus(x, given);
            }
            if (x == null || s is IPropertySymbol { IsIndexer: true }) return Bad(a, "assignment", "This assignment inside another expression is not converted.", "Put it on a line of its own.");
            if (a.IsKind(SyntaxKind.CoalesceAssignmentExpression)) { var d = Into(a.Right, s); return new E("CS.setIfNil(&" + x.S + ", " + d.S + ")").Plus(x, d); }
            var v = a.IsKind(SyntaxKind.SimpleAssignmentExpression) ? Into(a.Right, s) : Compound(a, x);
            return v == null ? new E("()") : new E("CS.set(&" + x.S + ", " + v.S + ")") { Opt = x.Opt }.Plus(x, v);
        }

        // ---- events ---------------------------------------------------------------------------------------

        void EventLine(AssignmentExpressionSyntax a, IEventSymbol ev)
        {
            if (!a.IsKind(SyntaxKind.AddAssignmentExpression)) { Stmt(Out(BadSyntax(a, "event -="))); return; }
            var h = EventHandler(a.Right);
            E self = a.Left is MemberAccessExpressionSyntax m ? Receiver(m) : new E(ev.IsStatic ? "" : "self");
            if (IsSource(ev)) { Stmt(Out(new E((ev.IsStatic ? TypeName(ev.ContainingType) : self.In(Primary)) + "." + MemberName(ev) + ".append(" + h.S + ")").Plus(self))); return; }
            var entry = db.Member(ev, "event");
            if (entry?.Swift == null) { Stmt(Out(Todo(a, Label(ev), null, entry ?? db.Type(ev.ContainingType) ?? db.Area(ev.ContainingType), ev.ContainingType))); return; }
            Stmt(Out(Apply(entry, entry.Swift, self, (a.Left as MemberAccessExpressionSyntax)?.Expression, null, null, a, ev, h)));
        }

        E EventHandler(ExpressionSyntax e)
        {
            e = Bare(e);
            if (e is BaseObjectCreationExpressionSyntax { ArgumentList.Arguments.Count: 1 } o && Type(o)?.TypeKind == TypeKind.Delegate) e = Bare(o.ArgumentList.Arguments[0].Expression);
            // Events accept closures that can fail, so failing here does not change other types.
            var x = e is AnonymousFunctionExpressionSyntax l ? Lambda(l, true, true) : Sym(e) is IMethodSymbol g ? Group(g, e is MemberAccessExpressionSyntax gm ? Receiver(gm) : null, (e as MemberAccessExpressionSyntax)?.Expression, e, true) : Val(e);
            x.Throws = false;
            return x;
        }

        E Raise(E target, IMethodSymbol invoke, InvocationExpressionSyntax v)
        {
            var args = Bind(invoke, v.ArgumentList.Arguments).Select((a, i) => IsNull(a.Node) ? new E("nil") : ArgFor(a, invoke.Parameters[i], false)).ToArray();
            return new E("CS.raiseEvent(" + target.S + ", { handler in try handler(" + string.Join(", ", args.Select(a => a.S)) + ") })") { Throws = true }.Plus(args);
        }

        // ---- new ------------------------------------------------------------------------------------------

        E Creation(BaseObjectCreationExpressionSyntax o)
        {
            var t = Type(o) ?? Model(o).GetTypeInfo(o).ConvertedType;
            var given = o.ArgumentList?.Arguments ?? default;
            if (t == null || t is IErrorTypeSymbol) { string n = (o as ObjectCreationExpressionSyntax)?.Type.ToString() ?? "new"; Issue("missing", n, o, "This type is not part of .NET and is not in the opened files.", "Open the file that contains it, or add it to database\\custom.txt."); return Fail(o, "new " + n, compilation.GetSpecialType(SpecialType.System_Object)); }
            if (t.TypeKind == TypeKind.Delegate) return given.Count == 1 ? Expr(given[0].Expression) : Bad(o, "new " + t.Name, "The converter does not handle this yet.");
            if (t.TypeKind == TypeKind.TypeParameter) return BadSyntax(o, "new T()");
            if (IsNullableValue(t)) return given.Count == 1 ? Val(given[0].Expression) : new E("nil") { Opt = true };
            var ctor = Sym(o) as IMethodSymbol;
            E made;
            if (IsSource(t))
            {
                var args = ctor == null ? new List<E>() : Arguments(ctor.OriginalDefinition, Bind(ctor, given), 0, o);
                made = new E(TypeName(t) + "(" + string.Join(", ", args.Select(a => a.S)) + ")") { Throws = ctor != null && Of(ctor).Throws }.Plus(args.ToArray());
            }
            else
            {
                var entry = ctor == null ? null : db.Member(ctor, "new");
                if (entry?.Swift != null && db.Type(t) is { Unsupported: null } made0) { var old = at; at = o; Use(made0, t); at = old; }
                // When it is an argument that Swift has no form for, that is the reason to show.
                E NoConstructor() => Todo(o, ctor == null ? "new " + t.Name : Label(ctor), t, entry ?? given.Select(g => Type(g.Expression) is { } gt && !IsSource(gt) ? db.Type(gt) : null).FirstOrDefault(x => x?.Unsupported != null) ?? db.Type(t) ?? db.Area(t), t);
                string swift = db.Type(t)?.Unsupported == null ? Copies(t) ? TypeName(t) : null : null;
                if (o.Initializer is { RawKind: (int)SyntaxKind.CollectionInitializerExpression } list && swift != null)
                {
                    var literal = CollectionLiteral(list, swift, t, o);
                    if (given.Count == 0 || entry?.Form.Contains("(int)") == true) return literal;
                    if (entry?.Swift == null) return NoConstructor();
                    var start = Apply(entry, entry.Swift, null, null, ctor, Bind(ctor, given), o);
                    return swift.StartsWith("[") && !swift.Contains(": ") ? start.With(start.In(Add) + " + " + literal.S, Add).Plus(literal) : Bad(o, "new " + t.Name, "Copying a collection and adding items in one step is not converted.", "Use two lines.");
                }
                if (entry?.Swift == null) return NoConstructor();
                made = Apply(entry, entry.Swift, null, null, ctor, Bind(ctor, given), o, ctor);
                made.Opt = entry.Has("optional");
            }
            return o.Initializer == null ? made : Initialized(made, o.Initializer, t);
        }

        /// <summary>new Person { Name = "x" } becomes CS.with(Person()) { $0.name = "x" }.</summary>
        E Initialized(E made, InitializerExpressionSyntax init, ITypeSymbol t)
        {
            var parts = new List<string>();
            var all = new List<E>();
            if (init.IsKind(SyntaxKind.CollectionInitializerExpression))
            {
                // Every item is a call of Add.
                foreach (var x in init.Expressions)
                {
                    if (Model(x).GetCollectionInitializerSymbolInfo(x).Symbol is not IMethodSymbol add || IsSource(add) || db.Member(add) is not { Swift: not null } how) { parts = null; break; }
                    var values = x is InitializerExpressionSyntax { RawKind: (int)SyntaxKind.ComplexElementInitializerExpression } many ? many.Expressions.ToList() : new List<ExpressionSyntax> { x };
                    var call = Apply(how, how.Swift, new E("$0"), null, add, values.Select(v => new Arg { Node = v }).ToList(), x);
                    all.Add(call); parts.Add((call.Throws ? "try " : "") + (add.ReturnsVoid ? "" : "_ = ") + call.S);
                }
                if (parts != null) return parts.Count == 0 ? made : made.With("CS.with(" + made.S + ", { " + string.Join("; ", parts) + " })").Plus(all.ToArray());
            }
            if (init.IsKind(SyntaxKind.CollectionInitializerExpression)) return Bad(init, "collection initializer", "This is only converted for lists, dictionaries and sets.", "Call Add on separate lines.");
            foreach (var x in init.Expressions)
            {
                if (x is not AssignmentExpressionSyntax a) { return Bad(x, "initializer", "The converter does not handle this yet."); }
                var s = Sym(a.Left);
                var self = new E("$0");
                if (a.Right is InitializerExpressionSyntax nested)
                {
                    if (s == null || !nested.IsKind(SyntaxKind.CollectionInitializerExpression) || !IsSource(s) || !TypeName(TypeOf(s)).StartsWith("[") || TypeName(TypeOf(s)).Contains(": ")) return Bad(a, OneLine(a.Left.ToString()) + " = { }", "Filling a property without 'new' is only converted for lists.", "Set the values on separate lines.");
                    MarkMutated(s);
                    var items = nested.Expressions.Select(Val).ToArray(); all.AddRange(items);
                    parts.Add("$0." + MemberName(s) + " += [" + string.Join(", ", items.Select(i => i.S)) + "]");
                    continue;
                }
                if (a.Left is ImplicitElementAccessSyntax ix)
                {
                    var k = Val(ix.ArgumentList.Arguments[0].Expression); var v = Val(a.Right); all.Add(k); all.Add(v);
                    parts.Add("$0[" + k.S + "] = " + v.S);
                    continue;
                }
                if (s == null) { Unresolved((ExpressionSyntax)a.Left, null); return Fail(a, OneLine(a.ToString()), t); }
                if (IsSource(s)) { MarkReassigned(s); var v = Into(a.Right, s); all.Add(v); parts.Add("$0." + MemberName(s) + " = " + v.S); continue; }
                if (s is IEventSymbol) return Bad(a, "event", "Not converted here.");
                var entry = db.Member(s);
                if (entry?.Set == null) return Todo(a, "setting " + Label(s), t, entry?.Swift != null ? null : entry ?? db.Type(s.ContainingType) ?? db.Area(s.ContainingType), s.ContainingType);
                if (entry.Set == "none") { var old = at; at = a; Use(entry, a); at = old; continue; }
                var value = IsNullableValue(TypeOf(s)) || TypeOf(s)?.SpecialType == SpecialType.System_Object ? Conv(a.Right) : Val(a.Right);
                var set = Apply(entry, entry.Set == "yes" ? entry.Swift + " = {value}" : entry.Set, self, null, null, null, a, s, value);
                all.Add(set); parts.Add(set.S);
            }
            if (parts.Count == 0) return made;
            bool fails = all.Any(x => x.Throws);
            if (all.Any(x => x.Async)) return Bad(init, "await in { }", "Swift cannot wait here.", "Put the awaited value in a variable first.");
            return made.With("CS.with(" + made.S + ", { " + string.Join("; ", parts.Select(p => (fails ? "try " : "") + p)) + " })").Plus(all.ToArray());
        }

        E CollectionLiteral(InitializerExpressionSyntax list, string swift, ITypeSymbol t, SyntaxNode node)
        {
            var items = new List<E>(); var text = new List<string>();
            bool map = swift.StartsWith("[") && Regex.IsMatch(swift, @"^\[[^\[\]]*: ") || t.Name == "Dictionary";
            foreach (var x in list.Expressions)
            {
                if (x is InitializerExpressionSyntax pair && pair.Expressions.Count == 2) { var (k, v) = (Val(pair.Expressions[0]), Val(pair.Expressions[1])); items.Add(k); items.Add(v); text.Add(k.S + ": " + v.S); }
                else if (x is AssignmentExpressionSyntax { Left: ImplicitElementAccessSyntax ix } a) { var (k, v) = (Val(ix.ArgumentList.Arguments[0].Expression), Val(a.Right)); items.Add(k); items.Add(v); text.Add(k.S + ": " + v.S); }
                else { var v = Val(x); items.Add(v); text.Add(v.S); }
            }
            return Typed("[" + string.Join(", ", text) + (text.Count == 0 && map ? ":" : "") + "]", swift, node, items).Plus(items.ToArray());
        }

        /// <summary>Adds "as [T]" where Swift could not tell the type from the place it is used in.</summary>
        E Typed(string literal, string swift, SyntaxNode node, List<E> items)
        {
            if (literal.Length > 100) literal = "[\n    " + string.Join(",\n    ", SplitTop(literal[1..^1])) + "\n]";
            var p = node.Parent;
            while (p is ParenthesizedExpressionSyntax) p = p.Parent;
            bool known = p is EqualsValueClauseSyntax or ReturnStatementSyntax or ArrowExpressionClauseSyntax || p is AssignmentExpressionSyntax || p is ArgumentSyntax { Parent.Parent: InvocationExpressionSyntax or BaseObjectCreationExpressionSyntax } a && Sym(a.Parent.Parent) is { } s && IsSource(s)
                || p is InitializerExpressionSyntax || swift is "[Int]" or "[String]" or "[Bool]" && items.Count > 0;
            return known ? new E(literal) : new E("(" + literal + " as " + swift + ")");
        }
        static List<string> SplitTop(string s)
        {
            var parts = new List<string>(); int depth = 0, from = 0; bool text = false;
            for (int i = 0; i < s.Length; i++)
            {
                if (s[i] == '\\') { i++; if (i < s.Length && s[i] == '(') depth++; continue; }
                if (s[i] == '"' ) { if (depth == 0) text = !text; }
                if (text && depth == 0) continue;
                if ("([{".Contains(s[i])) depth++; else if (")]}".Contains(s[i])) depth--;
                else if (s[i] == ',' && depth == 0) { parts.Add(s[from..i].Trim()); from = i + 1; }
            }
            if (s[from..].Trim() != "") parts.Add(s[from..].Trim());
            return parts;
        }

        E ArrayOf(InitializerExpressionSyntax list, ITypeSymbol t, SyntaxNode node)
        {
            if (t is IArrayTypeSymbol { Rank: 2 })
            {
                var rows = list.Expressions.OfType<InitializerExpressionSyntax>().Select(r => r.Expressions.Select(Val).ToList()).ToList();
                return new E(TypeName(t) + "([" + string.Join(", ", rows.Select(r => "[" + string.Join(", ", r.Select(x => x.S)) + "]")) + "])").Plus(rows.SelectMany(r => r).ToArray());
            }
            bool objects = t is IArrayTypeSymbol { ElementType: { } et } && et.NullableAnnotation == NullableAnnotation.Annotated;
            if (t is IArrayTypeSymbol { ElementType.SpecialType: SpecialType.System_Object } && !objects)
            {
                var all = list.Expressions.Select(x => Item(x, null)).ToList();
                return Typed("[" + string.Join(", ", all.Select(i => i.S)) + "]", TypeName(t), node, all).Plus(all.ToArray());
            }
            if (t is IArrayTypeSymbol && !objects && list.Expressions.Any(IsNull)) return Bad(node, "null in an array", "Swift arrays cannot hold null unless the type says so.", "Use a nullable type such as string?[].");
            var items = list.Expressions.Select(x => objects ? Conv(x) : Val(x)).ToList();
            return Typed("[" + string.Join(", ", items.Select(i => i.S)) + "]", TypeName(t), node, items).Plus(items.ToArray());
        }

        E NewArray(ArrayCreationExpressionSyntax a)
        {
            var t = (IArrayTypeSymbol)Type(a);
            if (a.Initializer != null) return ArrayOf(a.Initializer, t, a);
            var sizes = a.Type.RankSpecifiers[0].Sizes.Select(Val).ToArray();
            var item = t.ElementType;
            at = a;
            string start = item is IArrayTypeSymbol || Copies(item) ? "[]" : DefaultValue(item);
            if (start == null && item.NullableAnnotation == NullableAnnotation.Annotated) start = "nil";
            if (start == null && item.SpecialType == SpecialType.System_String) { start = "\"\""; Note("new string[ ]", a, "The items start as \"\" in Swift. In C# they start as null."); }
            if (t.Rank == 1 && a.Type.RankSpecifiers.Count == 1 && Model(a).GetConstantValue(a.Type.RankSpecifiers[0].Sizes[0]) is { HasValue: true, Value: 0 }) return new E(TypeName(t) + "()");
            if (start == null && item.SpecialType == SpecialType.System_Object) start = Nothing().S;
            if (start == null) return BadSyntax(a, "new T[n]");
            if (t.Rank == 2) return new E(TypeName(t) + "(" + string.Join(", ", sizes.Select(s => s.S)) + ", " + start + ")").Plus(sizes);
            if (t.Rank > 2) { TypeName(t); return Fail(a, "array", t); }
            if (a.Type.RankSpecifiers.Count > 1 || item is IArrayTypeSymbol) Note("new [ ][ ]", a, "The inner arrays start empty in Swift. In C# they start as null.");
            return new E(TypeName(t) + "(repeating: " + start + ", count: " + sizes[0].S + ")").Plus(sizes);
        }

        E Collection(CollectionExpressionSyntax c)
        {
            var t = Model(c).GetTypeInfo(c).ConvertedType;
            string swift = TypeName(t);
            if (c.Elements.All(x => x is ExpressionElementSyntax)) { var items = c.Elements.Select(x => Val(((ExpressionElementSyntax)x).Expression)).ToList(); return Typed("[" + string.Join(", ", items.Select(i => i.S)) + "]", swift, c, items).Plus(items.ToArray()); }
            var parts = c.Elements.Select(x => { if (x is SpreadElementSyntax s) { var v = Unwrap(Expr(s.Expression)); return ToArray(v, Type(s.Expression)) ?? v; } var e = Val(((ExpressionElementSyntax)x).Expression); return e.With("[" + e.S + "]"); }).ToArray();
            return new E(swift + "(" + string.Join(" + ", parts.Select(p => p.In(Add + 1))) + ")").Plus(parts);
        }

        E Anonymous(AnonymousObjectCreationExpressionSyntax a)
        {
            // Text for the JSON functions needs names at run time, which tuples do not have.
            if (a.Parent is ArgumentSyntax { Parent.Parent: InvocationExpressionSyntax i } && Sym(i) is IMethodSymbol m && db.Member(m)?.Has("codable") == true || a.Parent is AnonymousObjectMemberDeclaratorSyntax && insideJson)
            {
                bool old = insideJson; insideJson = true;
                var pairs = ((INamedTypeSymbol)Type(a)).GetMembers().OfType<IPropertySymbol>().Zip(a.Initializers, (p, d) => (p.Name, V: Conv(d.Expression))).ToList();
                insideJson = old;
                return new E("CSJson.object([" + string.Join(", ", pairs.Select(p => "(" + Quote(p.Name) + ", " + p.V.S + ")")) + "])").Plus(pairs.Select(p => p.V).ToArray());
            }
            var ps = ((INamedTypeSymbol)Type(a)).GetMembers().OfType<IPropertySymbol>().ToList();
            var items = a.Initializers.Select(x => Val(x.Expression)).ToArray();
            return new E(items.Length == 1 ? items[0].S : "(" + string.Join(", ", ps.Zip(items, (p, x) => Ident(Camel(p.Name)) + ": " + x.S)) + ")", items.Length == 1 ? items[0].P : Primary).Plus(items);
        }
        bool insideJson;

        // ---- [ ] ------------------------------------------------------------------------------------------

        E Element(ElementAccessExpressionSyntax x) => ElementOf(Unwrap(Expr(x.Expression)), x.Expression, Type(x.Expression), Sym(x) as IPropertySymbol, x.ArgumentList.Arguments, x);

        E ElementOf(E self, ExpressionSyntax selfNode, ITypeSymbol t, IPropertySymbol p, SeparatedSyntaxList<ArgumentSyntax> given, SyntaxNode node)
        {
            if (t is IDynamicTypeSymbol) return BadSyntax(node, "dynamic");
            if (t is IPointerTypeSymbol) return BadSyntax(node, "unsafe");
            if (t is IErrorTypeSymbol or null) return Fail(node, OneLine(node.ToString()), compilation.GetSpecialType(SpecialType.System_Object));
            bool text = t.SpecialType == SpecialType.System_String;
            if (given.Count == 1 && given[0].Expression is RangeExpressionSyntax r)
            {
                E Edge(ExpressionSyntax e, string none) { if (e == null) return new E(none); if (e is PrefixUnaryExpressionSyntax { RawKind: (int)SyntaxKind.IndexExpression } q) { var v = Val(q.Operand); return v.With((text ? "CS.length(" + self.S + ")" : self.In(Primary) + ".count") + " - " + v.In(Add + 1), Add); } return Unwrap(Expr(e)); }
                var (from, to) = (Edge(r.LeftOperand, "0"), Edge(r.RightOperand, text ? "CS.length(" + self.S + ")" : self.In(Primary) + ".count"));
                return text ? new E("CS.slice(" + self.S + ", " + from.S + ", " + to.S + ")").Plus(self, from, to) : new E("Array(" + self.In(Primary) + "[" + from.In(Add) + "..<" + to.In(Add) + "])").Plus(self, from, to);
            }
            if (given.Count == 1 && given[0].Expression is PrefixUnaryExpressionSyntax { RawKind: (int)SyntaxKind.IndexExpression } last)
            {
                var v = Val(last.Operand);
                return text ? new E("CS.at(" + self.S + ", CS.length(" + self.S + ") - " + v.In(Add + 1) + ")").Plus(self, v) : new E(self.In(Primary) + "[" + self.In(Primary) + ".count - " + v.In(Add + 1) + "]") { Opt = IsNullableValue(Type((ExpressionSyntax)node) ?? t) }.Plus(self, v);
            }
            if (t is IArrayTypeSymbol array)
            {
                var ix = given.Select(a => Val(a.Expression)).ToArray();
                for (int i = 0; i < ix.Length; i++) if (Model(given[i].Expression).GetTypeInfo(given[i].Expression).ConvertedType is { } it && numbers.GetValueOrDefault(it.SpecialType, "Int") != "Int") ix[i] = ix[i].With("Int(" + ix[i].S + ")");
                return new E(self.In(Primary) + "[" + string.Join(", ", ix.Select(i => i.S)) + "]") { Opt = IsNullableValue(array.ElementType) || array.ElementType.NullableAnnotation == NullableAnnotation.Annotated && !array.ElementType.IsValueType }.Plus(self).Plus(ix);
            }
            if (p == null) return Bad(node, "[ ]", "The converter does not handle this yet.");
            if (IsSource(p))
            {
                var ix = Bind(p.Parameters, given).Select((a, i) => ArgFor(a, p.Parameters[i], true)).ToArray();
                return new E(self.In(Primary) + "[" + string.Join(", ", ix.Select(i => i.S)) + "]") { Opt = IsOpt(p), Throws = Of(p).Throws }.Plus(self).Plus(ix);
            }
            var entry = db.Member(p);
            if (entry?.Swift == null) return Todo(node, Label(p), p.Type, entry ?? db.Type(t) ?? db.Area(t), t);
            return ApplyIndexed(entry, entry.Swift, self, selfNode, p, Bind(p.Parameters, given), node, new E("")) is var e && (entry.Has("optional") || IsNullableValue(p.Type)) ? e.With(e.S, e.P, true) : e;
        }

        // ---- lambdas --------------------------------------------------------------------------------------

        /// <param name="rethrows">Given to a library function, which passes errors on.</param>
        /// <param name="swallow">The library function takes care of errors and of waiting itself.</param>
        E Lambda(AnonymousFunctionExpressionSyntax l, bool rethrows, bool swallow)
        {
            var m = (IMethodSymbol)Sym(l);
            var target = (Model(l).GetTypeInfo(l).ConvertedType as INamedTypeSymbol)?.DelegateInvokeMethod;
            bool task = TaskResult(m.ReturnType, out var inner), asyncVoid = m.IsAsync && m.ReturnsVoid;
            var ret = task ? inner : m.ReturnsVoid ? null : m.ReturnType;
            if (rethrows && !swallow) foreach (var p in m.Parameters) plain.Add(p);
            var (oldFn, oldPre) = (fn, pre);
            fn = new Fn { Outer = oldFn, Symbol = m, Async = task || asyncVoid, Return = ret, Closure = true, Owner = this };
            string body; bool one;
            var f = fn;
            try
            {
                pre = new();
                string start = "";
                foreach (var p in m.Parameters.Where(p => Of(p).Mutated || Of(p).Reassigned))
                {
                    if (Copies(p.Type) && Of(p).Mutated) Note(p.Name, l, "Changes to this collection inside the function stay inside it in Swift. In C# the caller sees them.");
                    start += "var " + LocalName(p) + " = " + LocalName(p) + "\n";
                }
                if (l.ExpressionBody != null && !(ret != null && Bare(l.ExpressionBody) is ThrowExpressionSyntax))
                {
                    if (ret == null) { body = Capture(() => ExpressionLine(l.ExpressionBody)); }
                    else
                    {
                        var x = task && !m.IsAsync ? Await(l.ExpressionBody) : Conv(l.ExpressionBody);
                        if (x.Opt && !IsNullableValue(ret) && !(target != null && target.ReturnType.NullableAnnotation == NullableAnnotation.Annotated) && ret.SpecialType != SpecialType.System_Object)
                        {
                            if (!KnownNotNull(l.ExpressionBody)) Note(OneLine(l.ExpressionBody.ToString()), l.ExpressionBody, "If this is null, the app stops here. C# would pass the null on.");
                            x = Unwrap(x);
                        }
                        if (x.Literal && ret.SpecialType is not (SpecialType.System_String or SpecialType.System_Int32 or SpecialType.System_Boolean or SpecialType.System_Double)) x = x.With("(" + x.S + " as " + TypeName(ret) + ")");
                        body = string.Concat(pre.Select(p => p + "\n")) + (pre.Count > 0 || start != "" ? "return " : "") + Out(x);
                    }
                }
                else if (l.ExpressionBody is ThrowExpressionSyntax t) body = Capture(() => ThrowLine(t.Expression));
                else body = Capture(() => Statements(l.Block.Statements));
                body = start + body;
                one = !body.Contains('\n') && !body.StartsWith("//") && !Regex.IsMatch(body, @"^(let|var|if|for|while|switch|do|return|throw|defer)\b") || body.StartsWith("return ") && !body.Contains('\n');
                if (one && body.StartsWith("return ")) body = body.Substring(7);
            }
            finally { fn = oldFn; pre = oldPre; }

            if (asyncVoid) { body = "Task {\n" + Indent(body) + "\n}"; one = false; f.Throws = false; f.Async = false; }
            string head = "";
            // A long one-line lambda gets a typed header, so Swift does not give up working out the types.
            if (one && body.Length > 150 && !task && ret != null && Regex.Matches(body, @"&&|\|\||\?\?").Count >= 3) { body = "return " + body; one = false; }
            if (one) head = m.Parameters.Length == 0 ? "" : string.Join(", ", m.Parameters.Select(p => p.IsDiscard || p.Name.StartsWith("<") ? "_" : LocalName(p))) + " in ";
            else head = "(" + string.Join(", ", m.Parameters.Select(p => (p.IsDiscard || p.Name.StartsWith("<") ? "_" : LocalName(p)) + ": " + (p.RefKind != RefKind.None ? "inout " : "") + TypeName(p.Type, IsOpt(p)))) + ")" + (f.Async ? " async" : "") + (f.Throws ? " throws" : "") + " -> " + (ret == null ? "Void" : Inner(ret)) + " in";
            var r = new E(one ? "{ " + head + body + " }" : "{ " + head + "\n" + Indent(body) + "\n}");
            return task ? r : Surface(r, f.Throws, rethrows);
        }

        static string Indent(string s) => Regex.Replace(s, "(?m)^(?=.)", "    ");

        // ---- from x in list where ... select ... ------------------------------------------------------------

        E Query(QueryExpressionSyntax q)
        {
            var source = Unwrap(Expr(q.FromClause.Expression));
            source = ToArray(source, Type(q.FromClause.Expression)) ?? source;
            string v = Ident(q.FromClause.Identifier.ValueText);
            if (q.FromClause.Type != null) source = source.With("CS.cast(" + source.S + ", to: " + TypeName(Model(q).GetTypeInfo(q.FromClause.Type).Type) + ".self)");
            var all = new List<E> { source };
            string text = source.In(Primary);
            string Fn(ExpressionSyntax e) { var x = Val(e); all.Add(x); if (x.Async) Issue("syntax", "await", e, "Swift cannot use 'await' inside this call."); return "{ " + v + " in " + (x.Throws ? "try " : "") + x.S + " }"; }
            Use(db.Syntax("query"), null);
            foreach (var c in q.Body.Clauses)
                switch (c)
                {
                    case WhereClauseSyntax w: text += ".filter(" + Fn(w.Condition) + ")"; break;
                    case OrderByClauseSyntax o:
                        for (int i = 0; i < o.Orderings.Count; i++) { bool down = o.Orderings[i].IsKind(SyntaxKind.DescendingOrdering); text = i == 0 ? "CS.orderBy(" + text + ", " + Fn(o.Orderings[i].Expression) + (down ? ", descending: true" : "") + ")" : text + ".thenBy(" + Fn(o.Orderings[i].Expression) + (down ? ", descending: true" : "") + ")"; }
                        text += ".items"; break;
                    default: return Bad(q, "query with " + c.Kind().ToString().Replace("Clause", "").ToLowerInvariant(), "Only from, where, orderby, group by and select are converted in a query.", "Write it with methods, such as list.Join(...) or SelectMany(...).");
                }
            if (q.Body.Continuation != null) return Bad(q, "query with into", "A query that goes on with 'into' is not converted.", "Split it in two queries.");
            if (q.Body.SelectOrGroup is SelectClauseSyntax s) { if (Bare(s.Expression).ToString() != v) text += ".map(" + Fn(s.Expression) + ")"; }
            else if (q.Body.SelectOrGroup is GroupClauseSyntax g)
            {
                if (Type(g.ByExpression) is { } kt) MarkHashable(kt);
                if (Bare(g.GroupExpression).ToString() != v) return Bad(q, "group", "Only 'group x by ...' with the whole item is converted.");
                text = "CS.groupBy(" + text + ", " + Fn(g.ByExpression) + ")";
            }
            return new E(text).Plus(all.ToArray());
        }
    }
}
