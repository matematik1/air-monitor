using System;

namespace AirMonitor.Setup;

internal enum Problem
{
    NoInternet,
    BadDownload,
    NoSpace,
    FolderTaken,
    FilesInUse,
    NewerInstalled,
    OldWindows,
    NoRights,
    CannotOpen,
    Unexpected,
}

/// <summary>A failure with an explanation the user can act on.</summary>
internal sealed class SetupException : Exception
{
    public SetupException(Problem problem, Exception? inner = null, string? detail = null)
        : base(detail ?? inner?.Message ?? problem.ToString(), inner) => Problem = problem;

    public Problem Problem { get; }
}
