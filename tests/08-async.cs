// async, await, tasks, threads and cancelling.
using System;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static async Task<int> Slow(int n)                             //= func slow(_ n: Int) async throws -> Int
    {
        await Task.Delay(20);                                      //! milliseconds
        return n * 2;
    }
    static async Task Say(string s) { await Task.Delay(1); Console.WriteLine(s); }
    static Task<string> Quick() { return Task.FromResult("quick"); }
    static async Task Fail() { await Task.Delay(1); throw new InvalidOperationException("failed later"); }

    static async Task Main()                                       //= func main() async throws
    {
        int a = await Slow(1);                                     //= try await Program.slow(1)
        Console.WriteLine(a + await Slow(2));
        await Say("said");
        Console.WriteLine(await Quick());
        Task<int> started = Slow(10);                              //= Task<Int, Error> { try await
        Console.WriteLine("meanwhile");
        Console.WriteLine(await started);
        int[] all = await Task.WhenAll(Slow(1), Slow(2), Slow(3));
        Console.WriteLine(string.Join(",", all));
        var tasks = new List<Task<int>>();
        for (int i = 0; i < 3; i++) tasks.Add(Slow(i));
        int sum = 0;
        foreach (var t in tasks) sum += await t;
        Console.WriteLine(sum);
        int counted = await Task.Run(() => { int x = 0; for (int i = 0; i < 1000; i++) x += i; return x; });
        Console.WriteLine(counted);
        try { await Fail(); } catch (InvalidOperationException e) { Console.WriteLine(e.Message); }
        finally { Console.WriteLine("finally"); }
        Func<int, Task<int>> later = async x => { await Task.Delay(1); return x + 1; };
        Console.WriteLine(await later(5));
        var stop = new CancellationTokenSource();
        stop.Cancel();
        try { await Task.Delay(5000, stop.Token); Console.WriteLine("not stopped"); }
        catch (OperationCanceledException) { Console.WriteLine("stopped " + stop.IsCancellationRequested); }
        Thread.Sleep(5);                                           //! seconds
        Console.WriteLine("end");
    }
}
