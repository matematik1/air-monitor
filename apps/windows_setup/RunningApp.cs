using System;
using System.ComponentModel;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;

namespace AirMonitor.Setup;

/// <summary>
/// Copies of the app that run now. It normally lives in the tray and does not
/// close on request; its database survives a sudden end.
/// </summary>
internal static class RunningApp
{
    private const string Company = "AirMonitorApp";

    /// <summary>What was ended, so that watching prices can go on afterwards.</summary>
    public sealed class Closed
    {
        /// <summary>The copy that ran on this desktop.</summary>
        public string? Here { get; set; }

        /// <summary>Other signed-in users lost theirs too.</summary>
        public bool Elsewhere { get; set; }
    }

    /// <summary>
    /// Ends the installed copy. With <paramref name="anyFolder"/> also the
    /// ones from other folders: only one may run at a time, so an old one
    /// would stand in for the new. Another program with the same file name is
    /// not touched.
    /// </summary>
    public static void Close(Scope scope, bool anyFolder, Closed closed)
    {
#if DEBUG
        if (Scope.TestFolder != null) anyFolder = false;
#endif
        var session = Process.GetCurrentProcess().SessionId;
        foreach (var process in Process.GetProcessesByName(Path.GetFileNameWithoutExtension(Scope.ExeName)))
        {
            using (process)
            {
                var path = PathOf(process.Id);
                if (path == null) continue;
                var here = process.SessionId == session;
                var installed = string.Equals(path, scope.Exe, StringComparison.OrdinalIgnoreCase);
                if (!installed && !(anyFolder && here && IsOurs(path))) continue;
                try
                {
                    process.Kill();
                    process.WaitForExit(10000);
                    if (here) closed.Here = path;
                    else closed.Elsewhere = true;
                }
                catch (Exception e) when (e is Win32Exception or InvalidOperationException)
                {
                    if (!installed || HasEnded(process)) continue;
                    throw new SetupException(Problem.FilesInUse, e);
                }
            }
        }
    }

    /// <summary>Never with administrator rights: then the desktop itself starts it as its user.</summary>
    public static void Start(string exe, bool minimized)
    {
        var arguments = minimized ? "--minimized" : "";
        var folder = Path.GetDirectoryName(exe)!;
#if DEBUG
        if (Scope.TestFolder != null)
        {
            File.AppendAllText(Path.Combine(Scope.TestFolder, "started.txt"), $"{exe} {arguments}\n");
            return;
        }
#endif
        try
        {
            if (Scope.IsAdministrator) StartFromDesktop(exe, arguments, folder);
            else Process.Start(new ProcessStartInfo(exe, arguments) { UseShellExecute = false, WorkingDirectory = folder })?.Dispose();
        }
        catch (Exception e) when (e is Win32Exception or COMException or TargetInvocationException or InvalidOperationException)
        {
            throw new SetupException(Problem.CannotOpen, e);
        }
    }

    /// <summary>ShellWindows, the desktop, its Application, ShellExecute.</summary>
    private static void StartFromDesktop(string exe, string arguments, string folder)
    {
        static object Call(object target, string name, BindingFlags kind, params object[] args) =>
            target.GetType().InvokeMember(name, kind, null, target, args) ?? throw new InvalidOperationException(name);

        var windows = System.Activator.CreateInstance(Type.GetTypeFromCLSID(new Guid("9BA05972-F6A8-11CF-A442-00A0C90A8F39")));
        const int desktop = 8, needDispatch = 1;
        var found = new object[] { 0, 0, desktop, 0, needDispatch };
        var window = Call(windows, "FindWindowSW", BindingFlags.InvokeMethod, found);
        var document = Call(window, "Document", BindingFlags.GetProperty);
        var shell = Call(document, "Application", BindingFlags.GetProperty);
        shell.GetType().InvokeMember("ShellExecute", BindingFlags.InvokeMethod, null, shell, new object[] { exe, arguments, folder, "open", 1 });
    }

    private static bool HasEnded(Process process)
    {
        try
        {
            return process.HasExited;
        }
        catch (Win32Exception)
        {
            return false;
        }
    }

    private static bool IsOurs(string path)
    {
        try
        {
            return FileVersionInfo.GetVersionInfo(path).CompanyName == Company;
        }
        catch (FileNotFoundException)
        {
            return false;
        }
    }

    private static string? PathOf(int id)
    {
        var handle = OpenProcess(0x1000, false, id);
        if (handle == IntPtr.Zero) return null;
        try
        {
            var path = new StringBuilder(32768);
            var size = path.Capacity;
            return QueryFullProcessImageName(handle, 0, path, ref size) ? path.ToString() : null;
        }
        finally
        {
            CloseHandle(handle);
        }
    }

    [DllImport("kernel32.dll")]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    private static extern IntPtr OpenProcess(int access, bool inherit, int id);

    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, EntryPoint = "QueryFullProcessImageNameW")]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    private static extern bool QueryFullProcessImageName(IntPtr process, int flags, StringBuilder path, ref int size);

    [DllImport("kernel32.dll")]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    private static extern bool CloseHandle(IntPtr handle);
}
