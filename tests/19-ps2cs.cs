// Made by Ps2Cs from ps/19-ps2cs.ps1. It uses WMI, which only has a stub here, so the C# cannot run on its own:
// expected by hand: what PowerShell printed for the script.
﻿// Converted from 19-ps2cs.ps1 by ps2cs.
// References needed to compile: PresentationCore.dll, PresentationFramework.dll, System.Data.dll, System.Management.dll, System.Xaml.dll, System.Xml.dll, WindowsBase.dll

using System;
using System.Collections;
using System.Collections.Generic;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;

public static class Program
{
    public static Hashtable state;

    [STAThread]
    public static void Main(string[] args)
    {
        var given = PS.ReadArgs(args, "Verbose?");
        bool verbose = PS.True(given["Verbose"]);
        object movie = new PSObj("Title", "Night Train", "Year", 1999, "Tags", new object[] { "drama", "rail" });
        PS.Set(movie, "Year", 2001);
        // A regex group by name, read by name, as $m.Groups["full"].Value does.
        var m1 = Regex.Match("https://b.cc/api/xyz", @"^https://(?:a\.cc/(?<full>api/(?<rest>\w+))|b\.cc/(?<full>api/(?<rest>\w+)))$");
        Console.WriteLine(PS.Str(PS.Get(PS.Index(m1.Groups, "full"), "Value")) + " " + PS.Str(PS.Get(PS.Index(m1.Groups, "rest"), "Value")) + " " + PS.Str(PS.Get(PS.Index(m1.Groups, 0), "Success")));
        // Query text built item by item, as $q = [Web.HttpUtility]::ParseQueryString(''); $q["a"] = 1 does.
        System.Collections.Specialized.NameValueCollection q1 = System.Web.HttpUtility.ParseQueryString(string.Empty);
        PS.SetIndex(q1, "a", 1);
        PS.SetIndex(q1, "b", "x y");
        Console.WriteLine(PS.Str(q1) + " " + PS.Str(PS.Index(q1, "a")));
        foreach (object item in PS.Each(movie))
        {
            PS.AddMember(item, "NoteProperty", "Rating", 7.5, false);
        }
        Console.WriteLine(PS.HostText(PS.Str(PS.Get(movie, "Title")) + " (" + PS.Str(PS.Get(movie, "Year")) + ") " + PS.Str(PS.Get(movie, "Rating"))));
        Console.WriteLine(PS.HostText("Tags: " + PS.Str(PS.Get(PS.Get(movie, "Tags"), "Count")) + " first=" + PS.Str(PS.Index(PS.Get(movie, "Tags"), 0)) + " last=" + PS.Str(PS.Index(PS.Get(movie, "Tags"), -1))));
        Console.WriteLine(PS.HostText("Upper: " + PS.Str(PS.Call(PS.Get(movie, "Title"), "ToUpper")) + " " + PS.Str(PS.Call(PS.Call(PS.Get(movie, "Title"), "Substring", 0, 5), "Trim")) + " " + PS.Str(PS.Call(PS.Get(movie, "Title"), "StartsWith", "Night"))));
        PS.WriteHost("Padded: [" + "ab".PadRight(4) + "]", ConsoleColor.Yellow, null, false == false, " ");
        Hashtable table = PS.Hash("b", 2, "a", 1);
        table["c"] = 3;
        PS.Set(table, "d", 4);
        Console.WriteLine(PS.HostText("Table: " + table.Count + " " + PS.Str(table["a"]) + " " + PS.Str(PS.Get(table, "c")) + " " + PS.Str(table.ContainsKey("d"))));
        object data = PS.FromJson("{\"results\":[{\"id\":7,\"title\":\"One\",\"release_date\":\"2020-05-01\"},{\"id\":9,\"title\":\"Two\"}]}", false);
        foreach (object r in PS.Each(PS.Get(data, "results")))
        {
            Console.WriteLine(PS.HostText("Result " + PS.Str(PS.Get(r, "id")) + ": " + PS.Str(PS.Get(r, "title")) + " " + PS.Str(PS.Get(r, "release_date"))));
        }
        object ids = PS.Collect(PS.ForEach(PS.Each(PS.Get(data, "results")), item => PS.Get(item, "id")));
        Console.WriteLine(PS.HostText("Ids: " + string.Join(",", PS.Strings(ids))));
        Console.WriteLine(PS.HostText(PS.ToJson(PS.One(PS.Index(PS.Get(data, "results"), 0)), 2, true)));
        double n = 42 + PS.To<double>("0.5");
        DateTime when = PS.To<DateTime>("2024-03-05");
        Console.WriteLine(PS.HostText("Number " + PS.Str(n) + ", year " + when.Year + ", " + Math.Max(3, 9) + " " + Math.Min(3, 9)));
        TimeSpan span = TimeSpan.FromSeconds(90);
        Console.WriteLine(PS.HostText("Span " + PS.Str(span.TotalMinutes)));
        string folder = PS.JoinPath(Path.GetTempPath(), "ps2cs-test");
        PS.NewItem(folder, null, "Directory", null, true);
        PS.SetContent(PS.JoinPath(folder, "a.txt"), "hello");
        foreach (object f in PS.GetChildItem(folder))
        {
            Console.WriteLine(PS.HostText("File " + PS.Str(PS.Get(f, "Name")) + " " + PS.Str(PS.Get(f, "Length")) + " " + PS.Str(PS.Get(f, "BaseName"))));
        }
        if (PS.TestPath(PS.JoinPath(folder, "a.txt")))
        {
            PS.RemoveItem(folder, true, true);
        }
        Console.WriteLine(PS.HostText("Gone: " + PS.Str(!PS.TestPath(folder))));
        PS.Quiet(() => PS.SetItemProperty(@"HKCU:\Software\Ps2CsTest", "Volume", 5, null));
        object volume = PS.Get(PS.Collect(PS.QuietStream(() => PS.GetItemProperty(@"HKCU:\Software\Ps2CsTest", null))), "Volume");
        Console.WriteLine(PS.HostText("Saved volume: " + PS.Str(volume)));
        object os = PS.Collect(PS.Cim("Win32_OperatingSystem"));
        Console.WriteLine(PS.HostText("System: " + PS.Str(PS.Get(os, "Caption") != null)));
        object curl = PS.Collect(PS.QuietStream(() => PS.GetCommand("curl.exe")));
        if (PS.True(curl) && verbose)
        {
            PS.Exec("curl.exe", "--version");
        }
        object p = PS.Collect(PS.GetProcess(null, Process.GetCurrentProcess().Id));
        Console.WriteLine(PS.HostText("Process name known: " + PS.Str(PS.Compare(PS.Get(p, "ProcessName"), x2 => PS.Ne(x2, "")))));
        object block = new Block((blockArgs, item, output) => {
            object x = PS.Index(blockArgs, 0);
            output.Write(PS.Mul(x, 2));
        });
        Console.WriteLine(PS.HostText("Block: " + PS.Str(PS.Invoke(block, 21))));
        state = Hashtable.Synchronized(PS.Hash("Count", 0));
        object space = new PSRunspace();
        PS.Set(space, "ApartmentState", "STA");
        // $space.Open()   (not needed in C#)
        ((PSRunspace)space).SetVariable("state", state);
        object worker = new PSWorker();
        PS.Set(worker, "Runspace", space);
        PS.Void(((PSWorker)worker).AddScript(new Block((blockArgs, item, output) => {
            object state2 = PS.Get(item, "state");
            PS.Set(state2, "Count", 5);
        })));
        object job = ((PSWorker)worker).BeginInvoke();
        while (!PS.True(PS.Get(job, "IsCompleted")))
        {
            System.Threading.Thread.Sleep(20);
        }
        Console.WriteLine(PS.HostText("Worker count: " + state.Count));
        // Add-Type -AssemblyName PresentationFramework   (a reference when compiling, see the top of this file)
        System.Xml.XmlDocument xaml = PS.To<System.Xml.XmlDocument>(@"<Window xmlns=""http://schemas.microsoft.com/winfx/2006/xaml/presentation"" xmlns:x=""http://schemas.microsoft.com/winfx/2006/xaml"" Title=""Player"" Width=""640"" Height=""360"">
  <Grid x:Name=""Root"" Background=""Black"">
    <MediaElement x:Name=""Media"" LoadedBehavior=""Manual"" />
    <StackPanel Orientation=""Horizontal"" VerticalAlignment=""Bottom"">
      <Button x:Name=""BtnPlay"" Content=""Play"" Width=""60"" />
      <Slider x:Name=""VolBar"" Minimum=""0"" Maximum=""1"" Value=""0.5"" Width=""100"" />
      <TextBlock x:Name=""Status"" Foreground=""White"" Text=""Ready"" />
    </StackPanel>
  </Grid>
</Window>");
        object win = System.Windows.Markup.XamlReader.Load(new System.Xml.XmlNodeReader(xaml));
        Hashtable ui = PS.Hash();
        foreach (object name in PS.Each(new object[] { "Root", "Media", "BtnPlay", "VolBar", "Status" }))
        {
            PS.SetIndex(ui, name, PS.Call(win, "FindName", new object[] { name }));
        }
        PS.Out(PS.Call(PS.Get(ui, "BtnPlay"), "Add_Click", new object[] { new Block((blockArgs, item, output) => {
            PS.Set(PS.Get(ui, "Status"), "Text", "Playing");
            output.Write(PS.Call(PS.Get(ui, "Media"), "Play"));
        }) }));
        PS.Set(PS.Get(ui, "VolBar"), "Value", 0.8);
        PS.Set(PS.Get(ui, "Media"), "Volume", PS.Get(PS.Get(ui, "VolBar"), "Value"));
        Console.WriteLine(PS.HostText("Window: " + PS.Str(PS.Get(win, "Title")) + " " + PS.Str(PS.Get(PS.Get(ui, "Status"), "Text")) + " " + PS.Str(PS.Get(PS.Get(ui, "Media"), "Volume"))));
        object accent = new System.Windows.Media.BrushConverter().ConvertFrom("#3B9EFF");
        if (verbose)
        {
            PS.Call(win, "ShowDialog");
        }
        Console.WriteLine(PS.HostText("Done"));
    }
}

// ---------------------------------------------------------------------------
// Helpers that reproduce PowerShell behavior. Only the ones this program uses.
// ---------------------------------------------------------------------------

/// <summary>An object with named properties, like [pscustomobject].</summary>
public class PSObj : System.ComponentModel.ICustomTypeDescriptor
{
    public readonly List<string> Names = new List<string>();
    readonly Dictionary<string, object> values = new Dictionary<string, object>(StringComparer.OrdinalIgnoreCase);
    public PSObj(params object[] pairs) { for (int i = 0; i + 1 < pairs.Length; i += 2) this[Convert.ToString(pairs[i])] = pairs[i + 1]; }
    public object this[string name]
    {
        get { object v; return values.TryGetValue(name, out v) ? v : null; }
        set { if (!values.ContainsKey(name)) Names.Add(name); values[name] = value; }
    }
    public bool Has(string name) { return values.ContainsKey(name); }
    public void Remove(string name) { if (values.Remove(name)) Names.RemoveAll(n => n.Equals(name, StringComparison.OrdinalIgnoreCase)); }
    public override string ToString() { return "@{" + string.Join("; ", Names.Select(n => n + "=" + PS.Str(values[n]))) + "}"; }

