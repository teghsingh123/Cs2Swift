// C# declarations of libraries that are not part of .NET, so that code using them can be understood.
// Only what the database has entries for. Add your own library here, and its mappings in custom.txt.
namespace Newtonsoft.Json
{
    public enum Formatting { None, Indented }
    public static class JsonConvert
    {
        public static string SerializeObject(object value) { return null; }
        public static string SerializeObject(object value, Formatting formatting) { return null; }
        public static T DeserializeObject<T>(string value) { return default(T); }
    }
    public class JsonPropertyAttribute : System.Attribute { public JsonPropertyAttribute(string name) { } }
    public class JsonIgnoreAttribute : System.Attribute { }
}
namespace Newtonsoft.Json.Linq
{
    public class JToken { public JToken this[object key] { get { return null; } } public static JToken Parse(string s) { return null; } public T Value<T>(object key) { return default(T); } }
    public class JObject : JToken { public static new JObject Parse(string s) { return null; } }
    public class JArray : JToken { public static new JArray Parse(string s) { return null; } }
}
namespace System.Web.Script.Serialization
{
    public class JavaScriptSerializer
    {
        public int MaxJsonLength { get; set; }
        public string Serialize(object o) { return null; }
        public T Deserialize<T>(string s) { return default(T); }
        public object DeserializeObject(string s) { return null; }
    }
}
