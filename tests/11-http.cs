// HTTP. Not run by the tests, because that would need a server; only converted and compiled.
// no output
using System;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Threading.Tasks;

class Api
{
    static readonly HttpClient http = new HttpClient { Timeout = TimeSpan.FromSeconds(10) };   //! is in seconds
    public static async Task<string> Get(string url) { return await http.GetStringAsync(url); }   //= try await Api.http.getString(url)
    public static async Task<int> Post(string url, string json)
    {
        http.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", "example");
        var body = new StringContent(json, Encoding.UTF8, "application/json");   //= HttpContent(json, type: "application/json")
        HttpResponseMessage answer = await http.PostAsync(url, body);
        if (!answer.IsSuccessStatusCode) Console.WriteLine("failed: " + (int)answer.StatusCode + " " + answer.ReasonPhrase);
        answer.EnsureSuccessStatusCode();
        string text = await answer.Content.ReadAsStringAsync();
        return text.Length;
    }
    public static async Task Send()
    {
        using (var client = new HttpClient())
        using (var ask = new HttpRequestMessage(HttpMethod.Put, "https://example.com/a?q=" + Uri.EscapeDataString("a b")))
        {
            ask.Headers.Add("X-Test", "1");
            client.Timeout = TimeSpan.FromMilliseconds(2500);
            using (var r = await client.SendAsync(ask)) Console.WriteLine(r.StatusCode == System.Net.HttpStatusCode.NotFound);
        }
    }
    static async Task Main()
    {
        try { Console.WriteLine(await Get("https://example.com")); }
        catch (HttpRequestException e) { Console.WriteLine("no answer: " + e.Message); }
        catch (TaskCanceledException) { Console.WriteLine("too slow"); }
    }
}