    // Lets lists, grids and bindings in windows read the properties (DisplayMember, DisplayMemberPath, {Binding Name}).
    class Column : System.ComponentModel.PropertyDescriptor
    {
        readonly Type type;
        public Column(string name, object value) : base(name, null) { type = value == null ? typeof(object) : value.GetType(); }
        public override Type ComponentType { get { return typeof(PSObj); } }
        public override Type PropertyType { get { return type; } }
        public override bool IsReadOnly { get { return false; } }
        public override object GetValue(object o) { return ((PSObj)o)[Name]; }
        public override void SetValue(object o, object value) { ((PSObj)o)[Name] = value; OnValueChanged(o, EventArgs.Empty); }
        public override bool CanResetValue(object o) { return false; }
        public override void ResetValue(object o) { }
        public override bool ShouldSerializeValue(object o) { return true; }
    }
    public System.ComponentModel.PropertyDescriptorCollection GetProperties() { return new System.ComponentModel.PropertyDescriptorCollection(Names.Where(n => n != "").Select(n => new Column(n, values[n])).ToArray()); }
    public System.ComponentModel.PropertyDescriptorCollection GetProperties(Attribute[] filter) { return GetProperties(); }
    public object GetPropertyOwner(System.ComponentModel.PropertyDescriptor p) { return this; }
    public System.ComponentModel.AttributeCollection GetAttributes() { return System.ComponentModel.AttributeCollection.Empty; }
    public System.ComponentModel.EventDescriptorCollection GetEvents() { return System.ComponentModel.EventDescriptorCollection.Empty; }
    public System.ComponentModel.EventDescriptorCollection GetEvents(Attribute[] filter) { return GetEvents(); }
    public System.ComponentModel.TypeConverter GetConverter() { return new System.ComponentModel.TypeConverter(); }
    public System.ComponentModel.EventDescriptor GetDefaultEvent() { return null; }
    public System.ComponentModel.PropertyDescriptor GetDefaultProperty() { return null; }
    public object GetEditor(Type type) { return null; }
    public string GetClassName() { return null; }
    public string GetComponentName() { return null; }
}

/// <summary>A script block kept as a value.</summary>
public class Block
{
    readonly Action<object[], object, PSOutput> body;
    public Block(Action<object[], object, PSOutput> body) { this.body = body; }
    public object Run(object item, params object[] args) { var o = new PSOutput(); body(args, item, o); return o.Result(); }
    public object Invoke(params object[] args) { return Run(null, args); }
    /// <summary>Wrap the block so that it can handle a .NET event or callback.</summary>
    public Delegate ToDelegate(Type type)
    {
        var invoke = type.GetMethod("Invoke");
        var ps = invoke.GetParameters().Select(p => System.Linq.Expressions.Expression.Parameter(p.ParameterType)).ToArray();
        var array = System.Linq.Expressions.Expression.NewArrayInit(typeof(object), ps.Select(p => System.Linq.Expressions.Expression.Convert(p, typeof(object))));
        System.Linq.Expressions.Expression call = System.Linq.Expressions.Expression.Call(System.Linq.Expressions.Expression.Constant(this), typeof(Block).GetMethod("Callback"), array);
        if (invoke.ReturnType != typeof(void)) call = System.Linq.Expressions.Expression.Convert(System.Linq.Expressions.Expression.Call(typeof(PS), "To", null, call, System.Linq.Expressions.Expression.Constant(invoke.ReturnType)), invoke.ReturnType);
        return System.Linq.Expressions.Expression.Lambda(type, call, ps).Compile();
    }
    public object Callback(object[] args) { object r = Run(args.Length > 1 ? args[1] : args.Length > 0 ? args[0] : null, args); return r; }
}

/// <summary>The settings and variables for a block that runs in the background; see PSWorker.</summary>
public class PSRunspace
{
    public object ApartmentState { get; set; }
    public readonly PSObj Variables = new PSObj();
    /// <summary>Give the block a variable. It gets the same object, not a copy.</summary>
    public void SetVariable(string name, object value) { lock (Variables) Variables[name] = value; }
    public void Close() { }
    public void Dispose() { }
}

/// <summary>Runs a block on a thread of its own. Close and Dispose do not stop it; the block ends by itself or with the program.</summary>
public class PSWorker
{
    Block script;
    public object Runspace { get; set; }
    public Exception Error;   // as in PowerShell, an error in the block does not reach the rest of the program
    public PSWorker AddScript(Block b) { script = b; return this; }
    public IAsyncResult BeginInvoke()
    {
        var space = (PSRunspace)Runspace;
        var done = new System.Threading.Tasks.TaskCompletionSource<object>();
        var t = new System.Threading.Thread(() =>
        {
            try { script.Run(space.Variables); }
            catch (Exception e) { Error = e; }
            done.SetResult(null);
        });
        t.IsBackground = true;
        t.SetApartmentState(string.Equals(Convert.ToString(space.ApartmentState), "STA", StringComparison.OrdinalIgnoreCase) ? System.Threading.ApartmentState.STA : System.Threading.ApartmentState.MTA);
        t.Start();
        return done.Task;
    }
    public void Dispose() { }
}

/// <summary>Collects what a function or block outputs.</summary>
public class PSOutput
{
    readonly List<object> list = new List<object>();
    public virtual void Write(object value)
    {
        if (value == null) list.Add(null);
        else foreach (object o in PS.Each(value)) list.Add(o);
    }
    public virtual object Result() { return list.Count == 0 ? null : list.Count == 1 ? list[0] : list.ToArray(); }
    public List<object> Items { get { return list; } }
}

/// <summary>A property to show, sort or select by; possibly computed.</summary>
public class Prop
{
    public string Name, Format;
    public Func<object, object> Value;
    public bool? Descending;
    public bool? Right;
    public int Width;
    public Prop(string name, Func<object, object> value, bool? descending = null, string format = null, int width = 0, bool? right = null)
    {
        Name = name; Value = value ?? (o => PS.Get(o, name)); Descending = descending; Format = format; Width = width; Right = right;
    }
}

public static class PS
{
    /// <summary>Read "-Name value" command-line arguments. Names ending in ? are switches.</summary>
    public static Hashtable ReadArgs(string[] args, params string[] names)
    {
        var r = PS.Hash();
        var free = new List<string>();
        var plain = names.Select(n => n.TrimEnd('?')).ToList();
        for (int i = 0; i < args.Length; i++)
        {
            var m = Regex.Match(args[i], @"^-([A-Za-z_]\w*)(?::(.*))?$");
            var hits = m.Success ? plain.Where(n => n.Equals(m.Groups[1].Value, StringComparison.OrdinalIgnoreCase)).ToList() : new List<string>();
            if (m.Success && hits.Count == 0) hits = plain.Where(n => n.StartsWith(m.Groups[1].Value, StringComparison.OrdinalIgnoreCase)).ToList();
            if (hits.Count != 1) { if (m.Success) throw new ArgumentException("Unknown parameter " + args[i]); free.Add(args[i]); continue; }
            bool isSwitch = names[plain.IndexOf(hits[0])].EndsWith("?");
            string given = m.Groups[2].Success ? m.Groups[2].Value : null;
            if (isSwitch) r[hits[0]] = given == null || !Regex.IsMatch(given, @"^(\$?false|0)$", RegexOptions.IgnoreCase);
            else if (given != null) r[hits[0]] = given;
            else if (i + 1 < args.Length) r[hits[0]] = args[++i];
            else throw new ArgumentException("Parameter " + args[i] + " needs a value.");
        }
        foreach (string n in names.Where(n => !n.EndsWith("?") && !r.ContainsKey(n))) { if (free.Count == 0) break; r[n] = free[0]; free.RemoveAt(0); }
        return r;
    }

    /// <summary>PowerShell's idea of true: not null, not zero, not empty.</summary>
    public static bool True(object v)
    {
        if (v == null) return false;
        if (v is bool) return (bool)v;
        var s = v as string;
        if (s != null) return s.Length > 0;
        if (v is char) return (char)v != 0;
        if (v.GetType().IsPrimitive || v is decimal) return Convert.ToDouble(v) != 0;
        if (v is IEnumerable && !(v is IDictionary) && !(v is System.Xml.XmlNode))
        {
            int n = 0; object first = null;
            foreach (object o in (IEnumerable)v) { if (n++ == 0) first = o; else return true; }
            return n == 1 && (first is IList ? ((IList)first).Count > 0 : PS.True(first));
        }
        return true;
    }

    public static void Set(object o, string name, object value)
    {
        if (o == null) throw new InvalidOperationException("The property '" + name + "' cannot be set on null.");
        if (o is PSObj) { if (!((PSObj)o).Has(name)) throw new InvalidOperationException("The property '" + name + "' cannot be found on this object."); ((PSObj)o)[name] = value; return; }
        var m = PS.FindMember(o.GetType(), name, false);
        var p = m as System.Reflection.PropertyInfo;
        if (o is IDictionary && (p == null || !p.CanWrite)) { ((IDictionary)o)[name] = value; return; }
        if (o is System.Data.DataRow && ((System.Data.DataRow)o).Table.Columns.Contains(name)) { ((System.Data.DataRow)o)[name] = value ?? DBNull.Value; return; }
        var x = o as System.Xml.XmlElement;
        if (x != null && m == null)
        {
            if (x.HasAttribute(name)) { x.SetAttribute(name, PS.Str(value)); return; }
            if (x[name] != null) { x[name].InnerText = PS.Str(value); return; }
        }
        if (p != null && p.CanWrite) { p.SetValue(o, PS.To(value, p.PropertyType), null); return; }
        if (m is System.Reflection.FieldInfo) { ((System.Reflection.FieldInfo)m).SetValue(o, PS.To(value, ((System.Reflection.FieldInfo)m).FieldType)); return; }
        if (o.GetType().IsCOMObject) { o.GetType().InvokeMember(name, System.Reflection.BindingFlags.SetProperty, null, o, new[] { value }); return; }
        if (PS.IsList(o)) { foreach (object e in PS.Each(o)) PS.Set(e, name, value); return; }
        throw new InvalidOperationException("The property '" + name + "' cannot be found on this object, or cannot be changed.");
    }

    /// <summary>Enumerate a value the way a pipeline does: lists item by item, anything else once, null not at all.</summary>
    public static IEnumerable<object> Each(object value)
    {
        if (value == null) yield break;
        var run = value as IEnumerator;         // $hashtable.GetEnumerator()
        if (run != null && !(value is IEnumerable)) { while (run.MoveNext()) yield return run.Current; yield break; }
        var e = value as IEnumerable;
        if (e == null || value is string || value is IDictionary || value is System.Xml.XmlNode) { yield return value; yield break; }
        foreach (object o in e) yield return o;
    }

    /// <summary>Add-Member.</summary>
    public static object AddMember(object o, string type, string name, object value, bool force)
    {
        var p = o as PSObj;
        if (p == null) throw new InvalidOperationException("Add-Member works on custom objects only in the C# version, not on " + (o == null ? "null" : o.GetType().Name) + ".");
        if (p.Has(name) && !force) throw new InvalidOperationException("Cannot add a member with the name \"" + name + "\" because a member with that name already exists.");
        if (type.Equals("ScriptProperty", StringComparison.OrdinalIgnoreCase) && value is Block) value = ((Block)value).Run(o, o);
        if (type.Equals("AliasProperty", StringComparison.OrdinalIgnoreCase)) value = p[PS.Str(value)];
        p[name] = value;
        return o;
    }

    /// <summary>Text as Write-Host shows it: hashtables as name=value pairs.</summary>
    public static string HostText(object v)
    {
        if (v is IDictionary) return string.Join(" ", ((IDictionary)v).Keys.Cast<object>().Select(k => "[" + PS.Str(k) + ", " + PS.Str(((IDictionary)v)[k]) + "]"));
        if (v is double || v is float || v is DateTime) return Convert.ToString(v, CultureInfo.CurrentCulture);
        if (v is IEnumerable && !(v is string) && !(v is System.Xml.XmlNode)) return string.Join(" ", PS.Each(v).Select(PS.HostText));
        return PS.Str(v);
    }

    /// <summary>Convert to text the way "$value" does.</summary>
    public static string Str(object v)
    {
        if (v == null) return "";
        var s = v as string;
        if (s != null) return s;
        if (v is FileSystemInfo) return ((FileSystemInfo)v).FullName;
        if (v is Exception) return ((Exception)v).Message;
        if (v is System.Xml.XmlElement || v is System.Xml.XmlDocument) return v is System.Xml.XmlElement && !((System.Xml.XmlElement)v).HasChildNodes ? "" : v.ToString();
        if (v is IEnumerable && !(v is IDictionary)) return string.Join(" ", PS.Each(v).Select(PS.Str));
        if (v is IFormattable) return ((IFormattable)v).ToString(null, CultureInfo.InvariantCulture);
        return v.ToString();
    }

