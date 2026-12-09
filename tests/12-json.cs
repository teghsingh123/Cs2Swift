// JSON.
using System;
using System.Collections.Generic;
using System.Text.Json;
using System.Text.Json.Serialization;

class Address { public string City { get; set; } public int? Number { get; set; } }
enum Level { Low, High }
class Person                                                       //= class Person: Codable
{
    public int Age { get; set; }
    public Address Home { get; set; }
    public string Name { get; set; }
    [JsonPropertyName("tag_list")] public List<string> Tags { get; set; } = new List<string>();
    public Level Z { get; set; }
    [JsonIgnore] public string Secret { get; set; } = "s";
}

class Program
{
    static void Main()
    {
        var p = new Person { Name = "Ann \"A\"", Age = 30, Home = new Address { City = "Oslo" }, Z = Level.High };
        p.Tags.Add("x");
        string json = JsonSerializer.Serialize(p.Home);            //! alphabetical order
        Console.WriteLine(json);
        string whole = JsonSerializer.Serialize(p);
        var back = JsonSerializer.Deserialize<Person>(whole);      //= Person.self
        Console.WriteLine(back.Name + " " + back.Age + " " + back.Home.City + " " + (back.Home.Number == null) + " " + back.Tags[0] + " " + back.Z + " " + back.Secret);
        var list = JsonSerializer.Deserialize<List<int>>("[1, 2, 3]");
        Console.WriteLine(list.Count + " " + JsonSerializer.Serialize(new[] { 1.5, 2 }) + JsonSerializer.Serialize("a/b") + JsonSerializer.Serialize(new Dictionary<string, int> { { "k", 1 } }));
        var options = new JsonSerializerOptions { PropertyNameCaseInsensitive = true };
        Console.WriteLine(JsonSerializer.Deserialize<Address>("{\"city\": \"Rome\", \"number\": 5, \"more\": true}", options).City);
        Console.WriteLine(JsonSerializer.Serialize(new { a = 1, b = "two", c = new[] { 1, 2 } }));
        using (var doc = JsonDocument.Parse("{\"items\": [{\"id\": 1, \"n\": \"a\"}, {\"id\": 2, \"n\": null}], \"ok\": true, \"x\": 1.5}"))
        {
            JsonElement root = doc.RootElement;
            foreach (JsonElement i in root.GetProperty("items").EnumerateArray()) Console.Write(i.GetProperty("id").GetInt32() + ":" + (i.GetProperty("n").GetString() ?? "null") + " ");
            Console.WriteLine(root.GetProperty("ok").GetBoolean() + " " + root.GetProperty("x").GetDouble() + " " + root.GetProperty("items").GetArrayLength() + " " + root.TryGetProperty("none", out _));
            if (root.TryGetProperty("x", out JsonElement x)) Console.WriteLine(x.ValueKind);
        }
        try { JsonSerializer.Deserialize<Person>("{oops"); } catch (JsonException) { Console.WriteLine("bad json"); }
    }
}
