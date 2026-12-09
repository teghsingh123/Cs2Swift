// Low-level Windows parts with a stand-in on the phone: bcrypt.dll AES-GCM, pinned memory,
// dictionaries that ignore capitals, WebSockets and ArraySegment.
using System;
using System.Collections.Generic;
using System.Net.WebSockets;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using System.Threading.Tasks;

static class Gcm
{
    [StructLayout(LayoutKind.Sequential)]
    struct AuthInfo
    {
        public int cbSize, dwInfoVersion;
        public IntPtr pbNonce; public int cbNonce;
        public IntPtr pbAuthData; public int cbAuthData;
        public IntPtr pbTag; public int cbTag;
        public IntPtr pbMacContext; public int cbMacContext;
        public int cbAAD; public long cbData; public int dwFlags;
    }
    [DllImport("bcrypt.dll", CharSet = CharSet.Unicode)]
    static extern int BCryptOpenAlgorithmProvider(out IntPtr alg, string id, string impl, int flags);      //= CSBCrypt.openAlgorithm(&alg, id)
    [DllImport("bcrypt.dll", CharSet = CharSet.Unicode)]
    static extern int BCryptSetProperty(IntPtr obj, string name, string value, int size, int flags);
    [DllImport("bcrypt.dll")]
    static extern int BCryptGenerateSymmetricKey(IntPtr alg, out IntPtr key, IntPtr obj, int objLen, byte[] secret, int secretLen, int flags);
    [DllImport("bcrypt.dll")]
    static extern int BCryptDecrypt(IntPtr key, byte[] input, int inputLen, ref AuthInfo info, IntPtr iv, int ivLen, byte[] output, int outputLen, out int written, int flags);   //= _ output: inout [UInt8]
    [DllImport("bcrypt.dll")]
    static extern int BCryptDestroyKey(IntPtr key);
    [DllImport("bcrypt.dll")]
    static extern int BCryptCloseAlgorithmProvider(IntPtr alg, int flags);

    static void Check(int status)
    {
        if (status == unchecked((int)0xC000A002)) throw new Exception("Wrong key, or the message was changed.");
        if (status != 0) throw new Exception("Crypto error " + status);
    }

    public static byte[] Decrypt(byte[] secret, byte[] nonce, byte[] cipher, byte[] tag)
    {
        IntPtr alg = IntPtr.Zero, key = IntPtr.Zero;
        GCHandle n = GCHandle.Alloc(nonce, GCHandleType.Pinned);                //= CSPin(nonce, 3)
        GCHandle t = GCHandle.Alloc(tag, GCHandleType.Pinned);
        try
        {
            Check(BCryptOpenAlgorithmProvider(out alg, "AES", null, 0));
            string mode = "ChainingModeGCM";
            Check(BCryptSetProperty(alg, "ChainingMode", mode, (mode.Length + 1) * 2, 0));
            Check(BCryptGenerateSymmetricKey(alg, out key, IntPtr.Zero, 0, secret, secret.Length, 0));
            AuthInfo info = new AuthInfo();
            info.cbSize = Marshal.SizeOf(typeof(AuthInfo));
            info.dwInfoVersion = 1;
            info.pbNonce = n.AddrOfPinnedObject(); info.cbNonce = nonce.Length;
            info.pbTag = t.AddrOfPinnedObject(); info.cbTag = tag.Length;
            byte[] plain = new byte[cipher.Length];
            int written;
            Check(BCryptDecrypt(key, cipher, cipher.Length, ref info, IntPtr.Zero, 0, plain, plain.Length, out written, 0));
            return plain;
        }
        finally
        {
            if (key != IntPtr.Zero) BCryptDestroyKey(key);
            if (alg != IntPtr.Zero) BCryptCloseAlgorithmProvider(alg, 0);
            n.Free(); t.Free();
        }
    }
}

class Program
{
    // Only compiled: it needs a server to talk to.
    static async Task<string> Echo(Uri address, string text)
    {
        var socket = new ClientWebSocket();
        await socket.ConnectAsync(address, CancellationToken.None);       //= try await socket.connect(address)
        byte[] bytes = Encoding.UTF8.GetBytes(text);
        await socket.SendAsync(new ArraySegment<byte>(bytes), WebSocketMessageType.Text, true, CancellationToken.None);
        byte[] buffer = new byte[1024];
        var segment = new ArraySegment<byte>(buffer);                   //= set: { v in buffer = v }
        WebSocketReceiveResult got = await socket.ReceiveAsync(segment, CancellationToken.None);
        string answer = got.MessageType == WebSocketMessageType.Close ? "" : Encoding.UTF8.GetString(buffer, 0, got.Count);
        if (socket.State == WebSocketState.Open) await socket.CloseAsync(WebSocketCloseStatus.NormalClosure, "done", CancellationToken.None);
        socket.Dispose();
        return answer;
    }

    static void Main()
    {
        var ages = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);
        ages["Anna"] = 30;
        ages["ANNA"] = 31;                                                  //= ages[CS.str("ANNA").lowercased()] = 31
        ages.Add("Ben", 40);
        Console.WriteLine("Ages: " + ages.Count + " " + ages["anna"] + " " + ages.ContainsKey("BEN"));
        int age;
        Console.WriteLine("Found: " + ages.TryGetValue("bEn", out age) + " " + age);
        var tags = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        tags.Add("Drama");
        tags.Add("DRAMA");
        Console.WriteLine("Tags: " + tags.Count + " " + tags.Contains("drama"));
        var exact = new Dictionary<string, int>(StringComparer.Ordinal);
        exact["A"] = 1;
        exact["a"] = 2;
        Console.WriteLine("Exact: " + exact.Count);

        byte[] key = new byte[32];
        for (int i = 0; i < 32; i++) key[i] = (byte)(i * 7 + 1);
        byte[] nonce = new byte[12];
        for (int i = 0; i < 12; i++) nonce[i] = (byte)(200 - i);
        byte[] cipher = Convert.FromBase64String("qsrzc+KWImddJKup");
        byte[] tag = Convert.FromBase64String("STiM0dkndTDQvWgPhOeexQ==");
        Console.WriteLine("Decrypted: " + Encoding.UTF8.GetString(Gcm.Decrypt(key, nonce, cipher, tag)));
        tag[0] ^= 1;
        try { Gcm.Decrypt(key, nonce, cipher, tag); }
        catch (Exception e) { Console.WriteLine("Changed: " + e.Message); }

        byte[] buffer = new byte[8];
        var part = new ArraySegment<byte>(buffer, 2, 4);
        Console.WriteLine("Segment: " + part.Offset + " " + part.Count);
        Console.WriteLine("Socket: " + new ClientWebSocket().State);
    }
}
