using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;

namespace Cs2Swift
{
    /// <summary>
    /// Writes everything an iPhone app needs around the converted Swift. Windows cannot compile for iOS,
    /// so the folder has a GitHub Actions workflow that does it on a Mac.
    /// The files come from database\iphone; __NAME__ and similar words in them are filled in here.
    /// </summary>
    public static class IPhoneProject
    {
        /// <param name="icon">An .ico file for the app, or null.</param>
        /// <returns>The errors, if any.</returns>
        public static List<string> Write(string home, Result r, string folder, string name, string icon)
        {
            string id = Regex.Replace(name, @"[^A-Za-z0-9]", "");
            if (id == "" || char.IsDigit(id[0])) id = "App" + id;
            if (Directory.Exists(folder) && Directory.EnumerateFileSystemEntries(folder).Any() && !File.Exists(Path.Combine(folder, "project.yml")))
                return new List<string> { "This folder has other things in it. Choose a new or empty folder: " + folder };
            Bitmap picture = null;
            if (icon != null)
            {
                if (!File.Exists(icon)) return new List<string> { "The icon was not found: " + icon };
                // A picture that was only renamed to .ico does not work; a real one starts with 0 0 1 0.
                var start = new byte[4];
                using (var s = File.OpenRead(icon)) s.ReadExactly(start);
                if (start[0] != 0 || start[1] != 0 || start[2] != 1 || start[3] != 0) return new List<string> { Path.GetFileName(icon) + " is not a real .ico file. If it is a renamed picture, convert it to .ico first." };
                picture = Largest(icon);
            }
            string template = Path.Combine(home, "database", "iphone");
            foreach (var f in Directory.GetFiles(template, "*", SearchOption.AllDirectories))
            {
                string to = Path.Combine(folder, Path.GetRelativePath(template, f).Replace("_github", ".github").Replace("_gitignore", ".gitignore"));
                Directory.CreateDirectory(Path.GetDirectoryName(to));
                string text = File.ReadAllText(f).Replace("\r", "").Replace("__NAME__", id).Replace("__TITLE__", f.EndsWith(".plist") ? System.Security.SecurityElement.Escape(name) : name.Replace("\"", "'")).Replace("__START__", r.Start ?? "print(\"Nothing to start: this code has no Main method.\")");
                // The screen for a window of the program, or the one that shows what it prints.
                text = Regex.Replace(text, r.UsesForms ? @"(?s)[ \t]*// IF CONSOLE\n.*?// END\n" : @"(?s)[ \t]*// IF FORMS\n.*?// END\n", "");
                text = Regex.Replace(text, @"[ \t]*// (IF (CONSOLE|FORMS)|END)\n", "");
                File.WriteAllText(to, text, new UTF8Encoding(false));
            }
            File.WriteAllText(Path.Combine(folder, "Sources", "Converted.swift"), r.Code, new UTF8Encoding(false));
            string icons = Path.Combine(folder, "Sources", "Assets.xcassets", "AppIcon.appiconset");
            Directory.CreateDirectory(icons);
            // Updating a project without choosing an icon keeps the one it has.
            if (picture == null && File.Exists(Path.Combine(icons, "icon.png"))) return new List<string>();
            using (var full = Square(picture, name))
            using (var m = new MemoryStream())
            {
                full.Save(m, ImageFormat.Png);      // Save with a file name fails when the path is long
                File.WriteAllBytes(Path.Combine(icons, "icon.png"), m.ToArray());
            }
            picture?.Dispose();
            return new List<string>();
        }

        static Bitmap Largest(string file)
        {
            // Icons keep their 256 pixel picture as a PNG, which the Icon class does not always pick.
            byte[] b = File.ReadAllBytes(file);
            int count = BitConverter.ToUInt16(b, 4), best = -1, size = -1;
            for (int i = 0; i < count; i++) { int w = b[6 + i * 16] == 0 ? 256 : b[6 + i * 16]; if (w > size) { size = w; best = i; } }
            int length = BitConverter.ToInt32(b, 6 + best * 16 + 8), at = BitConverter.ToInt32(b, 6 + best * 16 + 12);
            if (b[at] == 0x89 && b[at + 1] == 'P') using (var m = new MemoryStream(b, at, length)) using (var p = new Bitmap(m)) return new Bitmap(p);
            using (var i = new Icon(file, size, size)) return i.ToBitmap();
        }

