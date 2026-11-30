#addin "nuget:?package=Cake.CMake&version=1.3.1"
#tool  "nuget:?package=GitVersion.CommandLine&version=5.12.0"

//////////////////////////////////////////////////////////////////////
// ARGUMENTS
//////////////////////////////////////////////////////////////////////

var target        = Argument("target", "Default");
var configuration = Argument("configuration", "Release");
var platform      = Argument("platform", "x64");
var vcpkgTriplet  = Argument("vcpkg-triplet", "x64-windows-static-md");

// Parameters
var OutputDirectory       = Directory("./build-" + platform);
var BuildDirectory        = OutputDirectory + Directory(configuration);
var PackagesDirectory     = BuildDirectory + Directory("packages");
var PublishDirectory      = BuildDirectory + Directory("publish");
var ResourceDirectory     = Directory("./res");

var Version            = GitVersion();
var Installer          = string.Format("PicoTorrent-{0}-{1}-setup.exe", Version.SemVer, platform);
var PortablePackage    = string.Format("PicoTorrent-{0}-{1}.zip", Version.SemVer, platform);
var SymbolsPackage     = string.Format("PicoTorrent-{0}-{1}.symbols.zip", Version.SemVer, platform);

//////////////////////////////////////////////////////////////////////
// TASKS
//////////////////////////////////////////////////////////////////////

Task("Clean")
    .Does(() =>
{
    CleanDirectory(BuildDirectory);
});

Task("Generate-Project")
    .IsDependentOn("Clean")
    .Does(() =>
{
    CMake(new CMakeSettings
    {
        SourcePath = ".",
        OutputPath = OutputDirectory,
        Generator = "Visual Studio 17 2022",
        Platform = platform == "x86" ? "Win32" : "x64",
        Toolset = "v143",
        Options = new []
        {
            $"-DGITVERSION_VAR_BRANCHNAME={Version.BranchName}",
            $"-DGITVERSION_VAR_SEMVER={Version.SemVer}",
            $"-DGITVERSION_VAR_SHORTSHA={Version.Sha.Substring(0,7)}",
            $"-DGITVERSION_VAR_VERSION_MAJOR={Version.Major}",
            $"-DGITVERSION_VAR_VERSION_MINOR={Version.Minor}",
            $"-DGITVERSION_VAR_VERSION_PATCH={Version.Patch}",
            $"-DGITVERSION_VAR_VERSION={Version.MajorMinorPatch}",
            $"-DVCPKG_TARGET_TRIPLET={vcpkgTriplet}",
            "-DCMAKE_POLICY_VERSION_MINIMUM=3.5",
            "-DPICO_BUILD_UPDATER=ON"
        }
    });
});

Task("Build")
    .IsDependentOn("Generate-Project")
    .Does(() =>
{
    var settings = new MSBuildSettings()
        .SetConfiguration(configuration)
        .SetMaxCpuCount(0)
        .UseToolVersion(MSBuildToolVersion.VS2022);
    if(platform == "x86")
    {
        settings.WithProperty("Platform", "Win32")
                .SetPlatformTarget(PlatformTarget.x86);
    }
    else
    {
        settings.WithProperty("Platform", "x64")
                .SetPlatformTarget(PlatformTarget.x64);
    }

    // CoreDb depends on PicoTorrent and also writes coredb.sqlite next to the exe.
    MSBuild(OutputDirectory + File("CoreDb.vcxproj"), settings);
    MSBuild(OutputDirectory + File("Plugin_Updater.vcxproj"), settings);

});

Task("Setup-Publish-Directory")
    .IsDependentOn("Build")
    .Does(() =>
{
    var files = new FilePath[]
    {
        MakeAbsolute(BuildDirectory + File("PicoTorrent.exe")),
        MakeAbsolute(BuildDirectory + File("coredb.sqlite")),
        MakeAbsolute(BuildDirectory + File("crashpad_handler.exe")),
        MakeAbsolute(BuildDirectory + File("Plugin_Updater.dll")),
        MakeAbsolute(File("./LICENSE")),
    };

    CreateDirectory(PublishDirectory);

    CopyFiles(
        files,            // Source
        PublishDirectory, // Target
        false);           // Flat: the sources sit in different folders
});

// NSIS installer (packaging/NSIS); makensis must be on PATH or in NSIS_HOME.
Task("Build-Installer")
    .IsDependentOn("Build")
    .IsDependentOn("Setup-Publish-Directory")
    .Does(() =>
{
    var makensis = EnvironmentVariable("NSIS_HOME") != null
        ? System.IO.Path.Combine(EnvironmentVariable("NSIS_HOME"), "makensis.exe")
        : "makensis";

    CreateDirectory(PackagesDirectory);

    var exitCode = StartProcess(makensis, new ProcessSettings
    {
        Arguments = new ProcessArgumentBuilder()
            .Append("-V2")
            .Append("-DVERSION=" + Version.MajorMinorPatch)
            .Append("-DSRC=" + MakeAbsolute(PublishDirectory).FullPath)
            .Append("-DOUT=" + MakeAbsolute(PackagesDirectory + File(Installer)).FullPath)
            .Append(MakeAbsolute(File("./packaging/NSIS/picotorrent.nsi")).FullPath)
    });

    if (exitCode != 0) { throw new Exception("makensis failed: " + exitCode); }
});

Task("Build-Portable-Package")
    .IsDependentOn("Build")
    .IsDependentOn("Setup-Publish-Directory")
    .Does(() =>
{
    Zip(PublishDirectory, PackagesDirectory + File(PortablePackage));
});

Task("Build-Symbols-Package")
    .IsDependentOn("Build")
    .Does(() =>
{
    var files = new FilePath[]
    {
        BuildDirectory + File("PicoTorrent.pdb"),
    };

    Zip(BuildDirectory, PackagesDirectory + File(SymbolsPackage), files);
});

//////////////////////////////////////////////////////////////////////
// TASK TARGETS
//////////////////////////////////////////////////////////////////////

Task("Default")
    .IsDependentOn("Build")
    ;

Task("Publish")
    .IsDependentOn("Build")
    .IsDependentOn("Build-Installer")
    .IsDependentOn("Build-Portable-Package")
    .IsDependentOn("Build-Symbols-Package");

//////////////////////////////////////////////////////////////////////
// EXECUTION
//////////////////////////////////////////////////////////////////////

RunTarget(target);
