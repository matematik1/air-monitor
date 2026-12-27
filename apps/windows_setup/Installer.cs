using System;
using System.Globalization;
using System.IO;
using System.IO.Compression;
using System.Runtime.InteropServices;
using System.Threading;
using Microsoft.Win32;

namespace AirMonitor.Setup;

internal enum Stage
{
    Download,
    Components,
    Install,
}

/// <summary>What the window draws: the stage and how much of it is done, 0 to 1.</summary>
internal readonly struct Progress
{
    public Progress(Stage stage, double done, long bytes = 0) => (Stage, Done, Bytes) = (stage, done, bytes);

    public Stage Stage { get; }
    public double Done { get; }
    public long Bytes { get; }
}

/// <summary>
/// Puts the app in its folder. Until the last step the old version stays as
/// it was, and a failure in that step brings it back.
/// </summary>
internal sealed class Installer
{
    private const int FirstSupportedBuild = 19041;

    private readonly Scope _scope;
    private readonly bool? _desktopLink;
    private readonly RunningApp.Closed _closed = new();
    private readonly Action<Progress> _report;
    private readonly CancellationToken _cancel;

    /// <param name="desktopLink">True puts the icon there, false takes it away, null leaves it as it is.</param>
    public Installer(Scope scope, bool? desktopLink, Action<Progress> report, CancellationToken cancel)
    {
        _scope = scope;
        _desktopLink = desktopLink;
        _report = report;
        _cancel = cancel;
    }

    /// <summary>Everything is in place, only live prices need WebView2 yet.</summary>
    public bool WithoutWebView2 { get; private set; }

    /// <summary>The desktop would not take the icon; everything else is fine.</summary>
    public bool WithoutDesktopLink { get; private set; }

    public bool ClosedForOthers => _closed.Elsewhere;

    /// <summary>
    /// The app was watching prices when the setup ended it. It goes on in the
    /// tray, the new version or, after a failure, the old one.
    /// </summary>
    public void ResumeWatching()
    {
        if (_closed.Here is not { } before) return;
        _closed.Here = null;
        var exe = File.Exists(_scope.Exe) ? _scope.Exe : before;
        try
        {
            if (File.Exists(exe)) RunningApp.Start(exe, minimized: true);
        }
        catch (SetupException)
        {
            // The shortcut is still there.
        }
    }

    /// <summary>Opens the installed app in place of the one that was ended.</summary>
    public void Open()
    {
        _closed.Here = null;
        RunningApp.Start(_scope.Exe, minimized: false);
    }

    public void Run()
    {
        try
        {
            if (Environment.OSVersion.Version.Build < FirstSupportedBuild || !Environment.Is64BitOperatingSystem) throw new SetupException(Problem.OldWindows);
            if (_scope.Installed is { } installed && installed > Package.Version) throw new SetupException(Problem.NewerInstalled, detail: installed.ToString());
            FolderGuard.Prepare(_scope);
            Leftovers.Remove(_scope);
            RequireSpace();
            Steps();
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            // ERROR_DISK_FULL, ERROR_HANDLE_DISK_FULL; sharing and lock violations.
            throw new SetupException((e.HResult & 0xFFFF) switch
            {
                112 or 39 => Problem.NoSpace,
                32 or 33 => Problem.FilesInUse,
                _ => Problem.Unexpected,
            }, e);
        }
        finally
        {
            Leftovers.Remove(_scope);
            Uninstaller.RemoveEmptyFolder(_scope);
        }
    }

    private void Steps()
    {
        var id = Guid.NewGuid().ToString("N");
        var fresh = Path.Combine(_scope.Root, Leftovers.Prefix + "new-" + id);

        _report(new Progress(Stage.Download, 0));
        using (var package = Downloader.Package(
            Path.Combine(_scope.Root, Leftovers.Prefix + id + ".zip"),
            bytes => _report(new Progress(Stage.Download, (double)bytes / Package.Size, bytes)),
            _cancel))
        {
            Unpack(package, fresh);
        }

        _report(new Progress(Stage.Components, 0));
        if (!WebView2.IsPresent(_scope.Everyone))
        {
            WithoutWebView2 = !WebView2.TryAdd(_scope, Path.Combine(_scope.Root, Leftovers.Prefix + "webview2-" + id + ".exe"), _cancel);
        }
        _report(new Progress(Stage.Components, 1));

        _cancel.ThrowIfCancellationRequested();
        _report(new Progress(Stage.Install, 0));
        RunningApp.Close(_scope, anyFolder: true, _closed);
        Swap(fresh, Path.Combine(_scope.Root, Leftovers.Prefix + "old-" + id));
        _report(new Progress(Stage.Install, 1));
    }

    private void Unpack(Stream package, string folder)
    {
        var root = Directory.CreateDirectory(folder).FullName + Path.DirectorySeparatorChar;
        using var zip = new ZipArchive(package, ZipArchiveMode.Read);
        long total = 0;
        foreach (var entry in zip.Entries)
        {
            _cancel.ThrowIfCancellationRequested();
            var path = Path.GetFullPath(root + entry.FullName);
            total += entry.Length;
            if (!path.StartsWith(root, StringComparison.OrdinalIgnoreCase) || total > Package.UnpackedSize) throw new SetupException(Problem.BadDownload, detail: "ZIP");
            if (entry.FullName.EndsWith("/", StringComparison.Ordinal))
            {
                Directory.CreateDirectory(path);
                continue;
            }
            Directory.CreateDirectory(Path.GetDirectoryName(path)!);
            using var from = entry.Open();
            using var to = new FileStream(path, FileMode.CreateNew, FileAccess.Write, FileShare.None);
            from.CopyTo(to);
        }
        if (!File.Exists(root + Scope.ExeName)) throw new SetupException(Problem.BadDownload, detail: "ZIP");
    }