    /// <summary>Read a property by name: of an object, a hashtable, XML, or every element of a list.</summary>
    public static object Get(object o, string name)
    {
        bool count = name.Equals("Count", StringComparison.OrdinalIgnoreCase) || name.Equals("Length", StringComparison.OrdinalIgnoreCase);
        if (o == null) return count ? (object)0 : null;
        var ps = o as PSObj;
        if (ps != null && ps.Has(name)) return ps[name];
        var d = o as IDictionary;
        if (d != null && d.Contains(name)) return d[name];
        var xml = o as System.Xml.XmlNode;
        if (xml != null)
        {
            var found = new List<object>();
            if (xml.Attributes != null) foreach (System.Xml.XmlAttribute a in xml.Attributes) if (a.Name.Equals(name, StringComparison.OrdinalIgnoreCase)) found.Add(a.Value);
            foreach (System.Xml.XmlNode n in xml.ChildNodes)
                if (n.Name.Equals(name, StringComparison.OrdinalIgnoreCase)) found.Add(n is System.Xml.XmlText ? n.Value : n is System.Xml.XmlElement && n.Attributes.Count == 0 && n.ChildNodes.Cast<System.Xml.XmlNode>().All(x => x is System.Xml.XmlText || x is System.Xml.XmlCDataSection) ? (object)n.InnerText : n);
            if (found.Count > 0) return PS.Collect(found);
        }
        if (o is System.Data.DataRow && ((System.Data.DataRow)o).Table.Columns.Contains(name)) { object cell = ((System.Data.DataRow)o)[name]; return cell; }
        if (o.GetType().IsArray && count) return ((System.Array)o).Length;
        var m = ps != null ? null : PS.FindMember(o.GetType(), name, false);
        if (m != null)
        {
            try { return m is System.Reflection.PropertyInfo ? ((System.Reflection.PropertyInfo)m).GetValue(o, null) : ((System.Reflection.FieldInfo)m).GetValue(o); }
            catch (System.Reflection.TargetInvocationException) { return null; }     // PowerShell shows such properties as empty
        }
        if (o.GetType().IsCOMObject)
        {
            try { return o.GetType().InvokeMember(name, System.Reflection.BindingFlags.GetProperty, null, o, null); }
            catch (System.Reflection.TargetInvocationException) { return null; } catch (System.Runtime.InteropServices.COMException) { return null; }
        }
        object extra = PS.ExtraProperty(o, name.ToLowerInvariant());
        if (extra != null) return extra;
        if (PS.IsList(o)) return PS.Collect(PS.Each(o).Where(x => x != null && PS.Has(x, name)).SelectMany(x => { object v = PS.Get(x, name); return v == null ? new object[] { null } : PS.Each(v); }));
        return count ? (object)1 : null;
    }

    /// <summary>Read one element, a slice, or a hashtable key. Out of range gives null, and -1 is the last element.</summary>
    public static object Index(object o, object key)
    {
        if (o == null) throw new NullReferenceException("Cannot index into a null array.");
        var d = o as IDictionary;
        if (PS.IsList(key) && !(d != null && d.Contains(key))) return PS.Each(key).Select(k => PS.Index(o, k)).ToArray();
        if (d != null)
        {
            if (d is System.Collections.Specialized.OrderedDictionary && key is int) { int at = (int)key; return at >= 0 && at < d.Count ? ((System.Collections.Specialized.OrderedDictionary)d)[at] : null; }
            if (key == null) return null;
            var gen = d.GetType().IsGenericType ? d.GetType().GetGenericArguments()[0] : typeof(object);
            object k = PS.To(key, gen);
            return d.Contains(k) ? d[k] : null;
        }
        var s = o as string;
        var list = o as IList;
        if (list != null && key is string && PS.Number(key) == null) return list.Cast<object>().FirstOrDefault(x => string.Equals(PS.Str(PS.Get(x, "Name")), (string)key, StringComparison.OrdinalIgnoreCase));
        if (s != null || list != null)
        {
            int i = PS.To<int>(key), n = s != null ? s.Length : list.Count;
            if (i < 0) i += n;
            return i < 0 || i >= n ? null : s != null ? (object)s[i] : list[i];
        }
        if (o is PSObj) return PS.Number(key) is int && PS.To<int>(key) == 0 ? o : null;
        var item = o.GetType().GetProperties().Where(p => p.GetIndexParameters().Length == 1).ToList();
        if (item.Count > 0) return PS.InvokeBest(item.Select(p => p.GetGetMethod()), o, new[] { key }, "Item");
        int zero = PS.To<int>(key);
        return zero == 0 || zero == -1 ? o : null;
    }

    /// <summary>Call a method by name.</summary>
    public static object Call(object o, string name, params object[] args)
    {
        if (o == null) throw new NullReferenceException("You cannot call the method \"" + name + "\" on a null value.");
        args = args ?? new object[] { null };
        object member = o is PSObj ? ((PSObj)o)[name] : o is IDictionary && ((IDictionary)o).Contains(name) ? ((IDictionary)o)[name] : null;
        if (member is Block) return ((Block)member).Run(o, args);
        if (o.GetType().IsCOMObject)
        {
            try { return o.GetType().InvokeMember(name, System.Reflection.BindingFlags.InvokeMethod, null, o, args); }
            catch (System.Reflection.TargetInvocationException e) { throw e.InnerException; }
        }
        var f = System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.Instance;
        var all = o.GetType().GetMethods(f).Where(m => m.Name.Equals(name, StringComparison.OrdinalIgnoreCase)).ToList();
        if (all.Count == 0 && PS.IsList(o)) return PS.Collect(PS.Each(o).SelectMany(x => PS.Each(PS.Call(x, name, args))));
        if (all.Count == 0) throw new MissingMethodException("Method invocation failed because [" + o.GetType().FullName + "] does not contain a method named '" + name + "'.");
        return PS.InvokeBest(all, o, args, name);
    }

    /// <summary>Print text, optionally colored.</summary>
    public static void WriteHost(object value, object color = null, object background = null, bool newLine = true, string separator = " ")
    {
        string text = value is IEnumerable && !(value is string) && !(value is IDictionary) ? string.Join(separator, PS.Each(value).Select(PS.Str)) : PS.Str(value);
        ConsoleColor f = Console.ForegroundColor, b = Console.BackgroundColor;
        try
        {
            if (color != null) Console.ForegroundColor = PS.To<ConsoleColor>(color);
            if (background != null) Console.BackgroundColor = PS.To<ConsoleColor>(background);
            Console.Write(text);
        }
        finally { if (color != null) Console.ForegroundColor = f; if (background != null) Console.BackgroundColor = b; }
        if (newLine) Console.WriteLine();
    }

    public static Hashtable Hash(params object[] pairs)
    {
        var h = new Hashtable(StringComparer.CurrentCultureIgnoreCase);
        for (int i = 0; i + 1 < pairs.Length; i += 2) h[pairs[i]] = pairs[i + 1];
        return h;
    }

    public static object FromJson(object text, bool asHashtable = false)
    {
        string s = string.Join("\n", PS.Strings(text));
        int i = 0;
        Action space = () => { while (i < s.Length && (char.IsWhiteSpace(s[i]) || s[i] == '\uFEFF')) i++; };
        Func<string, Exception> bad = m => new FormatException("Invalid JSON at position " + i + ": " + m);
        Func<string> str = () =>
        {
            var sb = new StringBuilder();
            for (i++; ; i++)
            {
                if (i >= s.Length) throw bad("unterminated string");
                if (s[i] == '"') { i++; return sb.ToString(); }
                if (s[i] != '\\') { sb.Append(s[i]); continue; }
                if (++i >= s.Length) throw bad("unterminated string");
                int k = "nrtbf".IndexOf(s[i]);
                if (k >= 0) sb.Append("\n\r\t\b\f"[k]);
                else if (s[i] == 'u') { if (i + 4 >= s.Length) throw bad("bad escape"); sb.Append((char)Convert.ToInt32(s.Substring(i + 1, 4), 16)); i += 4; }
                else sb.Append(s[i]);
            }
        };
        Func<object> value = null;
        value = () =>
        {
            space();
            if (i >= s.Length) throw bad("unexpected end");
            if (s[i] == '"')
            {
                string t = str();
                DateTime date;
                return Regex.IsMatch(t, @"^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(\.\d+)?(Z|[-+]\d\d:\d\d)?$") && DateTime.TryParse(t, CultureInfo.InvariantCulture, DateTimeStyles.RoundtripKind, out date) ? (object)date : t;
            }
            if (s[i] == '{')
            {
                var o = new PSObj(); var h = PS.Hash();
                i++; space();
                if (i < s.Length && s[i] == '}') { i++; return asHashtable ? (object)h : o; }
                while (true)
                {
                    space();
                    if (i >= s.Length || s[i] != '"') throw bad("expected a name");
                    string name = str();
                    space();
                    if (i >= s.Length || s[i] != ':') throw bad("expected ':'");
                    i++;
                    object v = value();
                    if (asHashtable) h[name] = v; else o[name] = v;
                    space();
                    if (i < s.Length && s[i] == ',') { i++; continue; }
                    if (i < s.Length && s[i] == '}') { i++; return asHashtable ? (object)h : o; }
                    throw bad("expected ',' or '}'");
                }
            }
            if (s[i] == '[')
            {
                var list = new List<object>();
                i++; space();
                if (i < s.Length && s[i] == ']') { i++; return list.ToArray(); }
                while (true)
                {
                    list.Add(value());
                    space();
                    if (i < s.Length && s[i] == ',') { i++; continue; }
                    if (i < s.Length && s[i] == ']') { i++; return list.ToArray(); }
                    throw bad("expected ',' or ']'");
                }
            }
            var m = new Regex(@"\G(true|false|null|-?\d+(\.\d+)?([eE][-+]?\d+)?)").Match(s, i);
            if (!m.Success) throw bad("unexpected '" + s[i] + "'");
            i += m.Length;
            if (m.Value == "true" || m.Value == "false") return m.Value == "true";
            return m.Value == "null" ? null : PS.Number(m.Value);
        };
        object result = value();
        space();
        if (i < s.Length) throw bad("unexpected text after the end");
        return result;
    }

    /// <summary>Turn pipeline output into one value: nothing, the single object, or an array.</summary>
    public static object Collect(IEnumerable<object> items)
    {
        var list = items.ToList();
        return list.Count == 0 ? null : list.Count == 1 ? list[0] : list.ToArray();
    }

    public static IEnumerable<object> ForEach(IEnumerable<object> items, Func<object, object> body)
    {
        foreach (object item in items)
        {
            object r = body(item);
            if (r == null) yield return null;
            else foreach (object o in PS.Each(r)) yield return o;
        }
    }
    public static IEnumerable<object> ForEach(IEnumerable<object> items, Action<object, PSOutput> body)
    {
        foreach (object item in items)
        {
            var output = new PSOutput();
            body(item, output);
            foreach (object o in output.Items) yield return o;
        }
    }

    public static string[] Strings(object v) { return PS.Each(v).Select(PS.Str).ToArray(); }

    public static string ToJson(object v, int depth = 2, bool compress = false, string indent = "")
    {
        if (v == null || v is DBNull) return "null";
        if (v is bool) return (bool)v ? "true" : "false";
        if (v is DateTime) return PS.JsonText(((DateTime)v).ToString("o"));
        if (v is Enum) return Convert.ToInt64(v).ToString();
        if (v is double || v is float) return Convert.ToDouble(v) == Math.Floor(Convert.ToDouble(v)) && Math.Abs(Convert.ToDouble(v)) < 1e15 ? Convert.ToDouble(v).ToString("0.0", CultureInfo.InvariantCulture) : Convert.ToDouble(v).ToString("R", CultureInfo.InvariantCulture);
        if (v.GetType().IsPrimitive && !(v is char) || v is decimal) return Convert.ToString(v, CultureInfo.InvariantCulture);
        if (v is string || v is char || v is Guid || v is Uri || v is Version || v is FileSystemInfo && depth < 0 || depth < 0) return PS.JsonText(PS.Str(v));
        string nl = compress ? "" : Environment.NewLine, inner = compress ? "" : indent + "  ", end = compress ? "" : indent;
        if (PS.IsList(v))
        {
            var items = PS.Each(v).Select(x => inner + PS.ToJson(x, depth - 1, compress, inner)).ToList();
            return items.Count == 0 ? "[]" : "[" + nl + string.Join("," + nl, items) + nl + end + "]";
        }
        var d = v as IDictionary;
        var pairs = (d != null ? d.Keys.Cast<object>().Select(k => new KeyValuePair<string, object>(PS.Str(k), d[k])) : PS.PropertyNames(v).Select(n => new KeyValuePair<string, object>(n, PS.Get(v, n))))
            .Select(p => inner + PS.JsonText(p.Key) + (compress ? ":" : ": ") + PS.ToJson(p.Value, depth - 1, compress, inner)).ToList();
        return pairs.Count == 0 ? "{}" : "{" + nl + string.Join("," + nl, pairs) + nl + end + "}";
    }

