using System;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Text;
using System.Windows.Forms;

namespace Cs2Swift
{
    class Window : Form
    {
        readonly TextBox source = Box(), code = Box(), bad = Box(), notes = Box();
        readonly Label status = new Label { AutoSize = true, Margin = new Padding(12, 9, 0, 0) };
        readonly string home = Database.Home;
        string file;
        Result last;

        static TextBox Box()
        {
            return new TextBox { Multiline = true, ScrollBars = ScrollBars.Both, WordWrap = false, AcceptsTab = true, AcceptsReturn = true, MaxLength = 0, Dock = DockStyle.Fill, Font = new Font("Consolas", 10f) };
        }

        Button Add(Control bar, string text, Action a)
        {
            var b = new Button { Text = text, AutoSize = true, Padding = new Padding(6, 2, 6, 2) };
            b.Click += (s, e) => Try(a);
            bar.Controls.Add(b);
            return b;
        }

        void Try(Action a) { try { a(); } catch (Exception x) { MessageBox.Show(this, x.Message, "cs2swift", MessageBoxButtons.OK, MessageBoxIcon.Error); } }

        static Control Titled(string title, Control c)
        {
            var g = new Panel { Dock = DockStyle.Fill };
            g.Controls.Add(c);
            g.Controls.Add(new Label { Text = title, Dock = DockStyle.Top, Height = 22, TextAlign = ContentAlignment.MiddleLeft });
            return g;
        }

        /// <summary>The same with a button next to the title that copies what is in the box.</summary>
        Control Titled(string title, TextBox box, string copy)
        {
            var g = new Panel { Dock = DockStyle.Fill };
            var top = new FlowLayoutPanel { Dock = DockStyle.Top, AutoSize = true, WrapContents = false };
            top.Controls.Add(new Label { Text = title, AutoSize = true, Margin = new Padding(0, 10, 8, 0) });
            Add(top, copy, () => { if (box.Text != "") Clipboard.SetText(box.Text); });
            g.Controls.Add(box);
            g.Controls.Add(top);
            return g;
        }

        Window()
        {
            Text = "C# to Swift";
            Font = SystemFonts.MessageBoxFont;
            Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath);
            ClientSize = new Size(1200, 760);
            StartPosition = FormStartPosition.CenterScreen;
            code.ReadOnly = bad.ReadOnly = notes.ReadOnly = true;
            code.BackColor = bad.BackColor = notes.BackColor = SystemColors.Window;
            AllowDrop = true;
            DragEnter += (s, e) => { if (e.Data.GetDataPresent(DataFormats.FileDrop)) e.Effect = DragDropEffects.Copy; };
            DragDrop += (s, e) => Try(() => Open(((string[])e.Data.GetData(DataFormats.FileDrop))[0]));

            var bar = new FlowLayoutPanel { Dock = DockStyle.Top, AutoSize = true, Padding = new Padding(4) };
            Add(bar, "Open C#...", () => { using (var d = new OpenFileDialog { Filter = "C# files|*.cs|All files|*.*" }) if (d.ShowDialog(this) == DialogResult.OK) Open(d.FileName); });
            Add(bar, "Convert (F5)", Go);
            Add(bar, "Copy Swift", () => { if (code.Text != "") Clipboard.SetText(code.Text); });
            Add(bar, "Save Swift...", () => { if (Ready()) using (var d = new SaveFileDialog { Filter = "Swift file|*.swift", FileName = BaseName() + ".swift" }) if (d.ShowDialog(this) == DialogResult.OK) File.WriteAllText(d.FileName, last.Code, new UTF8Encoding(false)); });
            Add(bar, "Make iPhone project...", () => { string f = MakeProject(); if (f != null) Send(f); });
            Add(bar, "Build .ipa on this PC", () => { string f = MakeProject(); if (f != null) BuildHere(f); });
            Add(bar, "Copy report", () => { if (last != null && last.Report() != "") Clipboard.SetText(last.Report()); });
            Add(bar, "Clear", () => { file = null; last = null; source.Text = code.Text = bad.Text = notes.Text = status.Text = ""; source.Focus(); });
            bar.Controls.Add(status);

