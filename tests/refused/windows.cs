// Things of Windows that an iPhone does not have.
using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
using Microsoft.Win32;

class Program
{
    [DllImport("user32.dll")] static extern bool MessageBeep(uint type);      //x DllImport: calls into Windows
    static void Main()
    {
        Process.Start("notepad.exe");                                         //x Process.Start: cannot start other programs
        var key = Registry.CurrentUser.OpenSubKey("Software");                //x Registry.CurrentUser: no Windows registry
        MessageBeep(0);
        string name = Environment.MachineName;                                //x Environment.MachineName: about the Windows PC
        int line = Console.Read();                                            //x Console.Read: no console to type in
        Console.WriteLine("still converted " + name + line);
        Environment.Exit(1);                                                  //x Environment.Exit: must not close itself
    }
}
