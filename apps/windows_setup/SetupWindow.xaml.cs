using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows;
using System.Windows.Automation;
using System.Windows.Automation.Peers;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;
using System.Windows.Shell;
using System.Windows.Threading;

namespace AirMonitor.Setup;

/// <summary>The only window: asks, shows the flight of the files to this PC, and tells how it went.</summary>
internal partial class SetupWindow : Window
{
    private readonly Texts _t = Texts.Current;
    private readonly Scope _scope;
    private readonly bool _uninstall;
    private readonly bool _calm = !SystemParameters.ClientAreaAnimation;

    private Action? _main, _second;
    private CancellationTokenSource? _work;
    private bool _busy, _closeAfterwards;
    private Installer? _installer;
    private Stage? _stage;
    private readonly Stopwatch _sincePage = Stopwatch.StartNew();
    private int _exitCode = Program.Cancelled;

    /// <summary>Where the plane is and where it should get to, 0 to 1.</summary>
    private double _shown, _target;
    private TimeSpan _lastFrame;

    private SetupWindow(Scope scope, bool uninstall)
    {
        _scope = scope;
        _uninstall = uninstall;
        InitializeComponent();
        Title = uninstall ? _t.UninstallTitle : _t.WindowTitle;
        Label(MinimizeButton, _t.Minimize);
        Label(CloseButton, _t.Close);
        EveryoneText.Text = _t.AskEveryone;
        AutomationProperties.SetName(EveryoneButton, _t.AskEveryone);
        SourceInitialized += (_, _) => RoundCorners();
        Closing += (_, e) =>
        {
            if (!_busy) return;
            e.Cancel = true;
            // The last step and removal finish first; they take a moment.
            _closeAfterwards = _work != null;
            CancelWork();
        };
        Closed += (_, _) => _installer?.ResumeWatching();
        if (uninstall) AskUninstall();
        else AskInstall();
        PlacePlane(_shown);
    }

    public static int Show(Scope scope, bool uninstall)
    {
        var app = new Application { ShutdownMode = ShutdownMode.OnMainWindowClose };
        var window = new SetupWindow(scope, uninstall);
        app.Run(window);
        return window._exitCode;
    }

    // Pages

    private void AskInstall()
    {
        // An installation for everyone is updated for everyone.
        var forOthers = !_scope.Everyone && Scope.Machine.Installed != null;
        var target = forOthers ? Scope.Machine : _scope;
        var installed = target.Installed;
        var version = Package.Version;
        FlyTo(0, jump: true);
        Page(
            "Air Monitor",
            installed == null ? _t.Welcome : _t.VersionChange(installed, version),
            installed == null ? _t.Install : installed == version ? _t.InstallAgain : _t.Update,
            forOthers ? ContinueAsAdministrator : Install,
            _t.Cancel, Close);
        if (installed > version)
        {
            Fail(new SetupException(Problem.NewerInstalled, detail: installed.ToString()), again: null);
            return;
        }
        Place.Visibility = Visibility.Visible;
        PlaceText.Text = $"{_t.DownloadSize(Megabytes(Package.Size))}. {(target.Everyone ? _t.ForEveryone : _t.ForMe)}";
        PlacePath.Text = target.Root;
        if (!forOthers)
        {
            Choice.Visibility = Visibility.Visible;
            Choice.Content = _t.DesktopIcon;
            // An icon removed earlier does not come back with an update.
            Choice.IsChecked ??= installed == null || System.IO.File.Exists(target.DesktopLink);
        }
        EveryoneButton.Visibility = _scope.Everyone || forOthers || installed != null ? Visibility.Collapsed : Visibility.Visible;
    }

    private void Install()
    {
        var desktop = Choice.IsChecked == true;
        _work = new CancellationTokenSource();
        _stage = null;
        var installer = _installer = new Installer(_scope, desktop, p => Dispatcher.BeginInvoke(new Action(() => Show(p))), _work.Token);
        Page(_t.Installing, "", null, null, _t.Cancel, CancelWork);
        Percent.Visibility = Visibility.Visible;
        Show(new Progress(Stage.Download, 0));
        Work(installer.Run, () => Installed(installer, desktop), Install);
    }

    private void CancelWork()
    {
        if (_work == null || _work.IsCancellationRequested || !SecondButton.IsEnabled) return;
        Body.Text = _t.Cancelling;
        Announce();
        SecondButton.IsEnabled = false;
        _work.Cancel();
    }

    private void Show(Progress p)
    {
        if (!_busy || _work!.IsCancellationRequested) return;
        var (from, to) = p.Stage switch
        {
            Stage.Download => (0.0, 0.7),
            Stage.Components => (0.7, 0.85),
            _ => (0.85, 1.0),
        };
        var done = from + (to - from) * p.Done;
        FlyTo(done);
        Percent.Text = done.ToString("0 %", _t.Culture);
        TaskbarItemInfo.ProgressState = TaskbarItemProgressState.Normal;
        TaskbarItemInfo.ProgressValue = done;
        Body.Text = p.Stage switch
        {
            Stage.Download when p.Done < 1 => _t.Downloaded(Megabytes(p.Bytes), Megabytes(Package.Size)),
            Stage.Download => _t.Checking,
            Stage.Components => _t.Components,
            _ => _t.Placing,
        };
        // The last step takes a moment and must not be torn apart.
        SecondButton.IsEnabled = p.Stage != Stage.Install;
        if (_stage == p.Stage) return;
        _stage = p.Stage;
        Announce();
    }

