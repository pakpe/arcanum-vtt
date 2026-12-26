$ErrorActionPreference = "Stop"
$exe = $env:GODOT_EXE
if (!$exe) { $exe = "${env:ProgramFiles(x86)}\Steam\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe" }
$pack = Join-Path $PSScriptRoot 'build/windows/Arcanum.exe'
$script = Join-Path $PSScriptRoot 'godot/tests/traslado.gd'
$dir = (New-Item -ItemType Directory -Path "$PSScriptRoot/build/simulacion-$([guid]::NewGuid())").FullName
$dir
New-Item -ItemType File -Path "$dir/.simulacion" | Out-Null
$anterior = $env:APPDATA
$local = $env:LOCALAPPDATA
try {
    foreach ($fase in 'crear','recuperar','importar','reiniciar') {
        if ($fase -eq 'importar') { Rename-Item -LiteralPath "$dir/origen" -NewName 'origen-desconectado' }
        if ($fase -eq 'reiniciar') { Rename-Item -LiteralPath "$dir/viaje.zip" -NewName 'viaje.retirado' }
        $perfil = if ($fase -in 'crear','recuperar') {'origen'} else {'destino'}
        $env:APPDATA = "$dir\$perfil"
        $env:LOCALAPPDATA = $env:APPDATA
        New-Item -ItemType Directory -Path $env:APPDATA -Force | Out-Null
        $log = "$dir/$fase.log"
        $params = '--headless --main-pack "{0}" --log-file "{1}" --script "{2}" -- {3} "{4}"' -f $pack,$log,$script,$fase,$dir.Replace('\','/')
        $p = Start-Process -FilePath $exe -ArgumentList $params -WindowStyle Hidden -PassThru
        while (!$p.WaitForExit(1000)) {
            if (((Get-Date)-$p.StartTime).TotalSeconds -gt 180 -or ((Test-Path $log) -and (Select-String -Path $log -Pattern 'SCRIPT ERROR|ERROR:'))) {
                $p.Kill()
                break
            }
        }
        Get-Content $log -Tail 10
        if ($p.ExitCode -ne 0 -or !(Select-String -Path $log -SimpleMatch "TRASLADO OK $fase")) { throw "Fallo en $fase" }
    }
} finally {
    $env:APPDATA = $anterior
    $env:LOCALAPPDATA = $local
}