            var top = new SplitContainer { Dock = DockStyle.Fill, SplitterDistance = 75 };
            top.Panel1.Controls.Add(Titled("C# (paste here, or drop a file)", source));
            top.Panel2.Controls.Add(Titled("Swift", code));
            var bottom = new SplitContainer { Dock = DockStyle.Fill, SplitterDistance = 75 };
            bottom.Panel1.Controls.Add(Titled("Unsupported", bad, "Copy unsupported"));
            bottom.Panel2.Controls.Add(Titled("Notes (works differently in Swift)", notes, "Copy notes"));
            var all = new SplitContainer { Dock = DockStyle.Fill, Orientation = Orientation.Horizontal };
            all.Panel1.Controls.Add(top);
            all.Panel2.Controls.Add(bottom);
            Controls.Add(all);
            Controls.Add(bar);
            Load += (s, e) => { all.SplitterDistance = all.Height * 2 / 3; top.SplitterDistance = top.Width * 45 / 100; bottom.SplitterDistance = bottom.Width / 2; };
            KeyPreview = true;
            KeyDown += (s, e) =>
            {
                if (e.KeyCode == Keys.F5) Try(Go);
                if (e.Control && e.KeyCode == Keys.A && ActiveControl != null) { foreach (var b in new[] { source, code, bad, notes }) if (b.Focused) b.SelectAll(); e.SuppressKeyPress = true; }
            };
        }

        static string Crlf(string s) => s.Replace("\r\n", "\n").Replace("\n", "\r\n");
        string BaseName() => Path.GetFileNameWithoutExtension(file ?? "Program");
        void Open(string path) { source.Text = Crlf(File.ReadAllText(path)); file = path; Go(); BeginInvoke(() => source.Select(0, 0)); }

        /// <summary>Converts again first, so that what is saved always matches the C# on screen.</summary>
        bool Ready() { last = null; Go(); return last != null && last.Code != null; }

        void Go()
        {
            if (source.Text.Trim() == "") return;
            Cursor = Cursors.WaitCursor;
            try
            {
                // Loaded every time, so edits to the database count at once.
                last = Converter.Convert_(Database.Load(home), source.Text, file == null ? "pasted C#" : Path.GetFileName(file), file);
            }
            finally { Cursor = Cursors.Default; }
            UnknownLog.Add(home, last);
            code.Text = Crlf(last.Code ?? "");
            bad.Text = last.Unsupported();
            notes.Text = last.Notes();
            status.Text = last.Summary();
            status.ForeColor = last.Complete ? Color.DarkGreen : Color.Firebrick;
        }

        /// <summary>Writes the project of the C# on screen; gives back its folder, or null if it was cancelled.</summary>
        string MakeProject()
        {
            if (!Ready()) return null;
            string folder = ProjectFolder();
            if (folder == null) return null;
            bool update = File.Exists(Path.Combine(folder, "project.yml"));
            {
                string icon = null;
                var answer = MessageBox.Show(this, update ? "Give the app a new icon (.ico file)? No keeps the one it has." : "Do you want to give the app an icon (.ico file)?", "Icon", MessageBoxButtons.YesNoCancel, MessageBoxIcon.Question);
                if (answer == DialogResult.Cancel) return null;
                if (answer == DialogResult.Yes)
                    using (var o = new OpenFileDialog { Title = "Choose an icon", Filter = "Icons|*.ico" })
                    {
                        if (o.ShowDialog(this) != DialogResult.OK) return null;
                        icon = o.FileName;
                    }
                var errors = IPhoneProject.Write(home, last, folder, BaseName(), icon);
                if (errors.Count > 0) { MessageBox.Show(this, string.Join("\n", errors.Take(12)), "cs2swift"); return null; }
                Remember(folder);
                return folder;
            }
        }