    /// <summary>A piped value as ConvertTo-Json sees it: one object stays one object.</summary>
    public static object One(object v) { var s = v as IEnumerable<object>; return s != null && !(v is System.Array) ? PS.Collect(s) : v; }

    /// <summary>Convert a value to a type using PowerShell's rules.</summary>
    public static T To<T>(object v) { return (T)PS.To(v, typeof(T)); }
    public static object To(object v, Type t)
    {
        if (t == typeof(object)) return v;
        if (t == typeof(string)) return PS.Str(v);
        if (t == typeof(bool)) return PS.True(v);
        Type inner = Nullable.GetUnderlyingType(t);
        if (inner != null) return v == null || v is string && (string)v == "" ? null : PS.To(v, inner);
        if (v != null && t.IsInstanceOfType(v)) return v;
        if (v == null) { if (!t.IsValueType) return null; if (t.IsPrimitive || t == typeof(decimal)) return Activator.CreateInstance(t); throw new InvalidCastException("Cannot convert null to type \"" + t.Name + "\"."); }
        var inv = CultureInfo.InvariantCulture;
        try
        {
            if (t == typeof(char[]) && v is string) return ((string)v).ToCharArray();
            if (t.IsArray)
            {
                Type el = t.GetElementType();
                var items = PS.Each(v).ToList();
                var a = System.Array.CreateInstance(el, items.Count);
                for (int i = 0; i < items.Count; i++) a.SetValue(PS.To(items[i], el), i);
                return a;
            }
            if (v is Block && typeof(Delegate).IsAssignableFrom(t)) return ((Block)v).ToDelegate(t);
            if (v is object[] && ((object[])v).Length == 1) return PS.To(((object[])v)[0], t);
            if (t.IsEnum) return v is string ? Enum.Parse(t, (string)v, true) : Enum.ToObject(t, PS.Number(v));
            if (t == typeof(char)) return v is string ? char.Parse((string)v) : Convert.ToChar(PS.Number(v));
            if (t.IsPrimitive || t == typeof(decimal))
            {
                if (v is string && t == typeof(decimal)) return decimal.Parse((string)v, NumberStyles.Any, inv);
                object n = PS.Number(v is string ? ((string)v).Replace(",", "") : v);
                if (n == null) throw new FormatException("Input string was not in a correct format.");
                return Convert.ChangeType(n, t, inv);
            }
            string s = PS.Str(v);
            if (t == typeof(DateTime)) return v is string ? DateTime.Parse(s, inv) : new DateTime(Convert.ToInt64(PS.Number(v)));
            if (t == typeof(TimeSpan)) return v is string ? TimeSpan.Parse(s, inv) : new TimeSpan(Convert.ToInt64(PS.Number(v)));
            if (t == typeof(Type))
            {
                Type found = Type.GetType(s, false, true) ?? Type.GetType("System." + s, false, true);
                foreach (var asm in AppDomain.CurrentDomain.GetAssemblies()) found = found ?? asm.GetType(s, false, true);
                if (found != null) return found;
            }
            if (t == typeof(System.Xml.XmlDocument)) { var x = new System.Xml.XmlDocument(); x.LoadXml(string.Join("\n", PS.Strings(v))); return x; }
            if (t == typeof(Regex)) return new Regex(s);
            if (v is IDictionary && t.GetConstructor(Type.EmptyTypes) != null && !typeof(IDictionary).IsAssignableFrom(t))
            {
                object made = Activator.CreateInstance(t);
                foreach (DictionaryEntry e in (IDictionary)v) PS.Set(made, PS.Str(e.Key), e.Value);
                return made;
            }
            if (typeof(IList).IsAssignableFrom(t) && t.GetConstructor(Type.EmptyTypes) != null)
            {
                var list = (IList)Activator.CreateInstance(t);
                Type el = t.IsGenericType ? t.GetGenericArguments()[0] : typeof(object);
                foreach (object o in PS.Each(v)) list.Add(PS.To(o, el));
                return list;
            }
            if (v is string)
            {
                var parse = t.GetMethod("Parse", new[] { typeof(string) });
                if (parse != null && parse.IsStatic) return parse.Invoke(null, new object[] { s });
            }
            var conv = v.GetType().GetMethods().Concat(t.GetMethods()).FirstOrDefault(m => (m.Name == "op_Implicit" || m.Name == "op_Explicit") && t.IsAssignableFrom(m.ReturnType) && m.GetParameters()[0].ParameterType.IsInstanceOfType(v));
            if (conv != null) return conv.Invoke(null, new[] { v });
            var ctor = t.GetConstructors().FirstOrDefault(c => c.GetParameters().Length == 1 && c.GetParameters()[0].ParameterType.IsInstanceOfType(v));
            if (ctor != null) return ctor.Invoke(new[] { v });
            if (v is string) return System.ComponentModel.TypeDescriptor.GetConverter(t).ConvertFromInvariantString(s);
        }
        catch (Exception e)
        {
            var r = e is System.Reflection.TargetInvocationException ? e.InnerException : e;
            throw new InvalidCastException("Cannot convert value \"" + PS.Str(v) + "\" to type \"" + t.FullName + "\". Error: \"" + r.Message + "\"", r);
        }
        throw new InvalidCastException("Cannot convert value \"" + PS.Str(v) + "\" to type \"" + t.FullName + "\".");
    }

    public static string JoinPath(object path, params string[] children)
    {
        string r = PS.Str(path);
        foreach (string c in children) r = r.TrimEnd('\\', '/') + "\\" + c.TrimStart('\\', '/');
        return r.Replace('/', '\\');
    }

    public static object NewItem(object path, string name, string type, object value, bool force)
    {
        string s = path == null ? name : name == null ? PS.Str(path) : PS.Str(path).TrimEnd('\\', '/') + "\\" + name;
        s = PS.FullPath(s);
        if (PS.IsRegistry(s)) { using (var k = PS.RegKey(s, true, true)) { if (value != null) k.SetValue("", PS.Str(value)); return PS.RegItem(k); } }
        string t = (type ?? "File").ToLowerInvariant();
        if (t == "directory" || t == "d" || t == "container")
        {
            if (Directory.Exists(s) && !force) throw new IOException("An item with the specified name " + s + " already exists.");
            return Directory.CreateDirectory(s);
        }
        if (t == "symboliclink" || t == "junction" || t == "hardlink")
        {
            string target = PS.FullPath(value);
            PS.ExecRead("cmd.exe", "/c", "mklink", t == "junction" ? "/J" : t == "hardlink" ? "/H" : Directory.Exists(target) ? "/D" : null, s, target).ToList();
            if (!File.Exists(s) && !Directory.Exists(s)) throw new IOException("Could not create the link " + s + ".");
            return PS.Collect(PS.GetItem(s));
        }
        if (File.Exists(s) && !force) throw new IOException("The file '" + s + "' already exists.");
        if (force) Directory.CreateDirectory(Path.GetDirectoryName(s));
        File.WriteAllText(s, value == null ? "" : PS.Str(value));
        return new FileInfo(s);
    }

    /// <summary>Set-Content and Add-Content.</summary>
    public static void SetContent(object path, object value, bool append = false, string encoding = null, bool newLine = true)
    {
        foreach (object one in PS.Each(path))
        {
            string p = PS.FullPath(one);
            if (value is byte[] || (encoding ?? "").Equals("Byte", StringComparison.OrdinalIgnoreCase)) { using (var s = new FileStream(p, append ? FileMode.Append : FileMode.Create)) { var b = PS.To<byte[]>(value); s.Write(b, 0, b.Length); } continue; }
            // Read everything first, in case the pipeline is still reading this very file.
            string text = string.Concat(PS.Each(value).Select(v => PS.Str(v) + (newLine ? Environment.NewLine : "")).ToArray());
            var enc = PS.TextEncoding(encoding);
            if (append) File.AppendAllText(p, text, enc); else File.WriteAllText(p, text, enc);
        }
    }

    /// <summary>Get-ChildItem for folders, the registry and env:. Folders that refuse access are skipped.</summary>
    public static IEnumerable<object> GetChildItem(object path = null, string filter = null, object include = null, object exclude = null, bool recurse = false, bool file = false, bool directory = false, bool force = false, int depth = -1, bool hidden = false, bool literal = false)
    {
        var inc = include == null ? null : PS.Strings(include).Select(x => PS.Wildcard(x)).ToList();
        var exc = exclude == null ? null : PS.Strings(exclude).Select(x => PS.Wildcard(x)).ToList();
        var fil = filter == null ? null : PS.Wildcard(filter == "*.*" ? "*" : filter);
        Func<FileSystemInfo, bool> want = f =>
        {
            if (file && f is DirectoryInfo || directory && f is FileInfo) return false;
            bool secret = (f.Attributes & FileAttributes.Hidden) != 0;
            if (hidden ? !secret : secret && !force) return false;
            return (fil == null || fil.IsMatch(f.Name)) && (inc == null || inc.Any(w => w.IsMatch(f.Name))) && (exc == null || !exc.Any(w => w.IsMatch(f.Name)));
        };
        foreach (object one in path == null ? new object[] { "." } : PS.Each(path))
        {
            string s = PS.FullPath(one);
            if (Regex.IsMatch(s, "^env:", RegexOptions.IgnoreCase))
            {
                foreach (DictionaryEntry e in Environment.GetEnvironmentVariables().Cast<DictionaryEntry>().OrderBy(e => PS.Str(e.Key))) if (s.Length <= 5 || PS.Like(e.Key, s.Substring(4).TrimStart('\\'))) yield return new PSObj("Name", e.Key, "Value", e.Value);
                continue;
            }
            if (PS.IsRegistry(s))
            {
                var keys = new Queue<string>(new[] { s.TrimEnd('\\', '*') });
                bool top = true;
                while (keys.Count > 0)
                    using (var k = PS.RegKey(keys.Dequeue(), false, false))
                    {
                        if (k == null) { if (top) PS.Fail(new FileNotFoundException("Cannot find path '" + s + "' because it does not exist.")); continue; }
                        top = false;
                        foreach (string n in k.GetSubKeyNames())
                        {
                            PSObj item = null;
                            try { using (var sub = k.OpenSubKey(n)) if (sub != null) item = PS.RegItem(sub); } catch (System.Security.SecurityException) { }
                            if (item == null) continue;
                            if ((inc == null || inc.Any(w => w.IsMatch(n))) && (exc == null || !exc.Any(w => w.IsMatch(n)))) yield return item;
                            if (recurse) keys.Enqueue("Registry::" + k.Name + "\\" + n);
                        }
                    }
                continue;
            }
            // Get-ChildItem *.txt -Recurse looks for *.txt in every folder below.
            string leaf = Path.GetFileName(s);
            if (recurse && !literal && leaf != null && PS.HasWildcard(leaf) && !PS.HasWildcard(Path.GetDirectoryName(s) ?? "")) { var w = PS.Wildcard(leaf); (inc = inc ?? new List<Regex>()).Add(w); s = Path.GetDirectoryName(s); one.ToString(); }
            else s = null;
            foreach (var root in PS.Items(s ?? one, literal))
            {
                if (root is FileInfo || s == null && one is string && PS.HasWildcard((string)one) && !recurse) { if (want(root)) yield return root; continue; }
                var dirs = new Stack<KeyValuePair<DirectoryInfo, int>>();
                dirs.Push(new KeyValuePair<DirectoryInfo, int>((DirectoryInfo)root, 0));
                while (dirs.Count > 0)
                {
                    var d = dirs.Pop();
                    FileSystemInfo[] kids;
                    try { kids = d.Key.GetFileSystemInfos(); }
                    catch (UnauthorizedAccessException e) { if (d.Value == 0 || PS.QuietDepth > 0) PS.Fail(e); else Console.Error.WriteLine(e.Message); continue; }
                    foreach (var f in kids.OrderBy(k => k is FileInfo ? 1 : 0).ThenBy(k => k.Name, StringComparer.OrdinalIgnoreCase)) if (want(f)) yield return f;
                    if (recurse || depth > d.Value)
                        foreach (var sub in kids.OfType<DirectoryInfo>().Where(k => (k.Attributes & FileAttributes.ReparsePoint) == 0 && (force || (k.Attributes & FileAttributes.Hidden) == 0)).OrderByDescending(k => k.Name, StringComparer.OrdinalIgnoreCase))
                            if (depth < 0 || d.Value < depth) dirs.Push(new KeyValuePair<DirectoryInfo, int>(sub, d.Value + 1));
                }
            }
        }
    }