    private void Installed(Installer installer, bool desktop)
    {
        _exitCode = Program.Ok;
        FlyTo(1);
        Page(_t.Done, _t.DoneText(desktop && !installer.WithoutDesktopLink), _t.Open, () =>
        {
            try
            {
                installer.Open();
                Close();
            }
            catch (SetupException e)
            {
                Page(_t.Done, _t.Explain(e.Problem, e.Message), _t.Close, Close, null, null);
            }
        }, _t.Close, Close);
        var note = installer.WithoutWebView2 ? _t.NoWebView2
            : installer.WithoutDesktopLink ? _t.NoDesktopIcon
            : _scope.Everyone && Scope.IsOwnSession && Scope.User.Installed != null ? _t.OtherCopy
            : installer.ClosedForOthers ? _t.OthersClosed
            : null;
        if (note == null) return;
        Place.Visibility = Visibility.Visible;
        PlaceText.Text = "";
        PlacePath.Text = note;
    }

    private void AskUninstall()
    {
        FlyTo(1, jump: true);
        Page(_t.UninstallQuestion, _t.UninstallText, _t.Uninstall, Uninstall, _t.Cancel, Close);
        Choice.IsChecked ??= false;
        // An administrator who came to help would delete their own data here.
        if (!Scope.IsOwnSession) return;
        Choice.Visibility = ChoiceNote.Visibility = Visibility.Visible;
        Choice.Content = _t.RemoveData;
        ChoiceNote.Text = _t.RemoveDataNote;
        AutomationProperties.SetHelpText(Choice, _t.RemoveDataNote);
    }

    private void Uninstall()
    {
        var data = Choice.IsChecked == true && Scope.IsOwnSession;
        var dataGone = false;
        Page(_t.Uninstalling, "", null, null, null, null);
        FlyTo(0);
        Work(
            () =>
            {
                if (_scope.Everyone && !Scope.IsAdministrator)
                {
                    // The part for everyone needs an administrator; the user's own data stays with this process.
                    var code = Program.AsAdministrator("/uninstall /quiet /program-only");
                    if (code == Program.Cancelled) throw new OperationCanceledException();
                    if (code != Program.Ok) throw new SetupException(Problem.FilesInUse);
                }
                else
                {
                    Uninstaller.RemoveProgram(_scope);
                }
                if (Scope.IsOwnSession) UserTraces.Remove(_scope);
                dataGone = data && UserTraces.RemoveData();
            },
            () =>
            {
                _exitCode = Program.Ok;
                Page(_t.Uninstalled, !data ? _t.UninstalledKept : dataGone ? _t.UninstalledAll : _t.UninstalledPartly, _t.Close, Close, null, null);
            },
            Uninstall);
    }

    private void Fail(SetupException e, Action? again)
    {
        _exitCode = Program.Failed;
        TaskbarItemInfo.ProgressState = TaskbarItemProgressState.Error;
        var text = _t.Explain(e.Problem, e.Message);
        if (again == null || e.Problem is Problem.OldWindows or Problem.NewerInstalled) Page(_uninstall ? _t.NotRemoved : _t.Failed, text, _t.Close, Close, null, null);
        else Page(_uninstall ? _t.NotRemoved : _t.Failed, text, _t.TryAgain, again, _t.Close, Close);
    }

    /// <summary>One layout for every page; each shows only what it needs.</summary>
    private void Page(string heading, string body, string? main, Action? onMain, string? second, Action? onSecond)
    {
        Heading.Text = heading;
        Body.Text = body;
        Percent.Visibility = Place.Visibility = ChoiceNote.Visibility = EveryoneButton.Visibility = Visibility.Collapsed;
        Choice.Visibility = Visibility.Collapsed;
        MainButton.Content = main;
        MainButton.Visibility = main == null ? Visibility.Collapsed : Visibility.Visible;
        SecondButton.Content = second;
        SecondButton.IsEnabled = true;
        SecondButton.Visibility = second == null ? Visibility.Collapsed : Visibility.Visible;
        // Without the main button its neighbour looks like a button of its own.
        SecondButton.Margin = new Thickness(main == null ? -18 : 0, 0, 0, 0);
        // Esc does what the only button does if that is closing.
        MainButton.IsCancel = second == null;
        _main = onMain;
        _second = onSecond;
        _sincePage.Restart();
        Dispatcher.BeginInvoke(DispatcherPriority.Loaded, new Action(() =>
        {
            (main != null ? MainButton : SecondButton).Focus();
            Announce();
        }));
    }

    // Work in the background

