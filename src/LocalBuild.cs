using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;

namespace Cs2Swift
{
    /// <summary>
    /// Builds the .ipa of an iPhone project on this computer, without a Mac: xtool does it inside WSL (Linux on Windows).
    /// What runs there is database\xtool-build.sh.
    /// </summary>
    public static class LocalBuild
    {
        const string Help = "Building on this computer needs WSL with Swift, xtool and the iPhone parts of Xcode, set up once: https://xtool.sh. "
            + "Without them, build on GitHub or Codemagic with Make iPhone project.";

        /// <param name="line">Gets what the build prints, as it happens; called from this thread.</param>
        /// <param name="ipa">The finished file, or null when the build failed.</param>
        /// <returns>What to tell the user.</returns>
        public static List<string> Build(string home, string folder, Action<string> line, CancellationToken stop, out string ipa)
        {
            ipa = null;
            var m = Regex.Match(File.ReadAllText(Path.Combine(folder, "xtool.yml")), @"(?m)^product:\s*(\w+)");
            if (!m.Success) return new List<string> { "xtool.yml in the project has no product." };
            string name = m.Groups[1].Value, result = Path.Combine(folder, name + ".ipa");
            // An older one would look like the result of a build that failed.
            File.Delete(result);

            var start = new ProcessStartInfo("wsl.exe")
            {
                UseShellExecute = false, CreateNoWindow = true, RedirectStandardInput = true, RedirectStandardOutput = true, RedirectStandardError = true,
                StandardOutputEncoding = Encoding.UTF8, StandardErrorEncoding = Encoding.UTF8, StandardInputEncoding = new UTF8Encoding(false),
            };
            // What wsl.exe says itself is UTF-16 otherwise.
            start.Environment["WSL_UTF8"] = "1";
            foreach (var a in new[] { "-e", "bash", "-s", "--", Path.GetFullPath(folder).Replace('\\', '/'), name }) start.ArgumentList.Add(a);
            Process p;
            try { p = Process.Start(start); }
            catch (System.ComponentModel.Win32Exception) { return new List<string> { "WSL is not installed on this computer.", Help }; }

            var all = new List<string>();
            var said = new object();
            void Read(StreamReader r)
            {
                // Progress is written over itself with \r, so that ends a line too.
                var sb = new StringBuilder();
                void End()
                {
                    string s = Regex.Replace(sb.ToString(), "\x1b\\[[0-9;?]*[A-Za-z]", "").TrimEnd();
                    sb.Clear();
                    if (s != "") lock (said) { all.Add(s); line?.Invoke(s); }
                }
                for (int c; (c = r.Read()) >= 0;) if (c == '\n' || c == '\r') End(); else sb.Append((char)c);
                End();
            }
            using (p)
            using (stop.Register(() => { try { p.Kill(true); } catch (InvalidOperationException) { } }))
            {
                var err = new Thread(() => Read(p.StandardError)) { IsBackground = true };
                err.Start();
                try { p.StandardInput.Write(File.ReadAllText(Path.Combine(home, "database", "xtool-build.sh")).Replace("\r", "")); p.StandardInput.Close(); }
                catch (IOException) { }     // it stopped before it had read everything; its exit code tells why
                Read(p.StandardOutput);
                err.Join();
                p.WaitForExit();
                if (stop.IsCancellationRequested) return new List<string> { "Stopped." };
                if (p.ExitCode == 0 && File.Exists(result))
                {
                    ipa = result;
                    return new List<string> { "Built " + result, "Install it with AltStore or SideStore, which signs it with your Apple ID." };
                }
                if (p.ExitCode == 3) return all.Where(l => l.StartsWith("SETUP: ")).Select(l => l.Substring(7)).Append(Help).ToList();
                var log = new List<string> { "The app could not be built." };
                // The errors of the compiler, once each; without any, the end of what it printed.
                var errors = all.Where(l => Regex.IsMatch(l, @"\.swift:\d+:\d+: error: ")).Select(l => Regex.Replace(l, @"^.*/(?=[^/]+\.swift:)", "")).Distinct().ToList();
                log.AddRange(errors.Count > 0 ? errors.Take(12) : all.TakeLast(8));
                if (errors.Count > 12) log.Add("... and " + (errors.Count - 12) + " more");
                return log;
            }
        }
    }
}
