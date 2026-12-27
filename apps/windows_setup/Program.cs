using System;
using System.ComponentModel;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows;

namespace AirMonitor.Setup;

/// <summary>
/// AirMonitorSetup.exe [/quiet] [/nodesktop]     installs or updates
/// AirMonitorSetup.exe /uninstall [/quiet]       removes; /quiet keeps the user's data
/// </summary>
internal static class Program
{
    public const int Ok = 0, Failed = 1, Cancelled = 2, Busy = 4;

    private const string TurnName = @"Local\AirMonitorApp.Setup";
    /// <summary>Not a mutex: the turn is given and taken from different threads.</summary>
    private static Semaphore? _single;

    [STAThread]
    public static int Main(string[] args)
    {
        // Libraries lying next to the setup, for example in Downloads, are never loaded.
        SetDefaultDllDirectories(0x800);
        // Programs started from here outlive the setup. With its output in
        // their hands, a script reading that output would wait for them.
        foreach (var stream in new[] { -10, -11, -12 }) SetHandleInformation(GetStdHandle(stream), 1, 0);
        bool Has(string flag) => args.Contains(flag, StringComparer.OrdinalIgnoreCase);
        var quiet = Has("/quiet");
        try
        {
            Self.Hold();
            if (!TakeTurn())
            {
                if (!quiet) MessageBox.Show(Texts.Current.AlreadyOpen, Texts.Current.WindowTitle, MessageBoxButton.OK, MessageBoxImage.Information);
                return Busy;
            }
            if (Has("/uninstall"))
            {
                var scope = Scope.Own ?? (Scope.IsAdministrator && Scope.Machine.Installed != null ? Scope.Machine : Scope.User);
                return quiet ? QuietUninstall(scope, programOnly: Has("/program-only")) : SetupWindow.Show(scope, uninstall: true);
            }
            if (!quiet) return SetupWindow.Show(Scope.Current, uninstall: false);
            return QuietInstall(Scope.Current, noDesktop: Has("/nodesktop"));
        }
        catch (Exception e) when (quiet)
        {
            Console.Error.WriteLine(e is SetupException s ? $"{s.Problem}: {s.Message}" : e.ToString());
            return Failed;
        }
        catch (Exception e)
        {
            MessageBox.Show(Texts.Current.Explain(Problem.Unexpected, e.Message), Texts.Current.WindowTitle, MessageBoxButton.OK, MessageBoxImage.Error);
            return Failed;
        }
        finally
        {
            Uninstaller.RemoveSelfAfterExit();
        }
    }

    private static int QuietInstall(Scope scope, bool noDesktop)
    {
        // An icon removed earlier does not come back with an update.
        bool? desktop = noDesktop ? false : scope.Installed == null || File.Exists(scope.DesktopLink) ? true : null;
        var installer = new Installer(scope, desktop, _ => { }, CancellationToken.None);
        try
        {
            installer.Run();
            return Ok;
        }
        finally
        {
            installer.ResumeWatching();
        }
    }

    private static int QuietUninstall(Scope scope, bool programOnly)
    {
        if (scope.Everyone && !Scope.IsAdministrator)
        {
            var code = AsAdministrator("/uninstall /quiet /program-only");
            if (code != Ok) return code;
        }
        else
        {
            Uninstaller.RemoveProgram(scope);
        }
        if (!programOnly && Scope.IsOwnSession) UserTraces.Remove(scope);
        return Ok;
    }

    /// <summary>Runs this file once more with administrator rights and waits for it.</summary>
    public static int AsAdministrator(string arguments)
    {
        EndTurn();
        try
        {
            using var process = Elevate(arguments);
            if (process == null) return Failed;
            process.WaitForExit();
            return process.ExitCode;
        }
        catch (Win32Exception e) when (e.NativeErrorCode == 1223)
        {
            return Cancelled;
        }
        catch (Win32Exception e)
        {
            throw new SetupException(Problem.NoRights, e);
        }
        finally
        {
            TakeTurn();
        }
    }

    /// <summary>Hands over to a new window with administrator rights. False if the user said no.</summary>
    public static bool ContinueAsAdministrator()
    {
        EndTurn();
        try
        {
            using var process = Elevate("");
            return process != null;
        }
        catch (Win32Exception e)
        {
            TakeTurn();
            if (e.NativeErrorCode == 1223) return false;
            // For example a policy that lets only signed programs in.
            throw new SetupException(Problem.NoRights, e);
        }
    }

    private static Process? Elevate(string arguments) =>
        Process.Start(new ProcessStartInfo(Self.Path, arguments) { UseShellExecute = true, Verb = "runas", WorkingDirectory = Environment.SystemDirectory });

    /// <summary>One setup at a time.</summary>
    private static bool TakeTurn()
    {
        try
        {
            _single = new Semaphore(1, 1, TurnName);
            if (_single.WaitOne(TimeSpan.FromSeconds(5))) return true;
        }
        catch (UnauthorizedAccessException)
        {
            // Held by a copy with administrator rights.
        }
        _single?.Dispose();
        _single = null;
        return false;
    }

    private static void EndTurn()
    {
        _single?.Release();
        _single?.Dispose();
        _single = null;
    }

    [DllImport("kernel32.dll")]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    private static extern bool SetDefaultDllDirectories(uint directories);

    [DllImport("kernel32.dll")]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    private static extern IntPtr GetStdHandle(int stream);

    [DllImport("kernel32.dll")]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    private static extern bool SetHandleInformation(IntPtr handle, uint mask, uint flags);
}
