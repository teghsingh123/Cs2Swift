// C# that Swift has no form for.
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

class Account
{
    int age;
    public event Action Changed;
    public int Age { get { return age; } set { if (value < 0) throw new ArgumentException("age"); age = value; } }   //x throw in a property setter: Swift cannot pass an error out
    public void Stop(Action a) { Changed += a; Changed -= a; }                //x -=: cannot compare functions
}

class Program
{
    static unsafe void Pointer(int* p) { *p = 1; }                            //x pointer: Pointers
    static void Main()
    {
        dynamic d = 5;                                                        //x dynamic: must know the type
        int i = 0;
    again:
        if (i++ < 3) goto again;                                              //x goto: no goto
        Task<int> t = Task.Run(() => 5);
        Console.WriteLine(t.Result);                                          //x Task.Result: cannot block
        var sorted = new SortedDictionary<string, int>();                     //x SortedDictionary: keeps itself sorted
        try { Console.WriteLine(new[] { 1 }[i]); } catch (IndexOutOfRangeException) { }   //x catch (IndexOutOfRangeException): stops a Swift app
    }
}