    public static bool TestPath(object path, string type = "Any", bool literal = false)
    {
        string s = PS.Str(path);
        if (s == "") return false;
        s = PS.FullPath(path);
        if (Regex.IsMatch(s, "^env:", RegexOptions.IgnoreCase)) return Environment.GetEnvironmentVariable(s.Substring(4).TrimStart('\\')) != null;
        if (PS.IsRegistry(s)) { using (var k = PS.RegKey(s, false, false)) return k != null && !type.Equals("Leaf", StringComparison.OrdinalIgnoreCase); }
        if (Directory.Exists(s)) return !type.Equals("Leaf", StringComparison.OrdinalIgnoreCase);
        if (File.Exists(s)) return !type.Equals("Container", StringComparison.OrdinalIgnoreCase);
        if (literal || !PS.HasWildcard(s)) return false;
        try { return PS.Items(s).Any(f => type.Equals("Any", StringComparison.OrdinalIgnoreCase) || f is DirectoryInfo == type.Equals("Container", StringComparison.OrdinalIgnoreCase)); } catch (DirectoryNotFoundException) { return false; }
    }

    /// <summary>Remove-Item. Like PowerShell, it needs -Recurse before it deletes a folder that has something in it.</summary>
    public static void RemoveItem(object path, bool recurse = false, bool force = false, object include = null, object exclude = null, string filter = null, bool literal = false)
    {
        foreach (object one in PS.Each(path).ToList()) PS.Step(() =>
        {
            string s = PS.FullPath(one);
            if (Regex.IsMatch(s, "^env:", RegexOptions.IgnoreCase)) { Environment.SetEnvironmentVariable(s.Substring(4).TrimStart('\\'), null); return; }
            if (PS.IsRegistry(s))
            {
                int cut = s.TrimEnd('\\').LastIndexOf('\\');
                using (var parent = PS.RegKey(s.Substring(0, cut), true, false))
                {
                    if (parent == null) throw new FileNotFoundException("Cannot find path '" + s + "' because it does not exist.");
                    if (recurse) parent.DeleteSubKeyTree(s.TrimEnd('\\').Substring(cut + 1)); else parent.DeleteSubKey(s.TrimEnd('\\').Substring(cut + 1));
                }
                return;
            }
            foreach (var f in PS.Items(one, literal).ToList()) PS.Step(() =>
            {
                if (include != null && !PS.Strings(include).Any(x => PS.Like(f.Name, x)) || exclude != null && PS.Strings(exclude).Any(x => PS.Like(f.Name, x)) || filter != null && !PS.Like(f.Name, filter)) return;
                var d = f as DirectoryInfo;
                if (d == null) { if (force) f.Attributes = FileAttributes.Normal; f.Delete(); return; }
                if ((d.Attributes & FileAttributes.ReparsePoint) != 0) { d.Delete(); return; }        // remove a link, not what it points to
                if (!recurse && d.GetFileSystemInfos().Length > 0) throw new IOException("The folder " + d.FullName + " is not empty and -Recurse was not given.");
                if (force) foreach (var x in PS.GetChildItem(d.FullName, recurse: true, force: true, literal: true).OfType<FileInfo>().Where(x => x.IsReadOnly)) x.IsReadOnly = false;
                d.Delete(recurse);
            });
        });
    }

    /// <summary>-ErrorAction SilentlyContinue</summary>
    public static void Quiet(Action a) { PS.QuietValue(() => { a(); return null; }); }

    public static void SetItemProperty(object path, string name, object value, string type = null, bool mustBeNew = false, bool force = false)
    {
        string s = PS.FullPath(path);
        if (!PS.IsRegistry(s)) { foreach (object f in PS.Items(path)) PS.Set(f, name, value); return; }
        using (var k = PS.RegKey(s, true, false))
        {
            if (k == null) throw new FileNotFoundException("Cannot find path '" + s + "' because it does not exist.");
            if (name.Equals("(default)", StringComparison.OrdinalIgnoreCase)) name = "";
            bool there = k.GetValueNames().Contains(name, StringComparer.OrdinalIgnoreCase);
            if (mustBeNew && there && !force) throw new IOException("The property already exists.");
            var kind = type != null ? (Microsoft.Win32.RegistryValueKind)Enum.Parse(typeof(Microsoft.Win32.RegistryValueKind), type, true) : there ? k.GetValueKind(name) : value is int ? Microsoft.Win32.RegistryValueKind.DWord : value is long ? Microsoft.Win32.RegistryValueKind.QWord : value is byte[] ? Microsoft.Win32.RegistryValueKind.Binary : PS.IsList(value) ? Microsoft.Win32.RegistryValueKind.MultiString : Microsoft.Win32.RegistryValueKind.String;
            object v = kind == Microsoft.Win32.RegistryValueKind.DWord ? unchecked((int)PS.To<long>(value)) : kind == Microsoft.Win32.RegistryValueKind.QWord ? PS.To<long>(value) : kind == Microsoft.Win32.RegistryValueKind.Binary ? PS.To<byte[]>(value) : kind == Microsoft.Win32.RegistryValueKind.MultiString ? PS.Strings(value) : (object)PS.Str(value);
            k.SetValue(name, v, kind);
        }
    }

    public static IEnumerable<object> QuietStream(Func<IEnumerable<object>> f)
    {
        PS.Success = true;
        IEnumerator<object> e = null;
        while (true)
        {
            object current;
            PS.QuietDepth++;
            try { if (e == null) e = f().GetEnumerator(); if (!e.MoveNext()) yield break; current = e.Current; }
            catch (Exception x) { PS.Success = false; PS.Errors.Insert(0, x); yield break; }
            finally { PS.QuietDepth--; }
            yield return current;
        }
    }

    public static IEnumerable<object> GetItemProperty(object path, object names)
    {
        foreach (object one in PS.Each(path))
        {
            string s = PS.FullPath(one);
            if (!PS.IsRegistry(s)) { foreach (object f in PS.Items(one)) yield return names == null ? f : PS.Collect(PS.Select(new[] { f }, PS.Array(names))); continue; }
            var keys = s.EndsWith("\\*") ? PS.GetChildItem(s.Substring(0, s.Length - 2)).Select(k => PS.Str(((PSObj)k)["PSPath"])).ToList() : new List<string> { s };
            foreach (string key in keys)
                using (var k = PS.RegKey(key, false, false))
                {
                    if (k == null) { PS.Fail(new FileNotFoundException("Cannot find path '" + key + "' because it does not exist.")); continue; }
                    var o = new PSObj();
                    foreach (string n in k.GetValueNames()) if (names == null || PS.Strings(names).Any(x => PS.Like(n, x))) o[n == "" ? "(default)" : n] = k.GetValue(n);
                    if (names != null && o.Names.Count == 0) { if (keys.Count == 1) PS.Fail(new ArgumentException("Property " + PS.Str(names) + " does not exist at path " + k.Name + ".")); continue; }
                    o["PSPath"] = "Registry::" + k.Name;
                    o["PSChildName"] = k.Name.Substring(k.Name.LastIndexOf('\\') + 1);
                    yield return o;
                }
        }
    }

    /// <summary>Query WMI. Results are plain objects with the properties of the class.</summary>
    public static IEnumerable<object> Cim(string className, string filter = null, string scope = null, string query = null, string computer = null)
    {
        scope = (scope ?? "root\\cimv2").Replace('/', '\\');
        if (!string.IsNullOrEmpty(computer) && computer != "." && !computer.Equals("localhost", StringComparison.OrdinalIgnoreCase)) scope = "\\\\" + computer + "\\" + scope;
        using (var s = new System.Management.ManagementObjectSearcher(scope, query ?? "SELECT * FROM " + className + (string.IsNullOrEmpty(filter) ? "" : " WHERE " + filter)))
            foreach (System.Management.ManagementObject m in s.Get())
            {
                var o = new PSObj();
                foreach (System.Management.PropertyData p in m.Properties)
                {
                    object v = p.Value;
                    if (p.Type == System.Management.CimType.DateTime && v is string)
                        try { v = p.Name.Contains("Interval") || ((string)v).Contains(":") ? (object)System.Management.ManagementDateTimeConverter.ToTimeSpan((string)v) : System.Management.ManagementDateTimeConverter.ToDateTime((string)v); } catch (ArgumentException) { if (((string)v).StartsWith("99999999")) v = TimeSpan.MaxValue; }
                    o[p.Name] = v;
                }
                o["CimClass"] = m.ClassPath.ClassName;
                o["__PATH"] = m.Path.Path;
                yield return o;
            }
    }

    public static IEnumerable<object> GetCommand(object names)
    {
        foreach (string n in PS.Strings(names))
        {
            string p = PS.FindProgram(n);
            if (p == null) throw new System.ComponentModel.Win32Exception(2, "The term '" + n + "' is not recognized as the name of a program.");
            yield return new PSObj("CommandType", "Application", "Name", Path.GetFileName(p), "Source", p, "Path", p);
        }
    }

    /// <summary>Run a program in this console and wait for it.</summary>
    public static void Exec(string program, params object[] args)
    {
        Console.Out.Flush();
        using (var p = Process.Start(PS.StartInfo(program, args))) { p.WaitForExit(); PS.LastExitCode = p.ExitCode; PS.Success = p.ExitCode == 0; }
    }

    public static IEnumerable<object> GetProcess(object names, object ids)
    {
        if (ids != null)
        {
            foreach (object i in PS.Each(ids))
            {
                Process one = null;
                PS.Step(() => one = Process.GetProcessById(PS.To<int>(i)));
                if (one != null) yield return one;
            }
            yield break;
        }
        var all = Process.GetProcesses().OrderBy(p => p.ProcessName, StringComparer.OrdinalIgnoreCase).ToList();
        if (names == null) { foreach (var p in all) yield return p; yield break; }
        foreach (object n in PS.Each(names))
        {
            if (n is Process) { yield return n; continue; }
            string s = PS.Str(n);
            var hits = all.Where(p => PS.Like(p.ProcessName, s)).ToList();
            if (hits.Count == 0 && s.IndexOfAny(new[] { '*', '?' }) < 0) PS.Fail(new ArgumentException("Cannot find a process with the name \"" + s + "\"."));
            foreach (var p in hits) yield return p;
        }
    }

    /// <summary>A comparison used as a value: true/false for one object, the matching elements for a list.</summary>
    public static object Compare(object a, Func<object, bool> test)
    {
        if (a is IEnumerable && !(a is string) && !(a is IDictionary) && !(a is System.Xml.XmlNode)) return PS.Each(a).Where(test).ToArray();
        return test(a);
    }

    public static bool Ne(object a, object b, bool caseSensitive = false) { return PS.AnyOf(a, x => !PS.Same(x, b, caseSensitive)); }

    public static object Mul(object a, object b)
    {
        if (a is string) return PS.Repeat((string)a, PS.To<int>(b));
        if (a is IEnumerable) { var one = PS.Each(a).ToArray(); return Enumerable.Range(0, PS.To<int>(b)).SelectMany(i => one).ToArray(); }
        return PS.Arith('*', a, b);
    }

    /// <summary>The &amp; operator: run a script block or an external program.</summary>
    public static object Invoke(object command, params object[] args)
    {
        var b = command as Block;
        if (b != null) return b.Run(null, args ?? new object[] { null });
        if (command == null) throw new InvalidOperationException("There is no command to run.");
        return PS.Collect(PS.ExecRead(PS.Str(command), args));
    }

    /// <summary>Evaluate something and throw the result away.</summary>
    public static void Void(object value)
    {
        var lazy = value as IEnumerable<object>;
        if (lazy != null && !(value is ICollection)) foreach (object o in lazy) { }
    }

    public static void SetIndex(object o, object key, object value)
    {
        if (o == null) throw new NullReferenceException("Cannot index into a null array.");
        var d = o as IDictionary;
        var list = o as IList;
        if (d != null)
        {
            if (d is System.Collections.Specialized.OrderedDictionary && key is int && (int)key < d.Count) { ((System.Collections.Specialized.OrderedDictionary)d)[(int)key] = value; return; }
            var g = d.GetType().IsGenericType ? d.GetType().GetGenericArguments() : null;
            d[g == null ? key : PS.To(key, g[0])] = g == null || g.Length < 2 ? value : PS.To(value, g[1]);
        }
        else if (list != null)
        {
            int i = PS.To<int>(key);
            if (i < 0) i += list.Count;
            Type el = o.GetType().IsArray ? o.GetType().GetElementType() : o.GetType().IsGenericType ? o.GetType().GetGenericArguments()[0] : typeof(object);
            list[i] = PS.To(value, el);
        }
        else PS.InvokeBest(o.GetType().GetProperties().Where(p => p.GetIndexParameters().Length == 1 && p.CanWrite).Select(p => p.GetSetMethod()), o, new[] { key, value }, "Item");
    }

