// A console program that asks for things. The answers are in input-17.txt.
using System;

class Program
{
    static void Print(string s) { Console.WriteLine("* " + s); }
    static void Main()
    {
        Console.Title = "Input";                                   //! Not needed on an iPhone
        Console.ForegroundColor = ConsoleColor.Green;              //! no colors
        Console.Write("Name? ");
        string name = Console.ReadLine();                          //= CS.inputLine()
        Console.ResetColor();
        Print("Hello " + name);
        int n;
        Console.Write("Number? ");
        while (!int.TryParse(Console.ReadLine(), out n)) Console.Write("Not a number. Again? ");
        Print((n * 2).ToString());
        string line;
        while ((line = Console.ReadLine()) != null && line != "stop") Print(line.ToUpper());
    }
}
