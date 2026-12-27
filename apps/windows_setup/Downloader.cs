using System;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Security.Cryptography;
using System.Threading;

namespace AirMonitor.Setup;

/// <summary>Downloads over HTTPS only, with limits on size and silence.</summary>
internal static class Downloader
{
    private static readonly TimeSpan Silence = TimeSpan.FromSeconds(30);
    private const int Attempts = 3;

    private static readonly HttpClient Http = new(new HttpClientHandler { AllowAutoRedirect = false, UseCookies = false })
    {
        Timeout = Timeout.InfiniteTimeSpan,
    };

    static Downloader() => Http.DefaultRequestHeaders.TryAddWithoutValidation("User-Agent", "AirMonitorSetup");

    /// <summary>
    /// Downloads the app and returns the open file. It stays locked, so what
    /// was checked is what gets unpacked.
    /// </summary>
    public static FileStream Package(string path, Action<long> onBytes, CancellationToken cancel)
    {
        var file = new FileStream(path, FileMode.CreateNew, FileAccess.ReadWrite, FileShare.None);
        try
        {
            Fetch(Setup.Package.Url, file, Setup.Package.Size, onBytes, cancel);
            file.Position = 0;
            using var sha = SHA256.Create();
            var hash = string.Concat(sha.ComputeHash(file).Select(b => b.ToString("x2")));
            if (file.Length != Setup.Package.Size || hash != Setup.Package.Sha256) throw new SetupException(Problem.BadDownload, detail: "SHA-256");
            file.Position = 0;
            return file;
        }
        catch
        {
            file.Dispose();
            throw;
        }
    }

    public static void Fetch(Uri url, FileStream file, long limit, Action<long> onBytes, CancellationToken cancel)
    {
        for (var attempt = 1; ; attempt++)
        {
            try
            {
                file.SetLength(0);
                file.Position = 0;
                Once(url, file, limit, onBytes, cancel);
                file.Flush(flushToDisk: true);
                return;
            }
            catch (OperationCanceledException) when (cancel.IsCancellationRequested)
            {
                throw;
            }
            catch (Exception e) when (e is HttpRequestException or WebException or OperationCanceledException or DownloadBroken)
            {
                if (attempt == Attempts) throw new SetupException(Problem.NoInternet, e, (e.InnerException ?? e).Message);
                if (cancel.WaitHandle.WaitOne(TimeSpan.FromSeconds(attempt * 2))) cancel.ThrowIfCancellationRequested();
            }
        }
    }

    private static void Once(Uri url, FileStream file, long limit, Action<long> onBytes, CancellationToken cancel)
    {
#if DEBUG
        // Lets a debug build install a package that is not published yet.
        if (Environment.GetEnvironmentVariable("AIR_MONITOR_TEST_PACKAGE") is { Length: > 0 } local && url == Setup.Package.Url)
        {
            using var stream = File.OpenRead(local);
            Copy(stream, file, limit, onBytes, () => { cancel.ThrowIfCancellationRequested(); Thread.Sleep(12); }, cancel);
            return;
        }
#endif
        using var quiet = CancellationTokenSource.CreateLinkedTokenSource(cancel);
        using var response = Open(url, quiet);
        using var body = response.Content.ReadAsStreamAsync().GetAwaiter().GetResult();
        // Reading does not always notice the token; closing the stream does.
        using var stop = quiet.Token.Register(response.Dispose);
        try
        {
            var expected = response.Content.Headers.ContentLength;
            Copy(body, file, limit, onBytes, () => quiet.CancelAfter(Silence), quiet.Token);
            if (expected is { } length && length != file.Length) throw new DownloadBroken("Incomplete");
        }
        catch (Exception e) when (e is IOException or ObjectDisposedException or DownloadBroken && !IsLocal(e))
        {
            cancel.ThrowIfCancellationRequested();
            throw new DownloadBroken(e.Message, e);
        }
    }

    /// <summary>A full disk is not a network failure.</summary>
    private static bool IsLocal(Exception e) => (e.HResult & 0xFFFF) is 112 or 39;

    private static void Copy(Stream from, FileStream to, long limit, Action<long> onBytes, Action onStep, CancellationToken cancel)
    {
        var buffer = new byte[81920];
        long total = 0;
        while (true)
        {
            onStep();
            var read = from.ReadAsync(buffer, 0, buffer.Length, cancel).GetAwaiter().GetResult();
            if (read == 0) return;
            total += read;
            if (total > limit) throw new SetupException(Problem.BadDownload, detail: "Size");
            to.Write(buffer, 0, read);
            onBytes(total);
        }
    }

    private static HttpResponseMessage Open(Uri url, CancellationTokenSource quiet)
    {
        for (var hop = 0; hop < 6; hop++)
        {
            if (url.Scheme != Uri.UriSchemeHttps) throw new SetupException(Problem.BadDownload, detail: "HTTPS");
            quiet.CancelAfter(Silence);
            var response = Http.GetAsync(url, HttpCompletionOption.ResponseHeadersRead, quiet.Token).GetAwaiter().GetResult();
            if ((int)response.StatusCode is >= 301 and <= 308 && response.Headers.Location is { } next)
            {
                response.Dispose();
                url = next.IsAbsoluteUri ? next : new Uri(url, next);
                continue;
            }
            if (response.IsSuccessStatusCode) return response;
            var code = (int)response.StatusCode;
            response.Dispose();
            throw new DownloadBroken($"HTTP {code}");
        }
        throw new DownloadBroken("Redirects");
    }

    private sealed class DownloadBroken : Exception
    {
        public DownloadBroken(string message, Exception? inner = null) : base(message, inner) { }
    }
}