        /// <summary>Builds the .ipa with xtool in WSL, in a window that shows what it prints and can stop it.</summary>
        void BuildHere(string folder)
        {
            using var f = new Form { Text = "Building the .ipa", ClientSize = new Size(760, 420), StartPosition = FormStartPosition.CenterParent, MinimizeBox = false, ShowInTaskbar = false, Icon = Icon, Font = Font };
            var text = Box();
            text.ReadOnly = text.WordWrap = true; text.BackColor = SystemColors.Window;
            var bar = new FlowLayoutPanel { Dock = DockStyle.Bottom, AutoSize = true, Padding = new Padding(4), FlowDirection = FlowDirection.RightToLeft };
            var stop = new System.Threading.CancellationTokenSource();
            string ipa = null;
            bool done = false;
            var close = Add(bar, "Stop", () => { if (done) f.Close(); else stop.Cancel(); });
            var show = Add(bar, "Show the .ipa", () => System.Diagnostics.Process.Start("explorer.exe", "/select,\"" + ipa + "\""));
            show.Enabled = false;
            var copy = Add(bar, "Copy text", () => { if (text.Text != "") Clipboard.SetText(text.Text); });
            f.Controls.Add(text);
            f.Controls.Add(bar);
            f.FormClosing += (s, e) => { if (!done) { e.Cancel = true; stop.Cancel(); } };
            text.Text = "Building " + folder + "\r\nThe first time takes a few minutes, after that it is faster.\r\n\r\n";
            f.Shown += async (s, e) =>
            {
                var watch = System.Diagnostics.Stopwatch.StartNew();
                System.Collections.Generic.List<string> log;
                try { log = await System.Threading.Tasks.Task.Run(() => LocalBuild.Build(home, folder, l => f.BeginInvoke(() => text.AppendText(l + "\r\n")), stop.Token, out ipa)); }
                catch (Exception x) { log = new System.Collections.Generic.List<string> { x.Message }; }
                done = true;
                text.AppendText("\r\n" + string.Join("\r\n", log) + "\r\n");
                if (ipa != null) text.AppendText("It took " + (int)watch.Elapsed.TotalSeconds + " seconds.\r\n");
                f.Text = ipa != null ? "The .ipa is ready" : stop.IsCancellationRequested ? "Stopped" : "The .ipa could not be built";
                close.Text = "Close";
                show.Enabled = ipa != null;
            };
            f.ShowDialog(this);
        }

        /// <summary>
        /// The project folder: the one made last time for this file, if wanted, or one chosen. Choosing an
        /// existing project folder updates it; choosing any other folder makes "name-iPhone" inside it.
        /// </summary>
        string ProjectFolder()
        {
            string before = Remembered();
            if (before != null && File.Exists(Path.Combine(before, "project.yml")))
            {
                var a = MessageBox.Show(this, "Update the iPhone project made last time?\n\n" + before + "\n\nNo: choose another folder.", "cs2swift", MessageBoxButtons.YesNoCancel, MessageBoxIcon.Question);
                if (a == DialogResult.Cancel) return null;
                if (a == DialogResult.Yes) return before;
            }
            using var d = new FolderBrowserDialog
            {
                Description = "Choose the project folder to update, or the folder to make a new one in",
                UseDescriptionForTitle = true,
                ShowNewFolderButton = true,
                SelectedPath = before != null ? Path.GetDirectoryName(before) : Path.GetDirectoryName(file ?? Environment.GetFolderPath(Environment.SpecialFolder.Desktop) + "\\x"),
            };
            if (d.ShowDialog(this) != DialogResult.OK) return null;
            string chosen = d.SelectedPath;
            if (File.Exists(Path.Combine(chosen, "project.yml")) || !Directory.Exists(chosen) || !Directory.EnumerateFileSystemEntries(chosen).Any()) return chosen;
            return Path.Combine(chosen, BaseName() + "-iPhone");
        }

