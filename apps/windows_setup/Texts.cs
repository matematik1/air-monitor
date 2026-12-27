using System;
using System.Globalization;

namespace AirMonitor.Setup;

/// <summary>Every word of the setup, in Ukrainian or English like the app.</summary>
internal abstract class Texts
{
    public static Texts Current { get; } =
        CultureInfo.CurrentUICulture.TwoLetterISOLanguageName is "uk" or "ru" ? new Ukrainian() : new English();

    public abstract CultureInfo Culture { get; }

    public abstract string WindowTitle { get; }
    public abstract string UninstallTitle { get; }
    public abstract string AlreadyOpen { get; }
    public abstract string LinkDescription { get; }
    public abstract string Minimize { get; }
    public abstract string Close { get; }
    public abstract string Cancel { get; }

    public abstract string Welcome { get; }
    public abstract string DownloadSize(double megabytes);
    public abstract string ForMe { get; }
    public abstract string ForEveryone { get; }
    public abstract string DesktopIcon { get; }
    public abstract string Install { get; }
    public abstract string Update { get; }
    public abstract string InstallAgain { get; }
    public abstract string VersionChange(Version from, Version to);
    public abstract string AskEveryone { get; }

    public abstract string Installing { get; }
    public abstract string Downloaded(double megabytes, double total);
    public abstract string Checking { get; }
    public abstract string Components { get; }
    public abstract string Placing { get; }
    public abstract string Cancelling { get; }

    public abstract string Done { get; }
    public abstract string DoneText(bool desktop);
    public abstract string NoWebView2 { get; }
    public abstract string OtherCopy { get; }
    public abstract string OthersClosed { get; }
    public abstract string NoDesktopIcon { get; }
    public abstract string Open { get; }

    public abstract string Failed { get; }
    public abstract string Explain(Problem problem, string detail);
    public abstract string TryAgain { get; }

    public abstract string UninstallQuestion { get; }
    public abstract string UninstallText { get; }
    public abstract string RemoveData { get; }
    public abstract string RemoveDataNote { get; }
    public abstract string Uninstall { get; }
    public abstract string Uninstalling { get; }
    public abstract string Uninstalled { get; }
    public abstract string UninstalledKept { get; }
    public abstract string UninstalledAll { get; }
    public abstract string UninstalledPartly { get; }
    public abstract string NotRemoved { get; }

    private sealed class Ukrainian : Texts
    {
        public override CultureInfo Culture { get; } = CultureInfo.GetCultureInfo("uk-UA");
        public override string WindowTitle => "Встановлення Air Monitor";
        public override string UninstallTitle => "Видалення Air Monitor";
        public override string AlreadyOpen => "Вікно встановлення або видалення Air Monitor уже відкрите.";
        public override string LinkDescription => "Стежить за цінами на авіаквитки";
        public override string Minimize => "Згорнути";
        public override string Close => "Закрити";
        public override string Cancel => "Скасувати";

        public override string Welcome => "Стежить за цінами на авіаквитки й каже, коли вони падають.";
        public override string DownloadSize(double mb) => string.Format(Culture, "Завантажить {0:0.#} МБ", mb);
        public override string ForMe => "Лише для вас, у папку";
        public override string ForEveryone => "Для всіх на цьому ПК, у папку";
        public override string DesktopIcon => "Значок на робочому столі";
        public override string Install => "Встановити";
        public override string Update => "Оновити";
        public override string InstallAgain => "Встановити заново";
        public override string VersionChange(Version from, Version to) =>
            from == to ? $"Версія {to} уже встановлена. Ваші дані залишаться." : $"Версія {from} стане {to}. Ваші дані залишаться.";
        public override string AskEveryone => "Встановити для всіх на цьому ПК";

        public override string Installing => "Встановлюю";
        public override string Downloaded(double mb, double total) => string.Format(Culture, "Завантажено {0:0.0} з {1:0.0} МБ", mb, total);
        public override string Checking => "Перевіряю та розпаковую";
        public override string Components => "Готую компонент Microsoft WebView2 для живих цін";
        public override string Placing => "Ставлю програму та значки";
        public override string Cancelling => "Скасовую";

        public override string Done => "Встановлено";
        public override string DoneText(bool desktop) => desktop
            ? "Air Monitor є в меню «Пуск» і на робочому столі."
            : "Air Monitor є в меню «Пуск».";
        public override string NoWebView2 => "Не вдалося додати Microsoft WebView2, тому живих цін поки не буде. Запустіть встановлення ще раз з інтернетом.";
        public override string OtherCopy => "Лишилась і копія лише для вас. Її можна видалити в Параметрах Windows, розділ «Програми».";
        public override string OthersClosed => "Іншим користувачам цього ПК треба відкрити Air Monitor знову, щоб він далі стежив за цінами.";
        public override string NoDesktopIcon => "Windows не дала поставити значок на робочий стіл.";
        public override string Open => "Відкрити Air Monitor";

        public override string Failed => "Не встановлено";
        public override string Explain(Problem problem, string detail) => problem switch
        {
            Problem.NoInternet => "Не вдалося завантажити програму. Перевірте інтернет і спробуйте ще раз.",
            Problem.BadDownload => "Завантажений файл не збігається з оригіналом, тому його видалено. Візьміть свіжий інсталер зі сторінки програми.",
            Problem.NoSpace => "На диску замало місця. Звільніть приблизно 100 МБ і спробуйте ще раз.",
            Problem.FolderTaken => $"Папку {detail} створив хтось інший, і її вміст могли підмінити. Видаліть її та спробуйте ще раз.",
            Problem.FilesInUse => "Файли програми зайняті. Закрийте Air Monitor і спробуйте ще раз.",
            Problem.NewerInstalled => $"Вже стоїть новіша версія {detail}. Цей інсталер її не чіпатиме.",
            Problem.NoRights => $"Windows не дала прав адміністратора: {detail}",
            Problem.CannotOpen => $"Програму встановлено, але вона не відкрилась: {detail}",
            Problem.OldWindows => "Потрібна 64-бітна Windows 11 або оновлена Windows 10.",
            _ => $"Щось пішло не так: {detail}",
        };
        public override string TryAgain => "Спробувати ще раз";