    /// <summary>Show a value on the console the way PowerShell does.</summary>
    public static void Out(object value)
    {
        foreach (string line in PS.Layout(PS.Each(value))) Console.WriteLine(line);
    }

    static System.Reflection.MemberInfo FindMember(Type t, string name, bool isStatic)
    {
        var f = System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.IgnoreCase | System.Reflection.BindingFlags.FlattenHierarchy | (isStatic ? System.Reflection.BindingFlags.Static : System.Reflection.BindingFlags.Instance);
        return t.GetProperties(f).Where(p => p.Name.Equals(name, StringComparison.OrdinalIgnoreCase) && p.GetIndexParameters().Length == 0).OrderBy(p => p.DeclaringType == t ? 0 : 1).Cast<System.Reflection.MemberInfo>().FirstOrDefault()
            ?? t.GetFields(f).FirstOrDefault(p => p.Name.Equals(name, StringComparison.OrdinalIgnoreCase));
    }

    static bool IsList(object o) { return o is IEnumerable && !(o is string) && !(o is IDictionary) && !(o is System.Xml.XmlNode); }

    /// <summary>Properties that PowerShell adds to .NET objects.</summary>
    static object ExtraProperty(object o, string name)
    {
        if (name == "psobject") return new PSObj("Properties", PS.PropertyNames(o).Select(n => (object)new PSObj("Name", n, "Value", PS.Get(o, n))).ToArray(), "TypeNames", new object[] { o.GetType().FullName });
        var p = o as Process;
        if (p != null)
            try
            {
                switch (name)
                {
                    case "name": return p.ProcessName;
                    case "cpu": return p.TotalProcessorTime.TotalSeconds;
                    case "ws": case "workingset": return p.WorkingSet64;
                    case "pm": return p.PagedMemorySize64;
                    case "vm": return p.VirtualMemorySize64;
                    case "npm": return p.NonpagedSystemMemorySize64;
                    case "handles": return p.HandleCount;
                    case "path": return p.MainModule.FileName;
                    case "company": return p.MainModule.FileVersionInfo.CompanyName;
                    case "description": return p.MainModule.FileVersionInfo.FileDescription;
                    case "fileversion": return p.MainModule.FileVersionInfo.FileVersion;
                    case "product": return p.MainModule.FileVersionInfo.ProductName;
                }
            }
            catch (Exception) { return null; }      // protected processes refuse to answer
        var f = o as FileSystemInfo;
        if (f != null)
            switch (name)
            {
                case "basename": return f is DirectoryInfo ? f.Name : Path.GetFileNameWithoutExtension(f.Name);
                case "psiscontainer": return f is DirectoryInfo;
                case "pspath": case "fullname": return f.FullName;
                case "pschildname": return f.Name;
                case "psparentpath": return Path.GetDirectoryName(f.FullName);
                case "versioninfo": return f is FileInfo ? FileVersionInfo.GetVersionInfo(f.FullName) : null;
                case "mode": return (f is DirectoryInfo ? "d" : "-") + ((f.Attributes & FileAttributes.Archive) != 0 ? "a" : "-") + ((f.Attributes & FileAttributes.ReadOnly) != 0 ? "r" : "-") + ((f.Attributes & FileAttributes.Hidden) != 0 ? "h" : "-") + ((f.Attributes & FileAttributes.System) != 0 ? "s" : "-") + "-";
            }
        if (o is DictionaryEntry && name == "name") return ((DictionaryEntry)o).Key;
        if (o is Exception) return name == "exception" ? o : name == "fullyqualifiederrorid" ? o.GetType().Name : null;
        if (name == "name" && o.GetType().Name == "ServiceController") return PS.Get(o, "ServiceName");
        return null;
    }

    public static bool Has(object o, string name)
    {
        if (o == null) return false;
        if (o is PSObj) return ((PSObj)o).Has(name);
        if (o is IDictionary && ((IDictionary)o).Contains(name)) return true;
        return PS.FindMember(o.GetType(), name, false) != null || PS.Get(o, name) != null && !name.Equals("Count", StringComparison.OrdinalIgnoreCase) && !name.Equals("Length", StringComparison.OrdinalIgnoreCase);
    }

    /// <summary>The number in a value: an int where possible, like PowerShell. Null when there is none.</summary>
    public static object Number(object v)
    {
        if (v == null) return 0;
        if (v is int || v is double || v is long || v is decimal) return v;
        if (v is bool) return (bool)v ? 1 : 0;
        if (v is char) return (int)(char)v;
        if (v is float) return (double)(float)v;
        if (v is ulong) return (ulong)v <= long.MaxValue ? (object)(long)(ulong)v : (double)(ulong)v;
        if (v is Enum) return Convert.ToInt32(v);
        if (v.GetType().IsPrimitive) { long n = Convert.ToInt64(v); return n == (int)n ? (object)(int)n : n; }
        var s = v as string;
        if (s == null) return null;
        s = s.Trim();
        if (s == "") return 0;
        int i; long l; double d;
        if (int.TryParse(s, NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture, out i)) return i;
        if (long.TryParse(s, NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture, out l)) return l;
        var unit = Regex.Match(s, @"^([-+]?[\d.]+)(kb|mb|gb|tb|pb)$", RegexOptions.IgnoreCase);
        if (unit.Success && double.TryParse(unit.Groups[1].Value, NumberStyles.Float, CultureInfo.InvariantCulture, out d))
            return PS.Number(Convert.ToInt64(d * Math.Pow(1024, "kmgtp".IndexOf(char.ToLowerInvariant(unit.Groups[2].Value[0])) + 1)).ToString());
        if (Regex.IsMatch(s, @"^0x[0-9a-f]{1,16}$", RegexOptions.IgnoreCase)) return s.Length <= 10 ? (object)Convert.ToInt32(s, 16) : Convert.ToInt64(s, 16);
        if (double.TryParse(s, NumberStyles.Float, CultureInfo.InvariantCulture, out d)) return d;
        return null;
    }

    /// <summary>Call the overload whose parameters fit the arguments best.</summary>
    static object InvokeBest(IEnumerable<System.Reflection.MethodBase> all, object target, object[] args, string what)
    {
        args = args ?? new object[] { null };
        var ranked = new List<KeyValuePair<int, Func<object>>>();
        foreach (var m in all)
        {
            if (m.ContainsGenericParameters) continue;
            var ps = m.GetParameters();
            bool spread = ps.Length > 0 && ps[ps.Length - 1].IsDefined(typeof(ParamArrayAttribute), false);
            foreach (bool expand in spread ? new[] { false, true } : new[] { false })
            {
                if (!expand && (args.Length > ps.Length || ps.Skip(args.Length).Any(p => !p.IsOptional)) || expand && args.Length < ps.Length - 1) continue;
                int score = expand ? 3 : 0;
                var types = args.Select((a, i) => expand && i >= ps.Length - 1 ? ps[ps.Length - 1].ParameterType.GetElementType() : ps[i].ParameterType).ToArray();
                for (int i = 0; i < args.Length && score < 1000; i++)
                {
                    Type t = types[i], at = args[i] == null ? null : args[i].GetType();
                    if (t.IsByRef) score = 1000;
                    else if (at == null) score += t.IsValueType ? 500 : 1;
                    else if (at == t) { }
                    else if (t == typeof(object)) score += 8;
                    else if (t.IsAssignableFrom(at)) score += 2;
                    else if (at.IsPrimitive && t.IsPrimitive && t != typeof(bool) && t != typeof(char)) score += t == typeof(double) ? 4 : t == typeof(long) ? 3 : t == typeof(int) ? 5 : 9;
                    else if (t == typeof(char[]) && at == typeof(string)) score += 11;
                    else if (t == typeof(char) && at == typeof(string)) score += ((string)args[i]).Length == 1 ? 10 : 1000;
                    else if (t == typeof(string)) score += 12;
                    else if (typeof(Delegate).IsAssignableFrom(t)) score += at == typeof(Block) ? 1 : 1000;
                    else if (t.IsEnum) score += 9;
                    else score += 20;
                }
                if (score >= 1000) continue;
                var method = m;
                bool ex = expand;
                ranked.Add(new KeyValuePair<int, Func<object>>(score, () =>
                {
                    var v = args.Select((a, i) => PS.To(a, types[i])).ToList();
                    if (ex)
                    {
                        int fixedCount = ps.Length - 1;
                        var rest = System.Array.CreateInstance(ps[fixedCount].ParameterType.GetElementType(), v.Count - fixedCount);
                        for (int i = fixedCount; i < v.Count; i++) rest.SetValue(v[i], i - fixedCount);
                        v = v.Take(fixedCount).ToList(); v.Add(rest);
                    }
                    for (int i = v.Count; i < ps.Length; i++) v.Add(ps[i].DefaultValue);
                    if (method is System.Reflection.ConstructorInfo) return new object[] { ((System.Reflection.ConstructorInfo)method).Invoke(v.ToArray()) };
                    object r = method.Invoke(target, v.ToArray());
                    return ((System.Reflection.MethodInfo)method).ReturnType == typeof(void) ? null : new object[] { r };
                }));
            }
        }
        Exception last = null;
        foreach (var c in ranked.OrderBy(r => r.Key))
            try { var r = (object[])c.Value(); return r == null ? new object[0] : r[0]; }
            catch (InvalidCastException e) { last = e; }              // the arguments do not fit after all: try the next
            catch (System.Reflection.TargetInvocationException e) { System.Runtime.ExceptionServices.ExceptionDispatchInfo.Capture(e.InnerException).Throw(); }
        if (last != null) throw last;
        throw new MissingMethodException("Cannot find an overload for \"" + what + "\" and the argument count: \"" + args.Length + "\".");
    }

    static string JsonText(string s)
    {
        var sb = new StringBuilder("\"");
        foreach (char c in s)
        {
            int k = "\"\\\n\r\t\b\f".IndexOf(c);
            if (k >= 0) sb.Append('\\').Append("\"\\nrtbf"[k]);
            else if (c < ' ') sb.Append("\\u").Append(((int)c).ToString("x4"));
            else sb.Append(c);
        }
        return sb.Append('"').ToString();
    }

    /// <summary>The properties worth showing for an object.</summary>
    public static List<string> PropertyNames(object o)
    {
        if (o is PSObj) return ((PSObj)o).Names.ToList();
        if (o is IDictionary) return ((IDictionary)o).Keys.Cast<object>().Select(PS.Str).ToList();
        if (o is System.Data.DataRow) return ((System.Data.DataRow)o).Table.Columns.Cast<System.Data.DataColumn>().Select(c => c.ColumnName).ToList();
        if (o is System.Xml.XmlNode) return (((System.Xml.XmlNode)o).Attributes == null ? new string[0] : ((System.Xml.XmlNode)o).Attributes.Cast<System.Xml.XmlNode>().Select(a => a.Name)).Concat(((System.Xml.XmlNode)o).ChildNodes.Cast<System.Xml.XmlNode>().Select(n => n.Name)).Distinct().ToList();
        var f = System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.Instance;
        return o.GetType().GetFields(f).Select(x => x.Name).Concat(o.GetType().GetProperties(f).Where(x => x.GetIndexParameters().Length == 0).Select(x => x.Name)).Distinct().ToList();
    }

