// Files, folders and paths. Everything happens in the folder for temporary files.
using System;
using System.IO;
using System.Linq;

class Program
{
    static void Main()
    {
        string dir = Path.Combine(Path.GetTempPath(), "cs2swift-test-" + Guid.NewGuid());
        Directory.CreateDirectory(dir);                            //= try CS.createFolder(dir)
        string file = Path.Combine(dir, "a.txt");
        File.WriteAllText(file, "one\ntwo\n");                     //! its own folders
        File.AppendAllText(file, "three");
        Console.WriteLine(File.Exists(file) + " " + File.ReadAllText(file).Length + " " + File.ReadAllLines(file).Length + " " + File.Exists(dir) + " " + Directory.Exists(dir));
        foreach (string line in File.ReadLines(file)) Console.Write(line + ";");
        Console.WriteLine();
        File.WriteAllLines(Path.Combine(dir, "b.log"), new[] { "x", "y" });
        File.Copy(file, Path.Combine(dir, "c.txt"));
        Directory.CreateDirectory(Path.Combine(dir, "sub"));
        File.Move(Path.Combine(dir, "c.txt"), Path.Combine(dir, "sub", "d.txt"));
        Console.WriteLine(string.Join(",", Directory.GetFiles(dir).Select(f => Path.GetFileName(f)).OrderBy(f => f)) + " " + Directory.GetFiles(dir, "*.txt").Length + " " + Directory.GetFiles(dir, "*.txt", SearchOption.AllDirectories).Length + " " + Directory.GetDirectories(dir).Length);
        Console.WriteLine(Path.GetExtension(file) + " " + Path.GetFileNameWithoutExtension(file) + " " + Path.GetFileName(Path.ChangeExtension(file, ".md")) + " " + (Path.GetDirectoryName(file) == dir));
        using (var w = new StreamWriter(file)) { w.Write("a"); w.WriteLine(1); w.WriteLine("b"); }
        using (var r = new StreamReader(file))                     //= defer {
        {
            string line;
            while ((line = r.ReadLine()) != null) Console.Write("<" + line + ">");
            Console.WriteLine();
        }
        try { File.ReadAllText(Path.Combine(dir, "none")); } catch (FileNotFoundException) { Console.WriteLine("not found"); }
        File.WriteAllBytes(file, new byte[] { 65, 66 });
        Console.WriteLine(File.ReadAllText(file) + File.ReadAllBytes(file)[1]);
        File.Delete(file);
        Directory.Delete(dir, true);
        Console.WriteLine(Directory.Exists(dir));
    }
}