        // Which project folder each .cs file went to, in %APPDATA%\Cs2Swift\projects.txt: "file|folder" lines.
        static string ProjectsFile => Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "Cs2Swift", "projects.txt");
        string Remembered()
        {
            if (file == null || !File.Exists(ProjectsFile)) return null;
            return File.ReadAllLines(ProjectsFile).Select(l => l.Split('|')).Where(p => p.Length == 2 && string.Equals(p[0], Path.GetFullPath(file), StringComparison.OrdinalIgnoreCase)).Select(p => p[1]).LastOrDefault();
        }
        void Remember(string folder)
        {
            if (file == null) return;
            string key = Path.GetFullPath(file);
            var lines = File.Exists(ProjectsFile) ? File.ReadAllLines(ProjectsFile).Where(l => !l.StartsWith(key + "|", StringComparison.OrdinalIgnoreCase)).ToList() : new System.Collections.Generic.List<string>();
            lines.Add(key + "|" + folder);
            Directory.CreateDirectory(Path.GetDirectoryName(ProjectsFile));
            File.WriteAllLines(ProjectsFile, lines);
        }

        /// <summary>Sends the project to GitHub and starts the build: the first time it asks for the repository, then it remembers it.</summary>
        void Send(string folder)
        {
            string remote = GitHubSend.Remote(folder);
            string ask = "Made " + folder + "\n\nSend it to GitHub and start the build of the .ipa?" + (remote != null ? "\n\nRepository: " + remote : "");
            if (MessageBox.Show(this, ask, "cs2swift", MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes) return;
            string url = null;
            if (remote == null)
            {
                url = AskText("Address of your private GitHub repository for this app\n(make an empty one on github.com first), like https://github.com/you/MyApp", "https://github.com/");
                if (string.IsNullOrWhiteSpace(url) || url.Trim().TrimEnd('/') == "https://github.com") return;
                url = url.Trim();
            }
            Cursor = Cursors.WaitCursor;
            System.Collections.Generic.List<string> log;
            bool ok;
            try { log = GitHubSend.Send(folder, url, out ok); }
            catch (Exception e) { log = new System.Collections.Generic.List<string> { "Could not run git: " + e.Message + "\nIs Git for Windows installed?" }; ok = false; }
            finally { Cursor = Cursors.Default; }
            MessageBox.Show(this, string.Join("\n", log), "cs2swift", MessageBoxButtons.OK, ok ? MessageBoxIcon.Information : MessageBoxIcon.Warning);
        }

        string AskText(string question, string start)
        {
            using var f = new Form { Text = "cs2swift", Width = 560, Height = 190, FormBorderStyle = FormBorderStyle.FixedDialog, StartPosition = FormStartPosition.CenterParent, MinimizeBox = false, MaximizeBox = false };
            var label = new Label { Text = question, Left = 12, Top = 12, Width = 520, Height = 48 };
            var box = new TextBox { Text = start, Left = 12, Top = 66, Width = 520 };
            var okButton = new Button { Text = "OK", Left = 356, Top = 104, Width = 84, DialogResult = DialogResult.OK };
            var cancel = new Button { Text = "Cancel", Left = 448, Top = 104, Width = 84, DialogResult = DialogResult.Cancel };
            f.Controls.AddRange(new Control[] { label, box, okButton, cancel });
            f.AcceptButton = okButton; f.CancelButton = cancel;
            f.Shown += (s, e) => { box.Focus(); box.SelectionStart = box.Text.Length; };
            return f.ShowDialog(this) == DialogResult.OK ? box.Text : null;
        }

        [STAThread]
        static void Main(string[] args)
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.SetHighDpiMode(HighDpiMode.SystemAware);
            var w = new Window();
            if (args.Length > 0) w.Load += (s, e) => w.Try(() => w.Open(args[0]));
            Application.Run(w);
        }
    }
}