    /// <summary>Resolve ~ and relative paths. Registry paths are left alone.</summary>
    public static string FullPath(object path)
    {
        string s = path is PSObj ? PS.Str(((PSObj)path)["PSPath"] ?? ((PSObj)path)["FullName"] ?? ((PSObj)path)["Path"] ?? ((PSObj)path)["Name"]) : PS.Str(path);
        s = Regex.Replace(s, @"^(Microsoft\.PowerShell\.Core\\)?FileSystem::", "", RegexOptions.IgnoreCase);
        if (PS.IsRegistry(s) || Regex.IsMatch(s, "^env:", RegexOptions.IgnoreCase)) return s;
        if (s == "") throw new ArgumentException("The path is empty.");
        if (s == "~" || s.StartsWith("~\\") || s.StartsWith("~/")) s = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile) + s.Substring(1);
        s = s.Replace('/', '\\');
        if (s.IndexOfAny(new[] { '*', '?' }) >= 0) return Path.IsPathRooted(s.Split('*', '?')[0]) ? s : Environment.CurrentDirectory.TrimEnd('\\') + "\\" + Regex.Replace(s, @"^\.\\", "");
        string full = Path.GetFullPath(s);
        return full.Length > 3 ? full.TrimEnd('\\') : full;
    }

    static bool IsRegistry(string s) { return Regex.IsMatch(s, @"^(Microsoft\.PowerShell\.Core\\)?(Registry::)?(HKLM:|HKCU:|HKCR:|HKU:|HKCC:|HKEY_)", RegexOptions.IgnoreCase); }

    /// <summary>Open a registry key from a path such as HKLM:\Software\X.</summary>
    public static Microsoft.Win32.RegistryKey RegKey(string path, bool write, bool create)
    {
        string s = Regex.Replace(path, @"^(Microsoft\.PowerShell\.Core\\)?(Registry::)?", "", RegexOptions.IgnoreCase).Replace('/', '\\');
        int i = s.IndexOf('\\');
        string hive = (i < 0 ? s : s.Substring(0, i)).TrimEnd(':').ToUpperInvariant(), rest = i < 0 ? "" : s.Substring(i + 1).Trim('\\');
        Microsoft.Win32.RegistryKey root =
            hive == "HKLM" || hive == "HKEY_LOCAL_MACHINE" ? Microsoft.Win32.Registry.LocalMachine :
            hive == "HKCU" || hive == "HKEY_CURRENT_USER" ? Microsoft.Win32.Registry.CurrentUser :
            hive == "HKCR" || hive == "HKEY_CLASSES_ROOT" ? Microsoft.Win32.Registry.ClassesRoot :
            hive == "HKU" || hive == "HKEY_USERS" ? Microsoft.Win32.Registry.Users : Microsoft.Win32.Registry.CurrentConfig;
        return create ? root.CreateSubKey(rest) : root.OpenSubKey(rest, write);
    }

    static PSObj RegItem(Microsoft.Win32.RegistryKey k) { return new PSObj("Name", k.Name, "Property", k.GetValueNames().Cast<object>().ToArray(), "PSChildName", k.Name.Substring(k.Name.LastIndexOf('\\') + 1), "PSPath", "Registry::" + k.Name, "SubKeyCount", k.SubKeyCount, "ValueCount", k.ValueCount); }

    /// <summary>Run a program and return its output lines.</summary>
    public static IEnumerable<object> ExecRead(string program, params object[] args) { return PS.ExecCore(program, args, null, false); }

    public static IEnumerable<object> GetItem(object path, bool literal = false, bool force = false)
    {
        foreach (object one in PS.Each(path))
        {
            string s = PS.FullPath(one);
            if (PS.IsRegistry(s)) { using (var k = PS.RegKey(s, false, false)) { if (k == null) PS.Fail(new FileNotFoundException("Cannot find path '" + s + "' because it does not exist.")); else yield return PS.RegItem(k); } }
            else foreach (var f in PS.Items(one, literal)) yield return f;
        }
    }

    static Encoding TextEncoding(string name)
    {
        switch ((name ?? "").ToLowerInvariant())
        {
            case "ascii": return Encoding.ASCII;
            case "unicode": case "string": case "utf16": case "utf-16": return Encoding.Unicode;
            case "bigendianunicode": return Encoding.BigEndianUnicode;
            case "utf32": return Encoding.UTF32;
            case "default": case "oem": case "ansi": return Encoding.Default;
            case "utf8": case "utf8bom": case "utf-8": return new UTF8Encoding(true);
            case "": case "utf8nobom": return new UTF8Encoding(false);
            default: return Encoding.GetEncoding(name);
        }
    }

    /// <summary>Turn a wildcard pattern (* ? [a-z]) into a regular expression.</summary>
    public static Regex Wildcard(string pattern, bool caseSensitive = false)
    {
        var sb = new StringBuilder("^");
        for (int i = 0; i < pattern.Length; i++)
        {
            char c = pattern[i];
            int close = c == '[' ? pattern.IndexOf(']', i + 1) : -1;
            if (c == '*') sb.Append(".*");
            else if (c == '?') sb.Append('.');
            else if (c == '`' && i + 1 < pattern.Length) sb.Append(Regex.Escape(pattern[++i].ToString()));
            else if (close > i + 1) { sb.Append('[').Append(pattern.Substring(i + 1, close - i - 1).Replace("\\", "\\\\").Replace("^", "\\^")).Append(']'); i = close; }
            else sb.Append(Regex.Escape(c.ToString()));
        }
        return new Regex(sb.Append("$").ToString(), RegexOptions.Singleline | (caseSensitive ? RegexOptions.None : RegexOptions.IgnoreCase));
    }

    public static bool Like(object a, string pattern, bool caseSensitive = false) { var r = PS.Wildcard(pattern, caseSensitive); return PS.AnyOf(a, x => r.IsMatch(PS.Str(x))); }

    /// <summary>One item of a list failed. With SilentlyContinue the command goes on with the next one; otherwise this stops it.</summary>
    public static void Fail(Exception e)
    {
        if (PS.QuietDepth == 0) throw e;
        PS.Success = false;
        PS.Errors.Insert(0, e);
    }

    static bool HasWildcard(string s) { return s.IndexOfAny(new[] { '*', '?' }) >= 0; }

    /// <summary>The files and folders that paths (with wildcards) refer to. A missing plain path is an error.</summary>
    public static IEnumerable<FileSystemInfo> Items(object path, bool literal = false)
    {
        foreach (object one in PS.Each(path))
        {
            if (one is FileSystemInfo) { yield return (FileSystemInfo)one; continue; }
            string p = PS.FullPath(one);
            if (Directory.Exists(p)) { yield return new DirectoryInfo(p); continue; }
            if (File.Exists(p)) { yield return new FileInfo(p); continue; }
            bool brackets = p.IndexOf('[') >= 0 && p.IndexOf(']') > p.IndexOf('[');
            if (literal || !PS.HasWildcard(p) && !brackets) { PS.Fail(new FileNotFoundException("Cannot find path '" + p + "' because it does not exist.", p)); continue; }
            var parts = p.Split('\\').ToList();
            int start = p.StartsWith("\\\\") ? 4 : 1;
            IEnumerable<string> found = new[] { string.Join("\\", parts.Take(start)) + "\\" };
            for (int i = start; i < parts.Count; i++)
            {
                string part = parts[i]; bool last = i == parts.Count - 1;
                if (part == "") continue;
                if (!PS.HasWildcard(part) && part.IndexOf('[') < 0) { found = found.Select(f => Path.Combine(f, part)).Where(f => Directory.Exists(f) || last && File.Exists(f)).ToList(); continue; }
                var w = PS.Wildcard(part);
                found = found.SelectMany(f => last ? Directory.GetFileSystemEntries(f) : Directory.GetDirectories(f)).Where(f => w.IsMatch(Path.GetFileName(f))).ToList();
            }
            foreach (string f in found) yield return Directory.Exists(f) ? (FileSystemInfo)new DirectoryInfo(f) : new FileInfo(f);
        }
    }

    /// <summary>Above 0 while a command with -ErrorAction SilentlyContinue runs.</summary>
    [ThreadStatic] static int QuietDepth;

    /// <summary>Do one item of a list; see Fail.</summary>
    public static void Step(Action a) { try { a(); } catch (Exception e) { if (PS.QuietDepth == 0) throw; PS.Fail(e); } }

    public static object QuietValue(Func<object> f)
    {
        PS.Success = true;
        PS.QuietDepth++;
        try { return f(); } catch (Exception e) { PS.Success = false; PS.Errors.Insert(0, e); return null; } finally { PS.QuietDepth--; }
    }

    public static bool Success = true;

    public static ArrayList Errors = new ArrayList();

    /// <summary>Select-Object.</summary>
    public static IEnumerable<object> Select(IEnumerable<object> items, object[] props, int first = -1, int last = -1, int skip = 0, int skipLast = 0, bool unique = false, string expand = null, object[] exclude = null, int[] index = null)
    {
        if (last >= 0 && first < 0) { var all = items.ToList(); items = all.Skip(Math.Max(0, all.Count - last - skip)).Take(Math.Min(last, Math.Max(0, all.Count - skip))); }
        else if (last >= 0) { var all = items.Skip(skip).ToList(); items = all.Take(first).Concat(all.Skip(Math.Max(first, all.Count - last))); }
        else
        {
            if (skip > 0) items = items.Skip(skip);
            if (skipLast > 0) { var all = items.ToList(); items = all.Take(Math.Max(0, all.Count - skipLast)); }
            if (first >= 0) items = items.Take(first);
        }
        if (index != null) { var all = items.ToList(); items = index.Where(i => i >= 0 && i < all.Count).OrderBy(i => i).Select(i => all[i]); }
        var seen = new HashSet<string>();
        var no = exclude == null ? null : exclude.Select(x => PS.Wildcard(PS.Str(x))).ToList();
        foreach (object o in items)
        {
            IEnumerable<object> result;
            if (expand != null)
            {
                if (o != null && !PS.Has(o, expand)) throw new ArgumentException("Property \"" + expand + "\" cannot be found.");
                result = PS.Each(PS.Get(o, expand));
            }
            else if (props != null || no != null)
            {
                var r = new PSObj();
                object from = o;
                foreach (var p in PS.Props(props, from)) if (no == null || !no.Any(n => n.IsMatch(p.Name))) r[p.Name] = p.Value(from);
                result = new object[] { r };
            }
            else result = new[] { o };
            foreach (object x in result)
                if (!unique || seen.Add(x is PSObj ? x.ToString() : PS.Str(x))) yield return x;
        }
    }

    public static object[] Array(object value) { return value as object[] ?? PS.Each(value).ToArray(); }

    /// <summary>Find a program on the PATH.</summary>
    public static string FindProgram(string name)
    {
        if (name.IndexOfAny(new[] { '\\', '/' }) >= 0) { string p = PS.FullPath(name); return File.Exists(p) ? p : File.Exists(p + ".exe") ? p + ".exe" : null; }
        var ext = Path.HasExtension(name) ? new[] { "" } : new[] { ".exe", ".com", ".cmd", ".bat" };
        return (Environment.GetEnvironmentVariable("PATH") ?? "").Split(';').Where(d => d.Trim() != "").SelectMany(d => ext.Concat(new[] { ".exe", ".cmd", ".bat" }).Select(x => Path.Combine(Environment.ExpandEnvironmentVariables(d.Trim().Trim('"')), name + x))).FirstOrDefault(File.Exists);
    }

    static ProcessStartInfo StartInfo(string program, object[] args)
    {
        string exe = PS.FindProgram(program);
        if (exe == null) throw new System.ComponentModel.Win32Exception(2, "The program '" + program + "' was not found.");
        return new ProcessStartInfo(exe, PS.CommandLine(args)) { UseShellExecute = false, WorkingDirectory = Environment.CurrentDirectory };
    }

    public static int LastExitCode;

    /// <summary>Comparisons with a list on the left ask whether any element matches.</summary>
    static bool AnyOf(object a, Func<object, bool> test)
    {
        if (a is IEnumerable && !(a is string) && !(a is IDictionary) && !(a is System.Xml.XmlNode)) return PS.Each(a).Any(test);
        return test(a);
    }

    static bool Same(object a, object b, bool caseSensitive)
    {
        if (a == null || b == null) return a == b;
        if (a is string || a is bool || a is char || a is IComparable)
        {
            try { return PS.CompareValues(a, b, caseSensitive) == 0; } catch (InvalidCastException) { return false; } catch (ArgumentException) { return false; }
        }
        return a.Equals(b) || a is Type && b is Type && a == b;
    }

    public static string Repeat(string s, int times) { return new StringBuilder().Insert(0, s ?? "", Math.Max(0, times)).ToString(); }