    private void Swap(string fresh, string old)
    {
        var replaced = Directory.Exists(_scope.App);
        try
        {
            if (replaced) Retry(() => Directory.Move(_scope.App, old));
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            throw new SetupException(Problem.FilesInUse, e);
        }
        try
        {
            Retry(() => Directory.Move(fresh, _scope.App));
            CopySelf();
            Shortcut.Create(_scope.StartMenuLink, _scope.Exe, _scope.App, Texts.Current.LinkDescription);
            Register();
        }
        catch
        {
            if (Directory.Exists(_scope.App)) Retry(() => Directory.Move(_scope.App, fresh));
            if (replaced) Retry(() => Directory.Move(old, _scope.App));
            else Uninstaller.RemoveEntries(_scope);
            throw;
        }

        // From here on the app is installed, whatever happens to the extras.
        PlaceDesktopLink();
        if (Scope.IsOwnSession) UserTraces.MoveStartup(_scope);
    }

    private void PlaceDesktopLink()
    {
        try
        {
            if (_desktopLink == true) Shortcut.Create(_scope.DesktopLink, _scope.Exe, _scope.App, Texts.Current.LinkDescription);
            else if (_desktopLink == false) Uninstaller.RemoveLink(_scope, _scope.DesktopLink);
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or COMException)
        {
            WithoutDesktopLink = _desktopLink == true;
        }
    }

    /// <summary>This file also removes the app, so it stays next to it.</summary>
    private void CopySelf()
    {
        if (string.Equals(Self.Path, _scope.SetupCopy, StringComparison.OrdinalIgnoreCase)) return;
        Retry(() =>
        {
            Self.Image!.Position = 0;
            using var copy = new FileStream(_scope.SetupCopy, FileMode.Create, FileAccess.Write, FileShare.None);
            Self.Image.CopyTo(copy);
        });
    }

    private void Register()
    {
        using var hive = _scope.OpenHive();
        using var key = hive.CreateSubKey(Scope.UninstallKey);
        key.SetValue("DisplayName", "Air Monitor");
        key.SetValue("DisplayVersion", Package.Version.ToString());
        key.SetValue("Publisher", "matematik1");
        key.SetValue("DisplayIcon", _scope.Exe + ",0");
        key.SetValue("InstallLocation", _scope.Root);
        key.SetValue("InstallDate", DateTime.Now.ToString("yyyyMMdd", CultureInfo.InvariantCulture));
        key.SetValue("URLInfoAbout", "https://github.com/matematik1/air-monitor");
        key.SetValue("UninstallString", $"\"{_scope.SetupCopy}\" /uninstall");
        key.SetValue("QuietUninstallString", $"\"{_scope.SetupCopy}\" /uninstall /quiet");
        key.SetValue("EstimatedSize", (int)(Package.UnpackedSize / 1024), RegistryValueKind.DWord);
        key.SetValue("NoModify", 1, RegistryValueKind.DWord);
        key.SetValue("NoRepair", 1, RegistryValueKind.DWord);
    }

    private void RequireSpace()
    {
        try
        {
            var needed = Package.Size + Package.UnpackedSize + 20L * 1024 * 1024;
            if (new DriveInfo(Path.GetPathRoot(_scope.Root)).AvailableFreeSpace < needed) throw new SetupException(Problem.NoSpace);
        }
        catch (ArgumentException)
        {
            // A profile on a network path: writing will tell.
        }
    }

    /// <summary>Antivirus programs often hold fresh files for a moment.</summary>
    internal static void Retry(Action action)
    {
        for (var attempt = 1; ; attempt++)
        {
            try
            {
                action();
                return;
            }
            catch (Exception e) when (attempt < 20 && e is IOException or UnauthorizedAccessException)
            {
                Thread.Sleep(250);
            }
        }
    }
}

/// <summary>Our temporary files in the app's folder, from this run or an interrupted one.</summary>
internal static class Leftovers
{
    public const string Prefix = ".setup-";

    public static void Remove(Scope scope)
    {
        if (!Directory.Exists(scope.Root) || (scope.Everyone && !FolderGuard.IsSafe(scope.Root))) return;
        // An update that broke off between its two moves: the old version comes back.
        if (!Directory.Exists(scope.App))
        {
            foreach (var old in Directory.GetDirectories(scope.Root, Prefix + "old-*"))
            {
                try
                {
                    Directory.Move(old, scope.App);
                    break;
                }
                catch (Exception e) when (e is IOException or UnauthorizedAccessException)
                {
                }
            }
        }
        foreach (var entry in Directory.GetFileSystemEntries(scope.Root, Prefix + "*"))
        {
            try
            {
                if (Directory.Exists(entry)) Directory.Delete(entry, true);
                else File.Delete(entry);
            }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException)
            {
                // Still in use; the next run removes it.
            }
        }
    }
}
