using System;
using System.Globalization;
using System.Linq;
using System.Reflection;

namespace AirMonitor.Setup;

/// <summary>The one package this setup knows, fixed when it was built.</summary>
internal static class Package
{
    public static readonly Uri Url = new(Read("PackageUrl"));
    public static readonly string Sha256 = Read("PackageSha256").ToLowerInvariant();
    public static readonly long Size = Number("PackageSize");
    public static readonly long UnpackedSize = Number("UnpackedSize");
    public static readonly Version Version = Trim(Assembly.GetExecutingAssembly().GetName().Version);

    public static Version Trim(Version v) => new(v.Major, v.Minor, Math.Max(0, v.Build));

    private static long Number(string key) => long.Parse(Read(key), CultureInfo.InvariantCulture);

    private static string Read(string key) => Assembly.GetExecutingAssembly()
        .GetCustomAttributes<AssemblyMetadataAttribute>().Single(a => a.Key == key).Value;
}
