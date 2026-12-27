using System;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Security.Cryptography.X509Certificates;
using System.Threading;
using Microsoft.Win32;

namespace AirMonitor.Setup;

/// <summary>
/// Microsoft's browser component, which shows live prices. Windows 11 brings
/// it along; if somebody removed it, Microsoft's own installer puts it back.
/// </summary>
internal static class WebView2
{
    private const string Client = @"Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}";
    private const long MaxInstaller = 20 * 1024 * 1024;
    private static readonly Uri Installer = new("https://go.microsoft.com/fwlink/p/?LinkId=2124703");

    public static bool IsPresent(bool everyone) =>
        HasVersion(RegistryHive.LocalMachine, RegistryView.Registry32) ||
        (!everyone && HasVersion(RegistryHive.CurrentUser, RegistryView.Registry64));

    /// <summary>False when it could not be added; the rest of the app works without it.</summary>
    public static bool TryAdd(Scope scope, string path, CancellationToken cancel)
    {
        try
        {
            using (var file = new FileStream(path, FileMode.CreateNew, FileAccess.Write, FileShare.None))
            {
                Downloader.Fetch(Installer, file, MaxInstaller, _ => { }, cancel);
            }
            // Locked against changes from the check until the installer is done.
            using var hold = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.Read);
            if (!IsFromMicrosoft(path)) return false;
            using var process = Process.Start(new ProcessStartInfo(path, "/silent /install")
            {
                UseShellExecute = false,
                CreateNoWindow = true,
                WorkingDirectory = Environment.SystemDirectory,
            });
            if (process == null) return false;
            var patience = Stopwatch.StartNew();
            while (!process.WaitForExit(250))
            {
                // Microsoft's installer then finishes on its own.
                cancel.ThrowIfCancellationRequested();
                if (patience.Elapsed > TimeSpan.FromMinutes(10)) return false;
            }
            return IsPresent(scope.Everyone);
        }
        catch (Exception e) when (e is not OperationCanceledException)
        {
            return false;
        }
    }

    private static bool HasVersion(RegistryHive hive, RegistryView view)
    {
        using var root = RegistryKey.OpenBaseKey(hive, view);
        using var key = root.OpenSubKey(@"Software\" + Client);
        return key?.GetValue("pv") is string version && version.Length > 0 && version != "0.0.0.0";
    }

    public static bool IsFromMicrosoft(string path)
    {
        using var info = new FileInfoHandle(path);
        var data = new TrustData
        {
            Size = (uint)Marshal.SizeOf<TrustData>(),
            UiChoice = 2, // no windows
            RevocationChecks = 1, // the whole chain
            UnionChoice = 1, // a file
            FileInfo = info.Pointer,
            StateAction = 0,
            ProviderFlags = 0,
        };
        if (WinVerifyTrust(new IntPtr(-1), new Guid("00AAC56B-CD44-11d0-8CC2-00C04FC295EE"), ref data) != 0) return false;
        using var signer = new X509Certificate2(X509Certificate.CreateFromSignedFile(path));
        return signer.GetNameInfo(X509NameType.SimpleName, false) == "Microsoft Corporation" &&
            signer.Subject.Contains("O=Microsoft Corporation, L=Redmond, S=Washington, C=US");
    }

    [DllImport("wintrust.dll", ExactSpelling = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    private static extern int WinVerifyTrust(IntPtr window, [MarshalAs(UnmanagedType.LPStruct)] Guid action, ref TrustData data);

    [StructLayout(LayoutKind.Sequential)]
    private struct TrustData
    {
        public uint Size;
        public IntPtr PolicyCallbackData;
        public IntPtr SipClientData;
        public uint UiChoice;
        public uint RevocationChecks;
        public uint UnionChoice;
        public IntPtr FileInfo;
        public uint StateAction;
        public IntPtr StateData;
        public IntPtr UrlReference;
        public uint ProviderFlags;
        public uint UiContext;
        public IntPtr SignatureSettings;
    }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    private struct TrustFileInfo
    {
        public uint Size;
        [MarshalAs(UnmanagedType.LPWStr)] public string Path;
        public IntPtr Handle;
        public IntPtr KnownSubject;
    }

    private sealed class FileInfoHandle : IDisposable
    {
        public FileInfoHandle(string path)
        {
            Pointer = Marshal.AllocHGlobal(Marshal.SizeOf<TrustFileInfo>());
            Marshal.StructureToPtr(new TrustFileInfo { Size = (uint)Marshal.SizeOf<TrustFileInfo>(), Path = path }, Pointer, false);
        }

        public IntPtr Pointer { get; }

        public void Dispose()
        {
            Marshal.DestroyStructure<TrustFileInfo>(Pointer);
            Marshal.FreeHGlobal(Pointer);
        }
    }
}
