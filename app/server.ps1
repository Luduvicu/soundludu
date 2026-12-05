# SoundLudu - servidor local + atalhos globais + atualizacoes
param([switch]$NoOpen)
$ErrorActionPreference = 'Stop'
$dir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$port = 47821
$url  = "http://localhost:$port/"
$log  = Join-Path $dir 'log.txt'
$updateBase = 'https://raw.githubusercontent.com/Luduvicu/soundludu/main/app/'

function Show-Error($msg) {
  try { Add-Content -Path $log -Value ("[{0}] {1}" -f (Get-Date), $msg) } catch {}
  try {
    Add-Type -AssemblyName System.Windows.Forms
    [System.Windows.Forms.MessageBox]::Show($msg, 'SoundLudu', 'OK', 'Error') | Out-Null
  } catch {}
}

function Open-App {
  $prof = Join-Path $dir 'perfil-navegador'
  $candidates = @(
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
  )
  $exe = $candidates | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
  if ($exe) {
    $flags = @(
      "--app=$url",
      "--user-data-dir=`"$prof`"",
      '--no-first-run', '--no-default-browser-check',
      '--window-size=1280,820',
      '--autoplay-policy=no-user-gesture-required',
      '--disable-background-timer-throttling',
      '--disable-renderer-backgrounding',
      '--disable-backgrounding-occluded-windows'
    )
    Start-Process -FilePath $exe -ArgumentList $flags | Out-Null
  } else {
    Start-Process $url | Out-Null
  }
}

# Ja esta rodando? So abre a janela.
try {
  $r = Invoke-WebRequest -Uri ($url + 'api/ping') -UseBasicParsing -TimeoutSec 1
  if ($r.Content -eq 'ok') { if (-not $NoOpen) { Open-App }; exit 0 }
} catch {}

$code = @'
using System;
using System.IO;
using System.Net;
using System.Text;
using System.Threading;
using System.Collections.Generic;
using System.Collections.Concurrent;
using System.Runtime.InteropServices;
using System.Diagnostics;
using System.Security.Cryptography;

namespace SoundLuduTeste {
  public static class Host {
    [StructLayout(LayoutKind.Sequential)]
    struct MSG { public IntPtr hwnd; public uint message; public IntPtr wParam; public IntPtr lParam; public uint time; public int x; public int y; }
    [DllImport("user32.dll")] static extern bool RegisterHotKey(IntPtr hWnd, int id, uint mods, uint vk);
    [DllImport("user32.dll")] static extern bool UnregisterHotKey(IntPtr hWnd, int id);
    [DllImport("user32.dll")] static extern int GetMessage(out MSG m, IntPtr hWnd, uint min, uint max);
    [DllImport("user32.dll")] static extern bool PeekMessage(out MSG m, IntPtr hWnd, uint min, uint max, uint remove);
    [DllImport("user32.dll")] static extern bool PostThreadMessage(uint tid, uint msg, IntPtr w, IntPtr l);
    [DllImport("kernel32.dll")] static extern uint GetCurrentThreadId();

    const uint WM_HOTKEY = 0x0312, WM_APPLY = 0x8001, MOD_NOREPEAT = 0x4000;
    static uint hotTid;
    static readonly ManualResetEvent hotReady = new ManualResetEvent(false);
    static readonly AutoResetEvent applied = new AutoResetEvent(false);
    static readonly object bindLock = new object();
    static string[] pending = new string[0];
    static string[] active = new string[0];
    static string okList = "";
    static readonly BlockingCollection<string> events = new BlockingCollection<string>();
    static long lastSeen = DateTime.UtcNow.Ticks;
    static HttpListener listener;
    static string root, origin, updBase;
    static readonly object updLock = new object();
    static readonly string[] allowed = { "index.html", "server.ps1", "icon.ico", "iniciar.vbs" };

    public static bool Start(string rootDir, int port, string updateBase) {
      try { ServicePointManager.SecurityProtocol |= SecurityProtocolType.Tls12; } catch { }
      updBase = updateBase;
      root = Path.GetFullPath(rootDir);
      origin = "http://localhost:" + port;
      listener = new HttpListener();
      listener.Prefixes.Add(origin + "/");
      try { listener.Start(); } catch { return false; }
      var t = new Thread(HotLoop); t.IsBackground = true; t.Start();
      hotReady.WaitOne(3000);
      return true;
    }

    public static void Serve(int idleExitSeconds) {
      var w = new Thread(() => {
        while (true) {
          Thread.Sleep(2000);
          long idle = (DateTime.UtcNow.Ticks - Interlocked.Read(ref lastSeen)) / TimeSpan.TicksPerSecond;
          if (idle > idleExitSeconds) { Environment.Exit(0); }
        }
      });
      w.IsBackground = true; w.Start();
      while (true) {
        HttpListenerContext ctx;
        try { ctx = listener.GetContext(); } catch { continue; }
        ThreadPool.QueueUserWorkItem(_ => Handle(ctx));
      }
    }

    static void HotLoop() {
      MSG m;
      PeekMessage(out m, IntPtr.Zero, 0, 0, 0);
      hotTid = GetCurrentThreadId();
      hotReady.Set();
      while (GetMessage(out m, IntPtr.Zero, 0, 0) > 0) {
        if (m.message == WM_HOTKEY) {
          int id = m.wParam.ToInt32();
          string[] a = active;
          if (id >= 1 && id <= a.Length) events.Add(a[id - 1]);
        } else if (m.message == WM_APPLY) {
          Apply();
        }
      }
    }

    static void Apply() {
      for (int i = 1; i <= active.Length; i++) UnregisterHotKey(IntPtr.Zero, i);
      var ids = new List<string>(); var ok = new List<string>();
      foreach (var line in pending) {
        var p = line.Trim().Split('|');
        if (p.Length < 3 || p[0].Length == 0) continue;
        uint vk, mods;
        if (!uint.TryParse(p[1], out vk) || !uint.TryParse(p[2], out mods) || vk == 0) continue;
        ids.Add(p[0]);
        if (RegisterHotKey(IntPtr.Zero, ids.Count, (mods & 0xF) | MOD_NOREPEAT, vk)) ok.Add(p[0]);
      }
      active = ids.ToArray();
      okList = string.Join("\n", ok.ToArray());
      applied.Set();
    }

    static byte[] Get(string name) {
      using (var wc = new WebClient()) {
        wc.Headers["User-Agent"] = "SoundLudu";
        return wc.DownloadData(updBase + name + "?t=" + DateTime.UtcNow.Ticks);
      }
    }

    static string Sha(byte[] b) {
      using (var h = SHA256.Create()) return BitConverter.ToString(h.ComputeHash(b)).Replace("-", "").ToLowerInvariant();
    }

    static string ApplyUpdate() {
      lock (updLock) {
        string man = Encoding.UTF8.GetString(Get("manifest.txt"));
        string ver = null; var files = new Dictionary<string, byte[]>();
        foreach (var raw in man.Split('\n')) {
          string line = raw.Trim();
          if (line.Length == 0) continue;
          if (line.StartsWith("version ")) { ver = line.Substring(8).Trim(); continue; }
          var p = line.Split(new[] { ' ' }, 2, StringSplitOptions.RemoveEmptyEntries);
          if (p.Length != 2) continue;
          string name = p[1].Trim();
          if (Array.IndexOf(allowed, name) < 0) continue;
          byte[] data = Get(name);
          if (Sha(data) != p[0].Trim().ToLowerInvariant()) return "erro: download corrompido (" + name + "), tente de novo";
          files[name] = data;
        }
        if (ver == null || !files.ContainsKey("index.html") || !files.ContainsKey("server.ps1")) return "erro: manifesto invalido";
        foreach (var kv in files) {
          string dst = Path.Combine(root, kv.Key);
          if (File.Exists(dst)) File.Copy(dst, dst + ".bak", true);
          File.WriteAllBytes(dst, kv.Value);
        }
        File.WriteAllText(Path.Combine(root, "version.txt"), ver);
        return "ok";
      }
    }

    static void Restart() {
      string ps = Path.Combine(root, "server.ps1").Replace("'", "''");
      var psi = new ProcessStartInfo("powershell.exe",
        "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command \"Start-Sleep -Milliseconds 1500; & '" + ps + "' -NoOpen\"");
      psi.UseShellExecute = false; psi.CreateNoWindow = true;
      Process.Start(psi);
      var t = new Thread(() => { Thread.Sleep(400); Environment.Exit(0); });
      t.Start();
    }

    static void Send(HttpListenerResponse res, string type, string text) {
      byte[] b = Encoding.UTF8.GetBytes(text);
      res.ContentType = type;
      res.AddHeader("Cache-Control", "no-store");
      res.ContentLength64 = b.Length;
      res.OutputStream.Write(b, 0, b.Length);
      res.Close();
    }

    static void Handle(HttpListenerContext ctx) {
      Interlocked.Exchange(ref lastSeen, DateTime.UtcNow.Ticks);
      var req = ctx.Request; var res = ctx.Response;
      try {
        string path = req.Url.AbsolutePath;
        if (path.StartsWith("/api/")) {
          string o = req.Headers["Origin"];
          if (o != null && o != origin) { res.StatusCode = 403; res.Close(); return; }
          if (path == "/api/ping") { Send(res, "text/plain", "ok"); return; }
          if (path == "/api/binds" && req.HttpMethod == "POST") {
            string body;
            using (var r = new StreamReader(req.InputStream, Encoding.UTF8)) body = r.ReadToEnd();
            string result;
            lock (bindLock) {
              pending = body.Split(new[] { '\n' }, StringSplitOptions.RemoveEmptyEntries);
              string ignored; while (events.TryTake(out ignored)) { }
              applied.Reset();
              PostThreadMessage(hotTid, WM_APPLY, IntPtr.Zero, IntPtr.Zero);
              applied.WaitOne(3000);
              result = okList;
            }
            Send(res, "text/plain", result); return;
          }
          if (path == "/api/update/check") {
            string txt;
            try { txt = Encoding.UTF8.GetString(Get("version.json")); }
            catch (Exception e) { res.StatusCode = 502; Send(res, "text/plain", e.Message); return; }
            Send(res, "application/json; charset=utf-8", txt); return;
          }
          if (path == "/api/update/apply" && req.HttpMethod == "POST") {
            string r;
            try { r = ApplyUpdate(); } catch (Exception e) { r = "erro: " + e.Message; }
            Send(res, "text/plain; charset=utf-8", r);
            if (r == "ok") Restart();
            return;
          }
          if (path == "/api/poll") {
            var items = new List<string>(); string id;
            if (events.TryTake(out id, 10000)) { items.Add(id); while (events.TryTake(out id)) items.Add(id); }
            Interlocked.Exchange(ref lastSeen, DateTime.UtcNow.Ticks);
            Send(res, "text/plain", string.Join("\n", items.ToArray())); return;
          }
          res.StatusCode = 404; res.Close(); return;
        }
        string rel = path == "/" ? "index.html" : Uri.UnescapeDataString(path.TrimStart('/'));
        string full = Path.GetFullPath(Path.Combine(root, rel));
        if (!full.StartsWith(root, StringComparison.OrdinalIgnoreCase) || !File.Exists(full)) { res.StatusCode = 404; res.Close(); return; }
        string type = full.EndsWith(".html", StringComparison.OrdinalIgnoreCase) ? "text/html; charset=utf-8" : "application/octet-stream";
        byte[] data = File.ReadAllBytes(full);
        res.ContentType = type;
        res.AddHeader("Cache-Control", "no-store");
        res.ContentLength64 = data.Length;
        res.OutputStream.Write(data, 0, data.Length);
        res.Close();
      } catch {
        try { res.Abort(); } catch { }
      }
    }
  }
}
'@

try {
  Add-Type -TypeDefinition $code -Language CSharp
} catch {
  Show-Error ("Nao consegui iniciar o SoundLudu (erro ao preparar os atalhos).`n`n" + $_.Exception.Message)
  exit 1
}

if (-not [SoundLuduTeste.Host]::Start($dir, $port, $updateBase)) {
  Show-Error "A porta $port ja esta em uso por outro programa. Feche-o e tente de novo."
  exit 1
}

if (-not $NoOpen) { Open-App }
# Fecha sozinho ~60s depois que a janela do app for fechada.
[SoundLuduTeste.Host]::Serve(60)
