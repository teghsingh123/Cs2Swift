using System;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Text;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;

namespace Cs2Swift
{
    static class Cli
    {
        const string Help = @"cs2swift - converts C# to Swift 5 for iOS 16 or later. Works offline.

  cs2swift file.cs                   convert; writes file.swift next to it
  cs2swift file.cs -o out.swift      choose the output file (-o - prints it)
  cs2swift file.cs --project folder  also make an iPhone project (--icon my.ico for an icon)
     --push [https://github.com/you/App]  then send it to that GitHub repository and start the build
                                           (the address is needed only the first time)
     --ipa                         or build the .ipa on this computer, with xtool in WSL
  cs2swift --text ""int x = 1;""       convert one line and print it
  cs2swift --check file.cs           only report what cannot be converted, and the notes
  cs2swift --list [word]             list the mappings in the database
  cs2swift --find string.Split       show the database entries for something
  cs2swift --selftest [out.swift]    check the whole database (after editing it)
  cs2swift --run file.cs             compile and run the C# itself, to compare

Exit code: 0 = all converted, 1 = something could not be converted, 2 = failed.
Things that are not in the database yet are also collected in unknown-mappings.txt.";

        static int Main(string[] args)
        {
            Console.OutputEncoding = new UTF8Encoding(false);
            try { return Run(args); }
            catch (Exception e) { Console.Error.WriteLine("cs2swift: " + (Environment.GetEnvironmentVariable("CS2SWIFT_DEBUG") != null ? e.ToString() : e.Message)); return 2; }
        }

        static int Run(string[] args)
        {
            if (args.Length == 0 || args[0] == "-h" || args[0] == "--help" || args[0] == "/?") { Console.WriteLine(Help); return 0; }
            string home = Database.Home, file = null, text = null, output = null, project = null, icon = null, push = null;
            bool check = false, build = false;
            var db = Database.Load(home);
            for (int i = 0; i < args.Length; i++)
            {
                string Next() { if (i + 1 >= args.Length) throw new ArgumentException(args[i] + " needs a value"); return args[++i]; }
                switch (args[i])
                {
                    case "-o": output = Next(); break;
                    case "--project": project = Next(); break;
                    case "--icon": icon = Next(); break;
                    case "--push": push = i + 1 < args.Length && (args[i + 1].StartsWith("http") || args[i + 1].StartsWith("git@")) ? args[++i] : ""; break;
                    case "--ipa": build = true; break;
                    case "--text": text = Next(); break;
                    case "--check": check = true; break;
                    case "--list": return List(db, i + 1 < args.Length ? args[i + 1] : "");
                    case "--selftest": return SelfTest.Run(db, i + 1 < args.Length ? args[i + 1] : null);
                    case "--find": return Find(db, Next());
                    case "--run": return RunCSharp(db, Next());
                    default:
                        if (args[i].StartsWith("--")) throw new ArgumentException("unknown option " + args[i]);
                        file = args[i];
                        break;
                }
            }
            if (build && project == null) throw new ArgumentException("--ipa needs --project folder");
            if (file == null && text == null) throw new ArgumentException("no file given");
            var r = Converter.Convert_(db, text ?? File.ReadAllText(file), file == null ? "text" : Path.GetFileName(file), text == null ? file : null);
            UnknownLog.Add(home, r);
            if (r.Code != null && !check)
            {
                if (output == null && text != null) output = "-";
                if (output == null) output = Path.ChangeExtension(file, ".swift");
                if (output == "-") Console.WriteLine(r.Code);
                else { File.WriteAllText(output, r.Code, new UTF8Encoding(false)); Console.Error.WriteLine("Wrote " + output); }
            }
            Console.Error.WriteLine(r.Summary());
            string report = r.Report();
            if (report != "") Console.Error.WriteLine("\n" + report);
            if (project != null && r.Code != null)
            {
                var errors = IPhoneProject.Write(home, r, Path.GetFullPath(project), Path.GetFileNameWithoutExtension(file ?? "Program"), icon);
                foreach (var e in errors) Console.Error.WriteLine(e);
                if (errors.Count > 0) return 2;
                Console.Error.WriteLine("Made the iPhone project in " + project);
                if (build)
                {
                    var said = LocalBuild.Build(home, Path.GetFullPath(project), l => Console.Error.WriteLine("  " + l), default, out string ipa);
                    foreach (var line in said) Console.Error.WriteLine(line);
                    if (ipa == null) return 2;
                }
                if (push != null)
                {
                    var lines = GitHubSend.Send(Path.GetFullPath(project), push == "" ? null : push, out bool sent);
                    foreach (var line in lines) Console.Error.WriteLine(line);
                    if (!sent) return 2;
                }
            }
            return r.Code == null ? 2 : r.Complete ? 0 : 1;
        }

        static int List(Database db, string word)
        {
            var hits = db.All.Where(e => (e.Kind + " " + e.Key).Contains(word, StringComparison.OrdinalIgnoreCase)).OrderBy(e => e.File).ThenBy(e => e.Line).ToList();
            foreach (var g in hits.GroupBy(e => e.File))
            {
                Console.WriteLine(g.Key);
                foreach (var e in g) Console.WriteLine("  " + e.Form.PadRight(48) + (e.Unsupported != null ? "(no Swift equivalent)" : e.Swift ?? (e.Set != null ? "set: " + e.Set : "(note)")));
            }
            Console.WriteLine("\n" + hits.Count(e => e.Unsupported == null) + " mappings, " + hits.Count(e => e.Unsupported != null) + " with no Swift equivalent, " + hits.Count(e => e.Notes.Count > 0) + " with a note.");
            return 0;
        }

        static int Find(Database db, string name)
        {
            var hits = db.All.Where(e => e.Form.Contains(name, StringComparison.OrdinalIgnoreCase) || e.Key.Contains(name, StringComparison.OrdinalIgnoreCase)).ToList();
            if (hits.Count == 0) { Console.WriteLine(name + " is not in the database."); return 1; }
            foreach (var e in hits)
            {
                Console.WriteLine("[" + e.Form + "]   " + e.Key + "   (database\\" + e.File + " line " + e.Line + ")");
                void Show(string k, string v) { if (!string.IsNullOrEmpty(v)) Console.WriteLine("  " + k + ": " + v); }
                Show("swift", e.Swift); Show("set", e.Set); Show("iflet", e.IfLet); Show("flags", string.Join(" ", e.Flags)); Show("import", string.Join(" ", e.Imports));
                foreach (var n in e.Notes) Show("note", n);
                Show("unsupported", e.Unsupported); Show("instead", e.Instead);
            }
            return 0;
        }

        /// <summary>Runs the C# the way .NET does; the tests compare this with what the Swift prints on a Mac.</summary>
        static int RunCSharp(Database db, string file)
        {
            var trees = Includes.Find(File.ReadAllText(file), file, new(), new());
            var c = Converter.Compile(trees, "").WithOptions(new CSharpCompilationOptions(OutputKind.ConsoleApplication, allowUnsafe: true));
            using var m = new MemoryStream();
            var r = c.Emit(m);
            foreach (var d in r.Diagnostics.Where(d => d.Severity == DiagnosticSeverity.Error)) Console.Error.WriteLine(d.ToString());
            if (!r.Success) return 2;
            System.Globalization.CultureInfo.CurrentCulture = System.Globalization.CultureInfo.GetCultureInfo("en-US");
            var main = Assembly.Load(m.ToArray()).EntryPoint;
            main.Invoke(null, main.GetParameters().Length == 0 ? null : new object[] { new string[0] });
            return 0;
        }
    }
}
