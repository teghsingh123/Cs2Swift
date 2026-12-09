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
namespace System.Management
{
    public enum CimType { None, SInt8, UInt8, SInt16, UInt16, SInt32, UInt32, SInt64, UInt64, Real32, Real64, Boolean, String, DateTime, Reference, Char16, Object }
    public class PropertyData { public string Name { get { return null; } } public object Value { get { return null; } } public CimType Type { get { return CimType.None; } } }
    public class PropertyDataCollection : System.Collections.Generic.IEnumerable<PropertyData> { public System.Collections.Generic.IEnumerator<PropertyData> GetEnumerator() { return null; } System.Collections.IEnumerator System.Collections.IEnumerable.GetEnumerator() { return null; } }
    public class ManagementPath { public string ClassName { get { return null; } } public string Path { get { return null; } } }
    public class ManagementBaseObject : System.IDisposable { public PropertyDataCollection Properties { get { return null; } } public object this[string name] { get { return null; } } public ManagementPath ClassPath { get { return null; } } public void Dispose() { } }
    public class ManagementObject : ManagementBaseObject { public ManagementPath Path { get { return null; } } }
    public class ManagementObjectCollection : System.Collections.Generic.IEnumerable<ManagementObject> { public System.Collections.Generic.IEnumerator<ManagementObject> GetEnumerator() { return null; } System.Collections.IEnumerator System.Collections.IEnumerable.GetEnumerator() { return null; } }
    public class ManagementObjectSearcher : System.IDisposable
    {
        public ManagementObjectSearcher(string query) { }
        public ManagementObjectSearcher(string scope, string query) { }
        public ManagementObjectCollection Get() { return null; }
        public void Dispose() { }
    }
    public static class ManagementDateTimeConverter { public static System.DateTime ToDateTime(string dmtf) { return default(System.DateTime); } public static System.TimeSpan ToTimeSpan(string dmtf) { return default(System.TimeSpan); } }
}