    private void Work(Action work, Action done, Action again)
    {
        _busy = true;
        _closeAfterwards = false;
        CloseButton.IsEnabled = false;
        var thread = new Thread(() =>
        {
            Exception? error = null;
            try
            {
                work();
            }
            catch (Exception e)
            {
                error = e;
            }
            Dispatcher.BeginInvoke(new Action(() =>
            {
                _busy = false;
                _work = null;
                CloseButton.IsEnabled = true;
                TaskbarItemInfo.ProgressState = TaskbarItemProgressState.None;
                switch (error)
                {
                    case null:
                        done();
                        break;
                    case OperationCanceledException when _closeAfterwards:
                        Close();
                        break;
                    case OperationCanceledException:
                        if (_uninstall) AskUninstall();
                        else AskInstall();
                        break;
                    default:
                        _installer?.ResumeWatching();
                        Fail(error as SetupException ?? new SetupException(Problem.Unexpected, error), again);
                        break;
                }
            }));
        });
        thread.SetApartmentState(ApartmentState.STA);
        thread.Start();
    }

    private void ContinueAsAdministrator()
    {
        try
        {
            if (!Program.ContinueAsAdministrator()) return;
        }
        catch (SetupException e)
        {
            Fail(e, AskInstall);
            return;
        }
        _exitCode = Program.Ok;
        Close();
    }

    // The plane

    private void FlyTo(double place, bool jump = false)
    {
        _target = place;
        CompositionTarget.Rendering -= OnFrame;
        if (jump || _calm)
        {
            _shown = place;
            PlacePlane(place);
            return;
        }
        _lastFrame = TimeSpan.Zero;
        CompositionTarget.Rendering += OnFrame;
    }

    private void OnFrame(object sender, EventArgs e)
    {
        var now = ((RenderingEventArgs)e).RenderingTime;
        if (_lastFrame == TimeSpan.Zero) _lastFrame = now;
        var step = Math.Min(0.1, (now - _lastFrame).TotalSeconds);
        _lastFrame = now;
        _shown += (_target - _shown) * (1 - Math.Exp(-step * 3.5));
        if (Math.Abs(_target - _shown) < 0.0005)
        {
            _shown = _target;
            CompositionTarget.Rendering -= OnFrame;
        }
        PlacePlane(_shown);
    }

    private void PlacePlane(double t)
    {
        var here = Route(t);
        var a = Route(Math.Max(0, t - 0.01));
        var b = Route(Math.Min(1, t + 0.01));
        PlanePlace.X = here.X;
        PlanePlace.Y = here.Y;
        PlaneHeading.Angle = Math.Atan2(b.Y - a.Y, b.X - a.X) * 180 / Math.PI + 90;
        PlaneSize.ScaleX = PlaneSize.ScaleY = 42 - 10 * t;
    }

    /// <summary>
    /// A curve around the corner where this PC is. The distances match the
    /// rings, so each border is crossed when a step ends.
    /// </summary>
    private static Point Route(double t)
    {
        var distance = t < 0.7 ? Between(375, 300, t / 0.7) : t < 0.85 ? Between(300, 200, (t - 0.7) / 0.15) : Between(200, 66, (t - 0.85) / 0.15);
        var angle = Between(101, 137, Math.Sin(t * Math.PI / 2)) * Math.PI / 180;
        return new Point(760 + distance * Math.Cos(angle), 460 - distance * Math.Sin(angle));
    }

    private static double Between(double from, double to, double part) => from + (to - from) * part;

    // The window itself

    private void OnMain(object sender, RoutedEventArgs e)
    {
        if (!IsSecondClick) _main?.Invoke();
    }

    private void OnSecond(object sender, RoutedEventArgs e)
    {
        if (!IsSecondClick) _second?.Invoke();
    }

    /// <summary>The rest of a double click, which would hit a button of the next page.</summary>
    private bool IsSecondClick => _sincePage.ElapsedMilliseconds < 500;

    private void OnEveryone(object sender, RoutedEventArgs e) => ContinueAsAdministrator();
    private void OnMinimize(object sender, RoutedEventArgs e) => WindowState = WindowState.Minimized;
    private void OnClose(object sender, RoutedEventArgs e) => Close();
    private void OnDrag(object sender, MouseButtonEventArgs e) => DragMove();

    /// <summary>WPF marks live text but leaves telling screen readers to the app.</summary>
    private void Announce()
    {
        if (!AutomationPeer.ListenerExists(AutomationEvents.LiveRegionChanged)) return;
        foreach (var text in new[] { Heading, Body })
        {
            UIElementAutomationPeer.CreatePeerForElement(text)?.RaiseAutomationEvent(AutomationEvents.LiveRegionChanged);
        }
    }

    private static double Megabytes(long bytes) => bytes / 1024.0 / 1024.0;

    private static void Label(System.Windows.Controls.Button button, string name)
    {
        AutomationProperties.SetName(button, name);
        button.ToolTip = name;
    }

    private void RoundCorners()
    {
        var round = 2;
        DwmSetWindowAttribute(new WindowInteropHelper(this).Handle, 33, ref round, sizeof(int));
    }

    [DllImport("dwmapi.dll")]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    private static extern int DwmSetWindowAttribute(IntPtr window, int attribute, ref int value, int size);
}