        public override string UninstallQuestion => "Видалити Air\u00A0Monitor?";
        public override string UninstallText => "Програма більше не стежитиме за цінами на цьому ПК.";
        public override string RemoveData => "Видалити також мої дані";
        public override string RemoveDataNote => "Відстеження, історію цін і налаштування. Повернути їх не вийде.";
        public override string Uninstall => "Видалити";
        public override string Uninstalling => "Видаляю";
        public override string Uninstalled => "Видалено";
        public override string UninstalledKept => "Ваші дані лишилися на ПК і знадобляться, якщо встановите програму знову.";
        public override string UninstalledAll => "Програму й ваші дані на цьому ПК видалено.";
        public override string UninstalledPartly => @"Програму видалено, але частина даних зайнята. Видаліть папку %APPDATA%\AirMonitorApp після перезапуску.";
        public override string NotRemoved => "Не видалено";
    }

    private sealed class English : Texts
    {
        public override CultureInfo Culture { get; } = CultureInfo.GetCultureInfo("en-GB");
        public override string WindowTitle => "Air Monitor Setup";
        public override string UninstallTitle => "Uninstall Air Monitor";
        public override string AlreadyOpen => "The Air Monitor setup is already open.";
        public override string LinkDescription => "Watches airfare prices";
        public override string Minimize => "Minimize";
        public override string Close => "Close";
        public override string Cancel => "Cancel";

        public override string Welcome => "Watches airfares and tells you when they drop.";
        public override string DownloadSize(double mb) => string.Format(Culture, "Downloads {0:0.#} MB", mb);
        public override string ForMe => "Just for you, in";
        public override string ForEveryone => "For everyone on this PC, in";
        public override string DesktopIcon => "Icon on the desktop";
        public override string Install => "Install";
        public override string Update => "Update";
        public override string InstallAgain => "Install again";
        public override string VersionChange(Version from, Version to) =>
            from == to ? $"Version {to} is already installed. Your data stays." : $"Version {from} becomes {to}. Your data stays.";
        public override string AskEveryone => "Install for everyone on this PC";

        public override string Installing => "Installing";
        public override string Downloaded(double mb, double total) => string.Format(Culture, "Downloaded {0:0.0} of {1:0.0} MB", mb, total);
        public override string Checking => "Checking and unpacking";
        public override string Components => "Preparing Microsoft WebView2 for live prices";
        public override string Placing => "Placing the app and its icons";
        public override string Cancelling => "Cancelling";

        public override string Done => "Installed";
        public override string DoneText(bool desktop) => desktop
            ? "Air Monitor is in the Start menu and on the desktop."
            : "Air Monitor is in the Start menu.";
        public override string NoWebView2 => "Microsoft WebView2 could not be added, so there are no live prices yet. Run the setup again while online.";
        public override string OtherCopy => "A copy just for you is still there. Remove it in Windows Settings, under Apps.";
        public override string OthersClosed => "Other users of this PC need to open Air Monitor again so that it keeps watching prices.";
        public override string NoDesktopIcon => "Windows did not allow the icon on the desktop.";
        public override string Open => "Open Air Monitor";

        public override string Failed => "Not installed";
        public override string Explain(Problem problem, string detail) => problem switch
        {
            Problem.NoInternet => "The app could not be downloaded. Check your internet connection and try again.",
            Problem.BadDownload => "The downloaded file does not match the original, so it was deleted. Get a fresh setup from the app's page.",
            Problem.NoSpace => "There is too little space on the disk. Free about 100 MB and try again.",
            Problem.FolderTaken => $"The folder {detail} was made by someone else and may hold replaced files. Delete it and try again.",
            Problem.FilesInUse => "The app's files are in use. Close Air Monitor and try again.",
            Problem.NewerInstalled => $"The newer version {detail} is already installed. This setup leaves it alone.",
            Problem.NoRights => $"Windows did not grant administrator rights: {detail}",
            Problem.CannotOpen => $"The app is installed but did not open: {detail}",
            Problem.OldWindows => "This needs 64-bit Windows 11 or an updated Windows 10.",
            _ => $"Something went wrong: {detail}",
        };
        public override string TryAgain => "Try again";

        public override string UninstallQuestion => "Uninstall Air\u00A0Monitor?";
        public override string UninstallText => "It will no longer watch prices on this PC.";
        public override string RemoveData => "Delete my data too";
        public override string RemoveDataNote => "Watches, price history and settings. This cannot be undone.";
        public override string Uninstall => "Uninstall";
        public override string Uninstalling => "Uninstalling";
        public override string Uninstalled => "Uninstalled";
        public override string UninstalledKept => "Your data stays on this PC in case you install the app again.";
        public override string UninstalledAll => "The app and your data on this PC are gone.";
        public override string UninstalledPartly => @"The app is gone, but some data is in use. Delete the folder %APPDATA%\AirMonitorApp after a restart.";
        public override string NotRemoved => "Not uninstalled";
    }
}
