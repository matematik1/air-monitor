using System;
using System.IO;
using System.Security.AccessControl;
using System.Security.Principal;

namespace AirMonitor.Setup;

/// <summary>
/// Everyone may create folders in ProgramData. Without care another user could
/// prepare ours in advance and later swap the program that all others start.
/// </summary>
internal static class FolderGuard
{
    private const FileSystemRights Changing =
        FileSystemRights.WriteData | FileSystemRights.AppendData | FileSystemRights.WriteAttributes |
        FileSystemRights.WriteExtendedAttributes | FileSystemRights.Delete |
        FileSystemRights.DeleteSubdirectoriesAndFiles | FileSystemRights.ChangePermissions |
        FileSystemRights.TakeOwnership;

    /// <summary>Generic write and generic all, which inherited rules may use instead.</summary>
    private const int GenericChanging = 0x40000000 | 0x10000000;

    private static readonly SecurityIdentifier Administrators = new(WellKnownSidType.BuiltinAdministratorsSid, null);
    private static readonly SecurityIdentifier System = new(WellKnownSidType.LocalSystemSid, null);
    private static readonly SecurityIdentifier Users = new(WellKnownSidType.BuiltinUsersSid, null);

    /// <summary>Creates the folder, or accepts an existing one only if nobody but administrators can change it.</summary>
    public static void Prepare(Scope scope)
    {
        if (!scope.Everyone)
        {
            Directory.CreateDirectory(scope.Root);
            return;
        }

        var rules = new DirectorySecurity();
        rules.SetOwner(Administrators);
        rules.SetAccessRuleProtection(isProtected: true, preserveInheritance: false);
        const InheritanceFlags all = InheritanceFlags.ContainerInherit | InheritanceFlags.ObjectInherit;
        foreach (var sid in new[] { Administrators, System })
        {
            rules.AddAccessRule(new FileSystemAccessRule(sid, FileSystemRights.FullControl, all, PropagationFlags.None, AccessControlType.Allow));
        }
        rules.AddAccessRule(new FileSystemAccessRule(Users, FileSystemRights.ReadAndExecute, all, PropagationFlags.None, AccessControlType.Allow));

        // Has no effect on a folder that is already there, so check afterwards.
        new DirectoryInfo(scope.Root).Create(rules);
        if (!IsSafe(scope.Root)) throw new SetupException(Problem.FolderTaken, detail: scope.Root);
    }

    public static bool IsSafe(string folder)
    {
        var info = new DirectoryInfo(folder);
        if (!info.Exists || (info.Attributes & FileAttributes.ReparsePoint) != 0) return false;
        var rules = info.GetAccessControl(AccessControlSections.Owner | AccessControlSections.Access);
        if (!IsTrusted(rules.GetOwner(typeof(SecurityIdentifier)))) return false;
        foreach (FileSystemAccessRule rule in rules.GetAccessRules(true, true, typeof(SecurityIdentifier)))
        {
            if (rule.AccessControlType != AccessControlType.Allow || IsTrusted(rule.IdentityReference)) continue;
            if ((rule.FileSystemRights & Changing) != 0 || ((int)rule.FileSystemRights & GenericChanging) != 0) return false;
        }
        return true;
    }

    private static bool IsTrusted(IdentityReference sid) => Administrators.Equals(sid) || System.Equals(sid);
}
