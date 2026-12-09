// Arrays, List, Dictionary, HashSet, Queue and Stack.
using System;
using System.Collections.Generic;

class Item { public string Name; public int Count; public Item(string n, int c) { Name = n; Count = c; } }

class Program
{
    static void Fill(List<int> list) { list.Add(99); }             //= inout [Int]
    static List<string> Names(Dictionary<string, int> d) { var r = new List<string>(d.Keys); r.Sort(); return r; }   //! another order

    static void Main()
    {
        var list = new List<int> { 5, 3, 8 };                      //= var list: [Int] = [5, 3, 8]
        list.Add(1);                                               //= list.append(1)
        list.AddRange(new[] { 7, 7 });
        list.Insert(0, 10);
        list.Remove(7);
        list.RemoveAt(1);
        Console.WriteLine(string.Join(",", list) + " " + list.Count + " " + list[0] + " " + list.Contains(8) + " " + list.IndexOf(8) + " " + list.IndexOf(100));
        list.Sort();
        Console.WriteLine(string.Join(",", list));
        list.Sort((a, b) => b.CompareTo(a));
        Console.WriteLine(string.Join(",", list));
        list.Reverse();
        Fill(list);                                                //= fill(&list)
        Console.WriteLine(string.Join(",", list) + " " + list.Find(x => x > 5) + " " + list.Exists(x => x == 3) + " " + list.FindIndex(x => x == 99) + " " + list.RemoveAll(x => x > 8) + " " + list.Count);
        list[0] = -1;
        list.ForEach(x => Console.Write(x + ";"));
        Console.WriteLine(list.GetRange(1, 2).Count + " " + list.ToArray().Length);

        var d = new Dictionary<string, int> { { "one", 1 }, { "two", 2 } };   //= ["one": 1, "two": 2]
        d["three"] = 3;
        d.Add("four", 4);
        d["one"] += 10;
        Console.WriteLine(d.Count + " " + d["one"] + " " + d.ContainsKey("two") + " " + d.ContainsKey("x"));   //! If the key is missing
        if (d.TryGetValue("two", out int two)) Console.WriteLine("two=" + two);
        Console.WriteLine(d.TryGetValue("none", out int none) + " " + none);
        d["two"]++;
        d["two"]--;
        d.Remove("two");
        foreach (string k in Names(d)) Console.Write(k + "=" + d[k] + " ");
        int total = 0;
        foreach (var pair in d) total += pair.Value;               //! another order
        Console.WriteLine(total);
        var groups = new Dictionary<char, List<string>>();
        foreach (string w in new[] { "apple", "avocado", "banana" })
        {
            if (!groups.ContainsKey(w[0])) groups[w[0]] = new List<string>();
            groups[w[0]].Add(w);
        }
        Console.WriteLine(groups['a'].Count + " " + groups['b'][0]);
        try { d.Add("one", 5); } catch (ArgumentException) { Console.WriteLine("already there"); }

        var set = new HashSet<string> { "a", "b" };
        Console.WriteLine(set.Add("a") + " " + set.Add("c") + " " + set.Count + " " + set.Contains("b") + " " + set.Remove("z"));
        var q = new Queue<int>();
        q.Enqueue(1); q.Enqueue(2);
        Console.WriteLine(q.Dequeue() + " " + q.Peek() + " " + q.Count);   //! If the queue is empty
        var st = new Stack<string>();
        st.Push("x"); st.Push("y");
        Console.WriteLine(st.Pop() + st.Peek() + st.Count);

        int[] a1 = new int[3];                                     //= [Int](repeating: 0, count: 3)
        a1[1] = 5;
        int[] sorted = { 4, 2, 9 };
        Array.Sort(sorted);
        Console.WriteLine(string.Join(",", a1) + " " + string.Join(",", sorted) + " " + Array.IndexOf(sorted, 9) + " " + a1.Length);
        var items = new List<Item> { new Item("pen", 3), new Item("cup", 1) };
        items[0].Count++;
        items.Sort((x, y) => string.Compare(x.Name, y.Name));
        foreach (var i in items) Console.Write(i.Name + i.Count + " ");
        Console.WriteLine();
        string[] words = new string[2];                            //! In C# they start as null
        words[0] = "w";
        Console.WriteLine(words[0] + words.Length);
    }
}
