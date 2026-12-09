using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;

namespace Cs2Swift
{
    /// <summary>
    /// Finds the other .cs files that a file needs: the ones that declare the types and extension methods it uses,
    /// the other parts of its partial classes (such as Form1.Designer.cs), and what those files need in turn.
    /// Looks in the project folder (the nearest one with a .csproj), or else in the folder of the file.
    /// </summary>
    static class Includes
    {
        class Source { public string Path; public SyntaxTree Tree; public HashSet<string> Declares, Partial, Uses; }

        public static List<SyntaxTree> Find(string text, string path, Dictionary<SyntaxTree, string> names, List<string> merged)
        {
            var main = Read(text, path ?? "");
            names[main.Tree] = null;
            var found = new List<Source> { main };
            if (path == null) return new List<SyntaxTree> { main.Tree };
            string full = Path.GetFullPath(path), folder = Path.GetDirectoryName(full), root = folder;
            bool project = false;
            for (var d = new DirectoryInfo(folder); d != null; d = d.Parent)
                if (Files(d.FullName, "*.csproj", false).Any()) { root = d.FullName; project = true; break; }
            var others = Files(root, "*.cs", project).Where(f => !f.Equals(full, StringComparison.OrdinalIgnoreCase) && !Regex.IsMatch(f.Substring(root.Length), @"(?i)[\\/](bin|obj|\.git)[\\/]")).Take(2000).Select(f => Read(File.ReadAllText(f), f)).ToList();
            for (int i = 0; i < found.Count; i++)
            {
                var s = found[i];
                foreach (var o in others.Where(o => !found.Contains(o) && (o.Declares.Overlaps(s.Uses.Except(s.Declares)) || o.Partial.Overlaps(s.Partial))).OrderBy(o => o.Path).ToList())
                {
                    // Two files with the same class are two programs, not one.
                    if (found.Any(x => x.Declares.Except(x.Partial).Intersect(o.Declares.Except(o.Partial)).Any())) continue;
                    found.Add(o);
                    names[o.Tree] = Path.GetRelativePath(folder, o.Path);
                    merged.Add(names[o.Tree]);
                }
            }
            return found.Select(f => f.Tree).ToList();
        }

        static IEnumerable<string> Files(string dir, string pattern, bool deep)
        {
            try { return Directory.GetFiles(dir, pattern, new EnumerationOptions { RecurseSubdirectories = deep, IgnoreInaccessible = true }); }
            catch (IOException) { return new string[0]; }
            catch (UnauthorizedAccessException) { return new string[0]; }
        }

        static Source Read(string text, string path)
        {
            var tree = CSharpSyntaxTree.ParseText(text, Converter.Parsing, path);
            var root = tree.GetRoot();
            var types = root.DescendantNodes(n => n is CompilationUnitSyntax or BaseNamespaceDeclarationSyntax).Where(n => n is BaseTypeDeclarationSyntax or DelegateDeclarationSyntax).ToList();
            static string Name(SyntaxNode n) => n is BaseTypeDeclarationSyntax t ? t.Identifier.ValueText : ((DelegateDeclarationSyntax)n).Identifier.ValueText;
            return new Source
            {
                Path = path, Tree = tree,
                Declares = types.Select(Name).Concat(root.DescendantNodes().OfType<MethodDeclarationSyntax>().Where(m => m.ParameterList.Parameters.FirstOrDefault()?.Modifiers.Any(SyntaxKind.ThisKeyword) == true).Select(m => m.Identifier.ValueText)).ToHashSet(),
                Partial = types.OfType<TypeDeclarationSyntax>().Where(t => t.Modifiers.Any(SyntaxKind.PartialKeyword)).Select(t => t.Identifier.ValueText).ToHashSet(),
                Uses = root.DescendantTokens().Where(t => t.IsKind(SyntaxKind.IdentifierToken)).Select(t => t.ValueText).ToHashSet()
            };
        }
    }
}
