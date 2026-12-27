using System;
using System.Diagnostics;
using System.IO;
using Microsoft.Win32;

namespace AirMonitor.Setup;

/// <summary>Removes only what the setup made. Unknown files in the folder stay.</summary>
internal static class Uninstaller
{
    public static void RemoveProgram(Scope scope)
    {
        if (scope.Everyone && Directory.Exists(scope.Root) && !FolderGuard.IsSafe(scope.Root)) throw new SetupException(Problem.FolderTaken, detail: scope.Root);
        try
        {
            // The copy of the other scope, if there is one, goes on running.
            RunningApp.Close(scope, anyFolder: false, new RunningApp.Closed());
            Leftovers.Remove(scope);
            if (Directory.Exists(scope.App))
            {
                // Moved first: either all of it is in use or nothing is.
                var old = Path.Combine(scope.Root, Leftovers.Prefix + "gone-" + Guid.NewGuid().ToString("N"));
                Installer.Retry(() => Directory.Move(scope.App, old));
                Installer.Retry(() => Directory.Delete(old, true));
            }
            RemoveEntries(scope);
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            throw new SetupException(Problem.FilesInUse, e);
        }
    }

    /// <summary>Everything around the app: icons, the entry in Windows Settings and this file.</summary>
    public static void RemoveEntries(Scope scope)
    {
        RemoveLink(scope, scope.StartMenuLink);
        RemoveLink(scope, scope.DesktopLink);
        using (var hive = scope.OpenHive()) hive.DeleteSubKeyTree(Scope.UninstallKey, throwOnMissingSubKey: false);
        if (!RemoveSelf(scope)) _removeLater = scope;
    }

    public static void RemoveLink(Scope scope, string link)
    {
        if (File.Exists(link) && IsInside(scope.Root, Shortcut.Target(link))) File.Delete(link);
    }

    /// <summary>
    /// The folder for everyone stays, empty and closed to other users. Without
    /// it anyone could make their own in ProgramData, and what still points
    /// here, like another user's start with Windows, would run their file.
    /// </summary>
    public static void RemoveEmptyFolder(Scope scope)
    {
        if (scope.Everyone || !Directory.Exists(scope.Root) || Directory.GetFileSystemEntries(scope.Root).Length > 0) return;
        try
        {
            Directory.Delete(scope.Root);
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            // Open somewhere; an empty folder does no harm.
        }
    }

    private static Scope? _removeLater;

    private static bool RemoveSelf(Scope scope)
    {
        try
        {
            if (File.Exists(scope.SetupCopy)) File.Delete(scope.SetupCopy);
            RemoveEmptyFolder(scope);
            return true;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            return !File.Exists(scope.SetupCopy);
        }
    }

    /// <summary>
    /// A running file cannot delete itself; the command line does it once this
    /// process, and the one that started it from the same file, have ended.
    /// The paths travel as variables, so no character in them can become a
    /// command.
    /// </summary>
    public static void RemoveSelfAfterExit()
    {
        if (_removeLater is not { } scope) return;
        _removeLater = null;
        const string gone = "if not exist \"%AM_SETUP%\"";
        var folder = scope.Everyone ? "" : "rmdir \"%AM_ROOT%\" & ";
        var start = new ProcessStartInfo(
            Path.Combine(Environment.SystemDirectory, "cmd.exe"),
            $"/d /v:off /c \"for /l %i in (1,1,3600) do @(del /f /q \"%AM_SETUP%\" & {gone} ({folder}exit) else (\"%AM_PING%\" -n 2 127.0.0.1))\"")
        {
            UseShellExecute = false,
            CreateNoWindow = true,
            WorkingDirectory = Environment.SystemDirectory,
        };
        start.EnvironmentVariables["AM_SETUP"] = scope.SetupCopy;
        start.EnvironmentVariables["AM_ROOT"] = scope.Root;
        start.EnvironmentVariables["AM_PING"] = Path.Combine(Environment.SystemDirectory, "ping.exe");
        Process.Start(start)?.Dispose();
    }

    public static bool IsInside(string root, string? path) =>
        path != null && path.StartsWith(root + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase);
}

/// <summary>What the app itself leaves in this user's account.</summary>
internal static class UserTraces
{
    private const string Run = @"Software\Microsoft\Windows\CurrentVersion\Run";
    private const string Approved = @"Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run";

    /// <summary>Same name as in the app's desktop_shell.dart.</summary>
    private const string RunName = "AirMonitorApp";

    private static string DataFolder => Path.Combine(
        Scope.Folder(Environment.SpecialFolder.ApplicationData), "AirMonitorApp", "Air Monitor");

    /// <summary>Start with Windows, switched on in a copy from another folder, now starts this one.</summary>
    public static void MoveStartup(Scope scope)
    {
        using var user = Scope.OpenUserHive();
        using var run = user.OpenSubKey(Run, writable: true);
        if (run?.GetValue(RunName) is string command && !Mentions(scope, command)) run.SetValue(RunName, $"\"{scope.Exe}\" --minimized");
    }

    /// <summary>Start with Windows and notifications, as far as they lead to this installation.</summary>
    public static void Remove(Scope scope)
    {
        using var user = Scope.OpenUserHive();
        using (var run = user.OpenSubKey(Run, writable: true))
        {
            var other = scope.Everyone ? Scope.User : Scope.Machine;
            if (run?.GetValue(RunName) is string command && Mentions(scope, command))
            {
                if (other.Installed != null)
                {
                    MoveStartup(other);
                    return;
                }
                run.DeleteValue(RunName, throwOnMissingValue: false);
                using var approved = user.OpenSubKey(Approved, writable: true);
                approved?.DeleteValue(RunName, throwOnMissingValue: false);
            }
        }

        var activator = @"Software\Classes\CLSID\" + Shortcut.Activator.ToString("B");
        using (var server = user.OpenSubKey(activator + @"\LocalServer32"))
        {
            if (server?.GetValue(null) is not string command || !Mentions(scope, command)) return;
        }
        user.DeleteSubKeyTree(activator, throwOnMissingSubKey: false);
        user.DeleteSubKeyTree(@"Software\Classes\AppUserModelId\" + Shortcut.AppId, throwOnMissingSubKey: false);
        user.DeleteSubKeyTree(@"Software\Microsoft\Windows\CurrentVersion\PushNotifications\Backup\" + Shortcut.AppId, throwOnMissingSubKey: false);
    }

    /// <summary>Watches, price history, settings and the key to them. False if something stayed.</summary>
    public static bool RemoveData()
    {
        try
        {
            // The browser part of the app needs a moment to let go of its files.
            if (Directory.Exists(DataFolder)) Installer.Retry(() => { if (Directory.Exists(DataFolder)) Directory.Delete(DataFolder, true); });
            var parent = Path.GetDirectoryName(DataFolder)!;
            if (Directory.Exists(parent) && Directory.GetFileSystemEntries(parent).Length == 0) Directory.Delete(parent);
            return true;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            return false;
        }
    }

    private static bool Mentions(Scope scope, string command) =>
        Uninstaller.IsInside(scope.Root, command.TrimStart('"'));
}
