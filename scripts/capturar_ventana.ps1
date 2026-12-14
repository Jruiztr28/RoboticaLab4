# =============================================================================
# capturar_ventana.ps1 - Laboratorio 04
# Trae al frente la primera ventana visible cuyo titulo contenga -Title y
# guarda una captura PNG de esa ventana en -Out. Si no la encuentra, captura
# la pantalla completa. Lo llama scripts/lab4_completo.sh desde WSL.
# =============================================================================
param(
    [Parameter(Mandatory = $true)][string]$Title,
    [Parameter(Mandatory = $true)][string]$Out
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms
Add-Type -TypeDefinition @"
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class Lab4Win {
    public delegate bool EnumProc(IntPtr hWnd, IntPtr lParam);
    [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr lParam);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetWindowText(IntPtr hWnd, StringBuilder sb, int max);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int cmd);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT r);
    [DllImport("dwmapi.dll")] public static extern int DwmGetWindowAttribute(IntPtr hWnd, int attr, out RECT r, int size);
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }

    public static IntPtr Find(string pattern) {
        IntPtr found = IntPtr.Zero;
        EnumWindows(delegate (IntPtr h, IntPtr l) {
            if (!IsWindowVisible(h)) return true;
            StringBuilder sb = new StringBuilder(512);
            GetWindowText(h, sb, 512);
            string t = sb.ToString();
            if (t.Length > 0 && t.IndexOf(pattern, StringComparison.OrdinalIgnoreCase) >= 0) {
                found = h;
                return false;
            }
            return true;
        }, IntPtr.Zero);
        return found;
    }

    public static RECT Bounds(IntPtr h) {
        RECT r;
        if (DwmGetWindowAttribute(h, 9, out r, Marshal.SizeOf(typeof(RECT))) != 0) {
            GetWindowRect(h, out r);
        }
        return r;
    }
}
"@

[void][Lab4Win]::SetProcessDPIAware()
$h = [Lab4Win]::Find($Title)

if ($h -eq [IntPtr]::Zero) {
    $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $x = $b.X; $y = $b.Y; $w = $b.Width; $hh = $b.Height
    $modo = "PANTALLA COMPLETA (no se encontro una ventana con '$Title')"
} else {
    if ([Lab4Win]::IsIconic($h)) { [void][Lab4Win]::ShowWindow($h, 9) }
    # Pulsar y soltar ALT permite que SetForegroundWindow funcione desde un script.
    [Lab4Win]::keybd_event(0x12, 0, 0, [UIntPtr]::Zero)
    [Lab4Win]::keybd_event(0x12, 0, 2, [UIntPtr]::Zero)
    [void][Lab4Win]::BringWindowToTop($h)
    [void][Lab4Win]::SetForegroundWindow($h)
    Start-Sleep -Milliseconds 700
    $r = [Lab4Win]::Bounds($h)
    $x = $r.Left; $y = $r.Top; $w = $r.Right - $r.Left; $hh = $r.Bottom - $r.Top
    $modo = "ventana '$Title'"
}

if ($w -le 0 -or $hh -le 0) { throw "Tamano de captura invalido ($w x $hh)" }
$bmp = New-Object System.Drawing.Bitmap $w, $hh
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($x, $y, 0, 0, $bmp.Size)
$g.Dispose()
$dir = Split-Path -Parent $Out
if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
$bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Write-Output "OK $modo -> $Out ($w x $hh)"
