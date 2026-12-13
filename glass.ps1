# ZapFast Glass
# Starts ZapFast with a transparent window, applies the Translucent theme,
# then gives the window an acrylic (blurred) backdrop through DWM.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path

$exe = Get-ChildItem -LiteralPath $root -Recurse -Filter 'zapfast.exe' -File -ErrorAction SilentlyContinue |
    Select-Object -First 1
if (-not $exe) { throw 'zapfast.exe tidak ditemukan di folder ini.' }
$app = $exe.FullName
$appDir = $exe.DirectoryName

$configDir = Join-Path $env:APPDATA 'paolino\zapfast\config'
$settings = Join-Path $configDir 'settings.json'
$themes = Join-Path $configDir 'themes'
$utf8 = New-Object System.Text.UTF8Encoding($false)

Add-Type @"
using System;
using System.Runtime.InteropServices;
using System.Text;
public class Glass {
    public delegate bool EnumProc(IntPtr h, IntPtr l);
    public struct MARGINS { public int l, r, t, b; }
    [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr l);
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] public static extern int GetClassName(IntPtr h, StringBuilder s, int n);
    [DllImport("dwmapi.dll")] public static extern int DwmSetWindowAttribute(IntPtr h, int attr, ref int value, int size);
    [DllImport("dwmapi.dll")] public static extern int DwmGetWindowAttribute(IntPtr h, int attr, out int value, int size);
    [DllImport("dwmapi.dll")] public static extern int DwmExtendFrameIntoClientArea(IntPtr h, ref MARGINS m);
    public static IntPtr Find(uint target) {
        IntPtr found = IntPtr.Zero;
        EnumWindows((h, l) => {
            uint pid; GetWindowThreadProcessId(h, out pid);
            if (pid == target) {
                var c = new StringBuilder(256); GetClassName(h, c, 256);
                if (c.ToString() == "Window Class") { found = h; return false; }
            }
            return true;
        }, IntPtr.Zero);
        return found;
    }
    public static int Apply(IntPtr h, int backdrop) {
        int dark = 1;
        DwmSetWindowAttribute(h, 20, ref dark, 4);
        int value = backdrop;
        int hr = DwmSetWindowAttribute(h, 38, ref value, 4);
        MARGINS m; m.l = m.r = m.t = m.b = -1;
        DwmExtendFrameIntoClientArea(h, ref m);
        int read;
        DwmGetWindowAttribute(h, 38, out read, 4);
        return read;
    }
}
"@

# 1. Install the theme the first time, never overwrite later edits.
New-Item -ItemType Directory -Force -Path $themes | Out-Null
$themeSrc = Join-Path $root 'Translucent.json'
$themeDest = Join-Path $themes 'Translucent.json'
if ((Test-Path $themeSrc) -and -not (Test-Path $themeDest)) {
    Copy-Item $themeSrc $themeDest -Force
}

# 2. Stop any running copy so the next window is made fresh.
Get-Process -Name zapfast -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 2

# 3. First run ever: let ZapFast write its own settings file.
if (-not (Test-Path $settings)) {
    Start-Process -FilePath $app -WorkingDirectory $appDir
    $deadline = (Get-Date).AddSeconds(90)
    while (-not (Test-Path $settings) -and (Get-Date) -lt $deadline) { Start-Sleep -Milliseconds 500 }
    Start-Sleep -Seconds 2
    Get-Process -Name zapfast -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep -Seconds 2
    if (-not (Test-Path $settings)) { throw 'ZapFast belum membuat settings.json. Buka ZapFast sekali secara manual, tutup, lalu jalankan lagi launcher ini.' }
}

# 4. Start from Messages (a transparent window) with Translucent selected but
#    not cached yet: the reload below then switches to it.
$json = Get-Content $settings -Raw | ConvertFrom-Json
$json.theme = 'messages'
$json.custom_theme = 'Translucent.json'
foreach ($name in 'messages_theme', 'custom_theme_cache') {
    $prop = $json.PSObject.Properties[$name]
    if ($prop) { $json.PSObject.Properties.Remove($name) }
}
[System.IO.File]::WriteAllText($settings, ($json | ConvertTo-Json -Depth 12), $utf8)

Start-Process -FilePath $app -WorkingDirectory $appDir
$hwnd = [IntPtr]::Zero
for ($i = 0; $i -lt 60 -and $hwnd -eq [IntPtr]::Zero; $i++) {
    Start-Sleep -Milliseconds 500
    $p = Get-Process -Name zapfast -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($p) { $hwnd = [Glass]::Find([uint32]$p.Id) }
}
if ($hwnd -eq [IntPtr]::Zero) { throw 'Jendela ZapFast tidak muncul.' }
Start-Sleep -Seconds 2

# 5. Reload themes so the selected Translucent palette is read and applied.
& $app reload-themes
Start-Sleep -Seconds 4

# 6. Drop the material the app removed and give the window acrylic instead.
[Glass]::Apply($hwnd, 3) | Out-Null
