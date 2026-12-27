using System;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Security.Principal;
using Microsoft.Win32;

namespace AirMonitor.Setup;

/// <summary>
/// Where the app goes: AppData of this user, or ProgramData for everyone when
/// the setup runs as administrator.
/// </summary>
internal sealed class Scope
{
    public const string UninstallKey = @"Software\Microsoft\Windows\CurrentVersion\Uninstall\AirMonitorApp";
    public const string ExeName = "air_monitor.exe";
    public const string SetupName = "AirMonitorSetup.exe";

    private Scope(bool everyone)
    {
        Everyone = everyone;
        Root = everyone
            ? Path.Combine(Folder(Environment.SpecialFolder.CommonApplicationData), "Air Monitor")
            : Path.Combine(Folder(Environment.SpecialFolder.LocalApplicationData), "Programs", "Air Monitor");
    }

    public static readonly Scope Machine = new(everyone: true);
    public static readonly Scope User = new(everyone: false);

    public static bool IsAdministrator { get; } =
        new WindowsPrincipal(WindowsIdentity.GetCurrent()).IsInRole(WindowsBuiltInRole.Administrator);

    /// <summary>
    /// False when an administrator typed their own password on another user's
    /// desktop: then "this user" is the administrator, not who asked.
    /// </summary>
    public static bool IsOwnSession { get; } =
        SessionInfo(7) is not { Length: > 0 } domain || SessionInfo(5) is not { Length: > 0 } user ||
        string.Equals($@"{domain}\{user}", WindowsIdentity.GetCurrent().Name, StringComparison.OrdinalIgnoreCase);

    private static string? SessionInfo(int what)
    {
        if (!WTSQuerySessionInformation(IntPtr.Zero, -1, what, out var text, out _)) return null;
        try
        {
            return Marshal.PtrToStringUni(text);
        }
        finally
        {
            WTSFreeMemory(text);
        }
    }

    [DllImport("wtsapi32.dll", CharSet = CharSet.Unicode, EntryPoint = "WTSQuerySessionInformationW")]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    private static extern bool WTSQuerySessionInformation(IntPtr server, int session, int what, out IntPtr text, out int bytes);

    [DllImport("wtsapi32.dll")]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    private static extern void WTSFreeMemory(IntPtr memory);

    /// <summary>The scope a new installation gets.</summary>
    public static Scope Current => IsAdministrator ? Machine : User;

    /// <summary>The installation this very file belongs to, if any.</summary>
    public static Scope? Own
    {
        get
        {
            var folder = Path.GetDirectoryName(Self.Path);
            foreach (var scope in new[] { Machine, User })
            {
                if (string.Equals(folder, scope.Root, StringComparison.OrdinalIgnoreCase)) return scope;
            }
            return null;
        }
    }

    public bool Everyone { get; }
    public string Root { get; }

    /// <summary>
    /// Always the same path: shortcuts, start with Windows and notifications
    /// keep working after an update.
    /// </summary>
    public string App => Path.Combine(Root, "app");
    public string Exe => Path.Combine(App, ExeName);
    public string SetupCopy => Path.Combine(Root, SetupName);

    public string StartMenuLink => Path.Combine(
        Folder(Everyone ? Environment.SpecialFolder.CommonPrograms : Environment.SpecialFolder.Programs),
        "Air Monitor.lnk");

    public string DesktopLink => Path.Combine(
        Folder(Everyone ? Environment.SpecialFolder.CommonDesktopDirectory : Environment.SpecialFolder.DesktopDirectory),
        "Air Monitor.lnk");

    public RegistryKey OpenHive() => OpenHive(Everyone);

    /// <summary>The settings of this user, wherever the app itself is.</summary>
    public static RegistryKey OpenUserHive() => OpenHive(everyone: false);

    private static RegistryKey OpenHive(bool everyone)
    {
#if DEBUG
        if (TestFolder != null) return Registry.CurrentUser.CreateSubKey(@"Software\AirMonitorSetupTest\" + (everyone ? "Machine" : "User"));
#endif
        return RegistryKey.OpenBaseKey(everyone ? RegistryHive.LocalMachine : RegistryHive.CurrentUser, RegistryView.Registry64);
    }

    /// <summary>The installed version, or null when there is none.</summary>
    public Version? Installed
    {
        get
        {
            if (!File.Exists(Exe)) return null;
            using var hive = OpenHive();
            using var key = hive.OpenSubKey(UninstallKey);
            return Version.TryParse(key?.GetValue("DisplayVersion") as string, out var version) ? Package.Trim(version) : null;
        }
    }

#if DEBUG
    /// <summary>
    /// Debug builds only: every folder and registry key moves here, so tests
    /// never meet the installed app.
    /// </summary>
    public static string? TestFolder => Environment.GetEnvironmentVariable("AIR_MONITOR_TEST_FOLDER");
#endif

    public static string Folder(Environment.SpecialFolder folder)
    {
#if DEBUG
        if (TestFolder != null) return Directory.CreateDirectory(Path.Combine(TestFolder, folder.ToString())).FullName;
#endif
        var path = Environment.GetFolderPath(folder, Environment.SpecialFolderOption.DoNotVerify);
        return path.Length > 0 ? path : throw new SetupException(Problem.Unexpected, detail: $"No folder {folder}");
    }
}

/// <summary>This running file.</summary>
internal static class Self
{
    public static readonly string Path = Process.GetCurrentProcess().MainModule.FileName;

    /// <summary>
    /// Held from the start and without the right to rename, so nobody can put
    /// another file in its place before it is copied as the uninstaller.
    /// </summary>
    public static FileStream? Image { get; private set; }

    public static void Hold() => Image ??= new FileStream(Path, FileMode.Open, FileAccess.Read, FileShare.Read);
}