    static object Arith(char op, object a, object b)
    {
        object x = PS.Number(a), y = PS.Number(b);
        if (x == null || y == null) throw new InvalidCastException("Cannot convert value \"" + PS.Str(x == null ? a : b) + "\" to a number.");
        if (x is decimal || y is decimal)
        {
            decimal m = Convert.ToDecimal(x), n = Convert.ToDecimal(y);
            return op == '+' ? m + n : op == '-' ? m - n : op == '*' ? m * n : op == '/' ? m / n : m % n;
        }
        double p = Convert.ToDouble(x), q = Convert.ToDouble(y);
        if (x is double || y is double) return op == '+' ? p + q : op == '-' ? p - q : op == '*' ? p * q : op == '/' ? p / q : p % q;
        long i = Convert.ToInt64(x), j = Convert.ToInt64(y), r;
        if ((op == '/' || op == '%') && j == 0) throw new DivideByZeroException("Attempted to divide by zero.");
        if (op == '/' && i % j != 0) return p / q;
        try { checked { r = op == '+' ? i + j : op == '-' ? i - j : op == '*' ? i * j : op == '/' ? i / j : i % j; } }
        catch (OverflowException) { return op == '+' ? p + q : op == '-' ? p - q : p * q; }
        if (x is int && y is int) return r == (int)r ? (object)(int)r : (double)r;
        return r;
    }

    /// <summary>Text lines for a series of objects: tables for up to four properties, lists for more.</summary>
    public static IEnumerable<string> Layout(IEnumerable<object> items)
    {
        var batch = new List<object>();
        string kind = null;
        foreach (object o in items.SelectMany(PS.Each).Concat(new object[] { typeof(PS) }))
        {
            bool end = o is Type && (Type)o == typeof(PS);
            string k = end || PS.IsPlain(o) ? null : o.GetType().FullName + "|" + string.Join(",", PS.DefaultColumns(o));
            if (batch.Count > 0 && k != kind)
            {
                var cols = PS.DefaultColumns(batch[0]).Cast<object>().ToArray();
                bool table = cols.Length <= 4 || batch[0] is Process;
                foreach (string s in table ? PS.Table(batch, cols, kind) : PS.ListLines(batch, cols)) yield return s;
                batch.Clear();
            }
            kind = k;
            if (end) yield break;
            if (k != null) { batch.Add(o is IDictionary ? (object)((IDictionary)o).Cast<DictionaryEntry>().Select(e => (object)new PSObj("Name", e.Key, "Value", e.Value)).ToArray() : o); if (o is IDictionary) { var rows = (object[])batch[batch.Count - 1]; batch.RemoveAt(batch.Count - 1); batch.AddRange(rows); } }
            else if (o != null) { lastColumns = null; yield return o is DateTime ? ((DateTime)o).ToString("F") : o is Exception ? ((Exception)o).Message : o is IFormattable ? ((IFormattable)o).ToString(null, CultureInfo.CurrentCulture) : o.ToString(); }
        }
    }

    static IEnumerable<object> ExecCore(string program, object[] args, IEnumerable<object> input, bool errorsToo)
    {
        var info = PS.StartInfo(program, args);
        info.RedirectStandardOutput = true;
        info.RedirectStandardError = errorsToo;
        info.RedirectStandardInput = input != null;
        using (var p = Process.Start(info))
        using (var lines = new System.Collections.Concurrent.BlockingCollection<string>())
        {
            int open = errorsToo ? 2 : 1;
            DataReceivedEventHandler got = (s, e) => { if (e.Data != null) lines.Add(e.Data); else if (System.Threading.Interlocked.Decrement(ref open) == 0) lines.CompleteAdding(); };
            p.OutputDataReceived += got;
            p.BeginOutputReadLine();
            if (errorsToo) { p.ErrorDataReceived += got; p.BeginErrorReadLine(); }
            if (input != null) { try { foreach (object o in input) p.StandardInput.WriteLine(PS.Str(o)); p.StandardInput.Close(); } catch (IOException) { } }
            foreach (string l in lines.GetConsumingEnumerable()) yield return l;
            p.WaitForExit();
            PS.LastExitCode = p.ExitCode; PS.Success = p.ExitCode == 0;
        }
    }

    /// <summary>Expand a property list: names, wildcards and computed properties.</summary>
    static List<Prop> Props(object[] list, object sample)
    {
        var r = new List<Prop>();
        foreach (object o in list ?? new object[] { "*" })
        {
            if (o is Prop) { r.Add((Prop)o); continue; }
            if (o is IDictionary) { var d = (IDictionary)o; object ex = d["Expression"] ?? d["e"]; string n = PS.Str(d["Name"] ?? d["n"] ?? d["Label"] ?? d["l"] ?? ex); r.Add(new Prop(n, ex is Block ? (Func<object, object>)(x => ((Block)ex).Run(x)) : x => PS.Get(x, PS.Str(ex)))); continue; }
            if (o is Block) { var b = (Block)o; r.Add(new Prop("Value", x => b.Run(x))); continue; }
            string name = PS.Str(o);
            if (name.IndexOfAny(new[] { '*', '?' }) < 0) { r.Add(new Prop(sample == null ? name : PS.PropertyNames(sample).FirstOrDefault(n => n.Equals(name, StringComparison.OrdinalIgnoreCase)) ?? name, null)); continue; }
            var w = PS.Wildcard(name);
            if (sample != null) foreach (string n in PS.PropertyNames(sample).Where(n => w.IsMatch(n) && !r.Any(x => x.Name == n))) r.Add(new Prop(n, null));
        }
        return r;
    }

    /// <summary>Quote arguments so that the program receives them exactly as given.</summary>
    public static string CommandLine(object[] args)
    {
        return string.Join(" ", (args ?? new object[0]).SelectMany(PS.Each).Select(PS.Str).Select(a =>
            a != "" && a.IndexOfAny(new[] { ' ', '\t', '"', '\n' }) < 0 ? a : "\"" + Regex.Replace(Regex.Replace(a, @"(\\*)""", "$1$1\\\""), @"(\\+)$", "$1$1") + "\""));
    }

    /// <summary>Order two values; the right one is converted to the type of the left one.</summary>
    public static int CompareValues(object a, object b, bool caseSensitive = false)
    {
        if (a == null || b == null) return a == b ? 0 : a == null ? (PS.Number(b) != null && !(b is string) && Convert.ToDouble(PS.Number(b)) < 0 ? 1 : -1) : (PS.Number(a) != null && !(a is string) && Convert.ToDouble(PS.Number(a)) < 0 ? -1 : 1);
        if (a is string) return string.Compare((string)a, PS.Str(b), !caseSensitive, CultureInfo.InvariantCulture);
        if (a is bool) return ((bool)a).CompareTo(PS.True(b));
        if (a is char) return string.Compare(a.ToString(), PS.Str(b), !caseSensitive, CultureInfo.InvariantCulture);
        object x = a is Enum ? null : PS.Number(a);
        if (x != null)
        {
            object y = PS.Number(b);
            if (y == null) throw new InvalidCastException("Cannot compare \"" + PS.Str(a) + "\" with \"" + PS.Str(b) + "\".");
            if (x is double || y is double) return Convert.ToDouble(x).CompareTo(Convert.ToDouble(y));
            return Convert.ToDecimal(x).CompareTo(Convert.ToDecimal(y));
        }
        if (a is IComparable) return ((IComparable)a).CompareTo(PS.To(b, a.GetType()));
        return string.Compare(PS.Str(a), PS.Str(b), !caseSensitive, CultureInfo.InvariantCulture);
    }

    /// <summary>Is this shown as text rather than as a table?</summary>
    static bool IsPlain(object o)
    {
        return o == null || o is string || o.GetType().IsPrimitive || o is decimal || o is Enum || o is DateTime || o is Exception || o is Uri || o is Block || o is System.Net.IPAddress;
    }

    static string[] DefaultColumns(object o)
    {
        if (o is IDictionary) return new[] { "Name", "Value" };
        if (o is FileSystemInfo) return new[] { "Mode", "LastWriteTime", "Length", "Name" };
        if (o is Process) return new[] { "Handles", "WS", "CPU", "Id", "ProcessName" };
        if (o.GetType().Name == "ServiceController") return new[] { "Status", "Name", "DisplayName" };
        return PS.PropertyNames(o).ToArray();
    }

    static string lastColumns;
    static int[] lastWidths;
    /// <summary>Lines of a table.</summary>
    public static IEnumerable<string> Table(IEnumerable<object> items, object[] columns = null, string continues = null, bool hideHeaders = false, string groupBy = null)
    {
        var rows = items.Where(o => o != null).ToList();
        if (rows.Count == 0) yield break;
        if (groupBy != null)
        {
            foreach (var g in rows.GroupBy(r => PS.Str(PS.Get(r, groupBy)))) { yield return ""; yield return "   " + groupBy + ": " + g.Key; foreach (string s in PS.Table(g, columns, null, hideHeaders)) yield return s; }
            yield break;
        }
        if (rows.All(PS.IsPlain)) { foreach (object o in rows) yield return PS.Str(o); yield break; }
        var cols = PS.Props(columns ?? PS.DefaultColumns(rows[0]).Cast<object>().ToArray(), rows[0]);
        var cells = rows.Select(r => cols.Select(c => c.Value(r)).ToArray()).ToList();
        var text = cells.Select(r => r.Select((v, i) => PS.Cell(v, cols[i])).ToArray()).ToList();
        var right = cols.Select((c, i) => c.Right ?? cells.Any(r => r[i] != null) && cells.Where(r => r[i] != null).All(r => r[i].GetType().IsPrimitive && !(r[i] is bool) && !(r[i] is char) || r[i] is decimal)).ToArray();
        bool go = continues != null && continues == lastColumns && lastWidths.Length == cols.Count;
        int[] width = go ? lastWidths : cols.Select((c, i) => c.Width > 0 ? c.Width : Math.Max(c.Name.Length, text.Max(r => r[i].Length))).ToArray();
        Func<string[], string> line = r => string.Join(" ", r.Select((s, i) =>
        {
            if (cols[i].Width > 0 && s.Length > width[i]) s = width[i] > 3 ? s.Substring(0, width[i] - 3) + "..." : s.Substring(0, width[i]);
            return right[i] ? s.PadLeft(width[i]) : i == cols.Count - 1 ? s : s.PadRight(width[i]);
        })).TrimEnd();
        if (!go)
        {
            yield return "";
            if (!hideHeaders) { yield return line(cols.Select(c => c.Name).ToArray()); yield return line(cols.Select(c => new string('-', c.Name.Length)).ToArray()); }
        }
        foreach (var r in text) yield return line(r);
        lastColumns = continues; lastWidths = width;
        if (continues == null) yield return "";
    }

    /// <summary>Lines of "Name : value", one block per object.</summary>
    public static IEnumerable<string> ListLines(IEnumerable<object> items, object[] columns = null)
    {
        foreach (object o in items.Where(x => x != null))
        {
            if (PS.IsPlain(o)) { yield return PS.Str(o); continue; }
            object row = o is IDictionary ? PS.ToPSObj(o) : o;
            var cols = PS.Props(columns, row);
            int w = cols.Count == 0 ? 0 : cols.Max(c => c.Name.Length);
            yield return "";
            foreach (var c in cols) yield return c.Name.PadRight(w) + " : " + PS.Cell(c.Value(row), c);
        }
        yield return "";
    }

    static string Cell(object v, Prop p)
    {
        if (p.Format != null && v is IFormattable) return p.Format.Contains("{") ? string.Format(p.Format, v) : ((IFormattable)v).ToString(p.Format, CultureInfo.CurrentCulture);
        if (v is double || v is float) return Convert.ToDouble(v).ToString(Math.Abs(Convert.ToDouble(v) % 1) < 1e-12 ? "0" : "0.00", CultureInfo.CurrentCulture).Replace("-0.00", "0.00");
        if (v is IDictionary) return "{" + string.Join(", ", ((IDictionary)v).Keys.Cast<object>().Select(PS.Str)) + "}";
        if (PS.IsList(v)) { var all = PS.Each(v).Take(5).Select(PS.Str).ToList(); return "{" + string.Join(", ", all.Take(4)) + (all.Count > 4 ? "..." : "") + "}"; }
        if (v is DateTime) return ((DateTime)v).ToString();
        return PS.Str(v).Replace("\r", "").Replace("\n", " ");
    }

    public static object ToPSObj(object v)
    {
        var d = v as IDictionary;
        if (d == null) return v;
        var o = new PSObj();
        foreach (DictionaryEntry e in d) o[PS.Str(e.Key)] = e.Value;
        return o;
    }
}