        /// <summary>iPhones want 1024 x 1024 without see-through parts.</summary>
        static Bitmap Square(Bitmap picture, string name)
        {
            var full = new Bitmap(1024, 1024, PixelFormat.Format24bppRgb);
            using var g = Graphics.FromImage(full);
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.Clear(picture != null ? Color.White : Color.FromArgb(240, 81, 56));
            if (picture != null) g.DrawImage(picture, new Rectangle(0, 0, 1024, 1024));
            else
            {
                using var font = new Font("Segoe UI", 560, FontStyle.Bold, GraphicsUnit.Pixel);
                using var center = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center };
                g.DrawString(name.Substring(0, 1).ToUpperInvariant(), font, Brushes.White, new RectangleF(0, 0, 1024, 1024), center);
            }
            return full;
        }
    }

    /// <summary>
    /// Sends the project folder to its GitHub repository and starts the build there, so that
    /// git init, add, commit, remote, push and the Actions tab are one step.
    /// </summary>
    public static class GitHubSend
    {
        /// <summary>The repository the folder was sent to before, or null.</summary>
        public static string Remote(string folder)
        {
            if (!Directory.Exists(Path.Combine(folder, ".git"))) return null;
            var (code, text) = Run("git", "remote get-url origin", folder);
            return code == 0 && text.Trim() != "" ? text.Trim() : null;
        }

        /// <param name="url">The repository, like https://github.com/you/MyApp; null keeps the one it has.</param>
        /// <returns>What happened, line by line; ok is false if the push failed.</returns>
        public static List<string> Send(string folder, string url, out bool ok)
        {
            var log = new List<string>();
            ok = false;
            bool Step(string exe, string args, bool mustWork = true)
            {
                var (code, text) = Run(exe, args, folder);
                if (code != 0 && mustWork) { log.Add(exe + " " + args + " failed:"); log.Add(text.Trim()); }
                return code == 0;
            }
            if (!Directory.Exists(Path.Combine(folder, ".git")) && !Step("git", "init -b main")) return log;
            if (url != null)
            {
                Step("git", "remote remove origin", false);
                if (!Step("git", "remote add origin \"" + url + "\"")) return log;
            }
            url = Remote(folder);
            if (url == null) { log.Add("No GitHub repository given."); return log; }
            if (!Step("git", "add -A")) return log;
            Step("git", "commit -q -m \"Converted " + DateTime.Now.ToString("yyyy-MM-dd HH:mm") + "\"", false);
            Step("git", "branch -M main", false);
            if (!Step("git", "push -u origin main --force")) return log;
            ok = true;
            log.Add("Sent to " + url);
            // The build, if the GitHub command line is there and signed in. The new workflow takes a moment to be seen.
            var m = Regex.Match(url, @"github\.com[/:]([^/]+/[^/]+?)(\.git)?/?$");
            if (m.Success)
            {
                string repo = m.Groups[1].Value;
                bool started = false;
                for (int i = 0; i < 5 && !started; i++)
                {
                    if (i > 0) System.Threading.Thread.Sleep(3000);
                    // On an Intel Mac: GitHub's Apple-silicon Macs are often all busy. A workflow from before the choice takes no -f.
                    try { started = Run("gh", "workflow run build.yml --repo " + repo + " --ref main -f mac=macos-15-intel", folder).code == 0
                                 || Run("gh", "workflow run build.yml --repo " + repo + " --ref main", folder).code == 0; } catch (Exception) { break; }
                }
                log.Add(started ? "Started the build. When it is done, the .ipa is on: https://github.com/" + repo + "/actions"
                                : "Start the build yourself: https://github.com/" + repo + "/actions (Build iPhone app, Run workflow).");
                log.Add("If GitHub's Mac minutes are used up, build it on Codemagic instead: https://codemagic.io/apps (Start new build). The project's README.md has the steps.");
            }
            return log;
        }

        static (int code, string text) Run(string exe, string args, string folder)
        {
            var p = new System.Diagnostics.ProcessStartInfo(exe, args) { WorkingDirectory = folder, UseShellExecute = false, RedirectStandardOutput = true, RedirectStandardError = true, CreateNoWindow = true };
            using var proc = System.Diagnostics.Process.Start(p);
            var err = proc.StandardError.ReadToEndAsync();
            string output = proc.StandardOutput.ReadToEnd();
            proc.WaitForExit();
            return (proc.ExitCode, output + err.Result);
        }
    }
}
