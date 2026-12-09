// A small program like people write them: a library with loans, reports and saving.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.Json;

namespace Library
{
    public enum Status { Available, Loaned, Lost }

    public class Book
    {
        public string Isbn { get; set; }
        public string Title { get; set; }
        public string Author { get; set; }
        public Status Status { get; set; }
        public List<string> History { get; set; } = new List<string>();
        public override string ToString() => $"{Title} by {Author} [{Status}]";
    }

    public class LibraryException : Exception { public LibraryException(string m) : base(m) { } }

    public interface IStore { void Save(IEnumerable<Book> books); List<Book> Load(); }

    public class FileStore : IStore
    {
        private readonly string _path;
        public FileStore(string path) { _path = path; }
        public void Save(IEnumerable<Book> books) { File.WriteAllText(_path, JsonSerializer.Serialize(books.ToList())); }
        public List<Book> Load() { return File.Exists(_path) ? JsonSerializer.Deserialize<List<Book>>(File.ReadAllText(_path)) : new List<Book>(); }
    }

    public class Catalog
    {
        private readonly Dictionary<string, Book> _books = new Dictionary<string, Book>();
        private readonly IStore _store;
        public event EventHandler<string> Logged;
        public Catalog(IStore store) { _store = store; foreach (var b in store.Load()) _books[b.Isbn] = b; }
        public int Count => _books.Count;

        public void Add(Book book)
        {
            if (book == null) throw new ArgumentNullException(nameof(book));
            if (_books.ContainsKey(book.Isbn)) throw new LibraryException("Already there: " + book.Isbn);
            _books[book.Isbn] = book;
            Log("added " + book.Title);
        }

        public Book Find(string isbn)
        {
            Book b;
            return _books.TryGetValue(isbn, out b) ? b : null;
        }

        public void Loan(string isbn, string who)
        {
            var book = Find(isbn);
            if (book == null) throw new LibraryException("No such book: " + isbn);
            if (book.Status != Status.Available) throw new LibraryException(book.Title + " is " + book.Status.ToString().ToLower());
            book.Status = Status.Loaned;
            book.History.Add(who);
            Log(who + " took " + book.Title);
        }

        public string Report()
        {
            var sb = new StringBuilder();
            foreach (var g in _books.Values.GroupBy(b => b.Author).OrderBy(g => g.Key))
            {
                sb.Append(g.Key).Append(": ");
                sb.Append(string.Join("; ", g.OrderBy(b => b.Title).Select(b => b.ToString())));
                sb.Append('\n');
            }
            return sb.ToString();
        }

        public void Save() { _store.Save(_books.Values.OrderBy(b => b.Isbn)); }
        private void Log(string text) { Logged?.Invoke(this, text); }
    }

    internal static class Program
    {
        private static int Main(string[] args)
        {
            string path = Path.Combine(Path.GetTempPath(), "cs2swift-" + Guid.NewGuid().ToString("N") + ".json");
            var catalog = new Catalog(new FileStore(path));
            var log = new List<string>();
            catalog.Logged += (s, text) => log.Add(text);
            catalog.Add(new Book { Isbn = "1", Title = "Dune", Author = "Herbert" });
            catalog.Add(new Book { Isbn = "2", Title = "Emma", Author = "Austen" });
            catalog.Add(new Book { Isbn = "3", Title = "Children of Dune", Author = "Herbert", Status = Status.Lost });
            foreach (string isbn in new[] { "1", "1", "3", "9" })
            {
                try { catalog.Loan(isbn, "Ann"); }
                catch (LibraryException ex) { Console.WriteLine("! " + ex.Message); }
            }
            Console.Write(catalog.Report());
            catalog.Save();
            var again = new Catalog(new FileStore(path));
            Console.WriteLine(again.Count + " " + again.Find("1") + " " + again.Find("1").History[0] + " " + (again.Find("x") == null));
            Console.WriteLine(string.Join(" | ", log));
            File.Delete(path);
            return log.Count == 4 ? 0 : 1;
        }
    }
}
