$ErrorActionPreference='Stop'
$lua = 'F:\obs-studio\bin\64bit\lua51.dll'
if (!(Test-Path $lua)) { throw "Lua 5.1 fehlt: $lua" }
if (-not ('WheelLua' -as [type])) {
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class WheelLua {
    const string Lib = @"$lua";
    [DllImport(Lib)] public static extern IntPtr luaL_newstate();
    [DllImport(Lib)] public static extern void luaL_openlibs(IntPtr L);
    [DllImport(Lib)] public static extern int luaL_loadfile(IntPtr L,string path);
    [DllImport(Lib)] public static extern int lua_pcall(IntPtr L,int n,int r,int e);
    [DllImport(Lib)] public static extern IntPtr lua_tolstring(IntPtr L,int i,IntPtr len);
    [DllImport(Lib)] public static extern void lua_close(IntPtr L);
}
"@
}
Push-Location "$PSScriptRoot\.."
$old=[Environment]::CurrentDirectory
try {
    [Environment]::CurrentDirectory=$PWD.Path
    $L=[WheelLua]::luaL_newstate()
    [WheelLua]::luaL_openlibs($L)
    $status=[WheelLua]::luaL_loadfile($L,'Tests/test.lua')
    if (!$status) { $status=[WheelLua]::lua_pcall($L,0,1,0) }
    $message=[Runtime.InteropServices.Marshal]::PtrToStringUTF8([WheelLua]::lua_tolstring($L,-1,[IntPtr]::Zero))
    if ($status) { throw $message }
    $message
} finally {
    if ($L) { [WheelLua]::lua_close($L) }
    [Environment]::CurrentDirectory=$old
    Pop-Location
}
