// no output
// Starts a browser with remote debugging, finds a request through the DevTools protocol, and saves a stream with yt-dlp or ffmpeg.
// On an iPhone the browser is a hidden WebKit view and the downloads are done in the app. Compiled only: it needs the network.
using System;
using System.Diagnostics;
using System.IO;
using System.Net;
using System.Net.WebSockets;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static ClientWebSocket socket = new ClientWebSocket();
    static int nextId = 0;

    static void Send(string method, string parameters = "{}")
    {
        nextId++;
        string json = "{\"id\":" + nextId + ",\"method\":\"" + method + "\",\"params\":" + parameters + "}";
        byte[] bytes = Encoding.UTF8.GetBytes(json);
        socket.SendAsync(new ArraySegment<byte>(bytes), WebSocketMessageType.Text, true, CancellationToken.None).Wait();
    }

    static string Receive(int waitMs)
    {
        var buffer = new byte[65536];
        var message = new MemoryStream();
        while (true)
        {
            Task<WebSocketReceiveResult> pending = socket.ReceiveAsync(new ArraySegment<byte>(buffer), CancellationToken.None);
            if (!pending.Wait(waitMs)) return null;
            WebSocketReceiveResult result = pending.Result;
            if (result.MessageType == WebSocketMessageType.Close) throw new Exception("The browser was closed.");
            message.Write(buffer, 0, result.Count);
            if (result.EndOfMessage) return Encoding.UTF8.GetString(message.ToArray());
        }
    }

    static string Browser()
    {
        string[] places = {
            Environment.GetEnvironmentVariable("ProgramFiles") + @"\Google\Chrome\Application\chrome.exe",
            Environment.GetEnvironmentVariable("ProgramFiles(x86)") + @"\Microsoft\Edge\Application\msedge.exe"
        };
        foreach (string p in places) if (File.Exists(p)) return p;
        throw new Exception("Could not find Chrome or Edge.");
    }

    static string FindRequest(string page, string pattern)
    {
        string profile = Path.Combine(Path.GetTempPath(), "devtools-" + Guid.NewGuid().ToString("N"));
        var info = new ProcessStartInfo(Browser(), "--remote-debugging-port=0 --user-data-dir=\"" + profile + "\" --headless=new about:blank");
        Process browser = Process.Start(info);
        try
        {
            string port = null;
            for (int i = 0; i < 50 && port == null; i++)
            {
                Thread.Sleep(100);
                string file = Path.Combine(profile, "DevToolsActivePort");
                if (File.Exists(file)) port = File.ReadAllLines(file)[0];
            }
            if (port == null) throw new Exception("The browser did not start.");
            var request = (HttpWebRequest)WebRequest.Create("http://127.0.0.1:" + port + "/json/list");
            string list;
            using (var answer = request.GetResponse())
            using (var reader = new StreamReader(answer.GetResponseStream())) list = reader.ReadToEnd();
            Match m = Regex.Match(list, "\"webSocketDebuggerUrl\"\\s*:\\s*\"([^\"]+)\"");
            socket.ConnectAsync(new Uri(m.Groups[1].Value), CancellationToken.None).Wait(10000);
            Send("Network.enable");
            Send("Page.enable");
            Send("Page.navigate", "{\"url\":\"" + page + "\"}");
            DateTime deadline = DateTime.Now.AddSeconds(30);
            while (DateTime.Now < deadline)
            {
                string msg = Receive(250);
                if (msg == null) continue;
                Match found = Regex.Match(msg, "\"url\"\\s*:\\s*\"(" + pattern + "[^\"]*)\"");
                if (msg.Contains("Network.requestWillBeSent") && found.Success) return found.Groups[1].Value;
                if (msg.Contains("Page.loadEventFired")) Send("Runtime.evaluate", "{\"expression\":\"document.title\",\"returnByValue\":true}");
            }
            return null;
        }
        finally
        {
            socket.Dispose();
            browser.Kill();
        }
    }

    static int Save(string tool, string args)
    {
        var info = new ProcessStartInfo(tool, args);
        info.UseShellExecute = false;
        info.RedirectStandardOutput = true;
        info.RedirectStandardError = true;
        Process p = Process.Start(info);
        while (!p.StandardOutput.EndOfStream)
        {
            string line = p.StandardOutput.ReadLine();
            Match m = Regex.Match(line, @"\[download\]\s+(\d+(?:\.\d+)?)%");
            if (m.Success) Console.WriteLine("Progress: " + m.Groups[1].Value + "%");
        }
        p.WaitForExit();
        return p.ExitCode;
    }

    static void Main(string[] args)
    {
        string stream = FindRequest("https://example.com/", @"https://[^/]+/.*\.m3u8");
        Console.WriteLine("Stream: " + (stream ?? "none"));
        if (stream == null) return;
        int code = Save("yt-dlp", "--newline -N 8 -o video.mp4 -- " + stream);
        if (code != 0) code = Save("ffmpeg", "-y -i " + stream + " -c copy video.mp4");
        Console.WriteLine("Saved: " + (code == 0));
    }
}
