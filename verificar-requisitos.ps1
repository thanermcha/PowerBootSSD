<#
    verificar-requisitos.ps1
    ---------------------------------------------------------------
    Verifica se o sistema atende aos requisitos para executar o
    script bootssd.ps1
#>

$ErrorActionPreference = 'Continue'

function Write-Check {
    param($Message, $Status, $Details = "")
    
    $icon = switch ($Status) {
        "OK" { "[OK]"; $color = "Green" }
        "WARN" { "[AVISO]"; $color = "Yellow" }
        "FAIL" { "[ERRO]"; $color = "Red" }
        "INFO" { "[INFO]"; $color = "Cyan" }
    }
    
    Write-Host "$icon $Message" -ForegroundColor $color
    if ($Details) {
        Write-Host "   $Details" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "      VERIFICACAO DE PRE-REQUISITOS - BOOTSSD" -ForegroundColor Cyan
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""

$issues = 0

# 1. Verificar versao do Windows
Write-Host "SISTEMA OPERACIONAL" -ForegroundColor Yellow
Write-Host "----------------------------------------------------------------" -ForegroundColor DarkGray

$os = Get-CimInstance Win32_OperatingSystem
$osName = $os.Caption
$osVersion = $os.Version

if ($osName -match "Windows (10|11|Server)") {
    Write-Check "Sistema: $osName" "OK"
} else {
    Write-Check "Sistema: $osName" "WARN" "Recomendado Windows 10/11"
    $issues++
}

# 2. Verificar PowerShell
Write-Host ""
Write-Host "POWERSHELL" -ForegroundColor Yellow
Write-Host "----------------------------------------------------------------" -ForegroundColor DarkGray

$psVersion = $PSVersionTable.PSVersion
if ($psVersion.Major -ge 5) {
    Write-Check "PowerShell: $($psVersion.Major).$($psVersion.Minor)" "OK"
} else {
    Write-Check "PowerShell: $($psVersion.Major).$($psVersion.Minor)" "FAIL" "Requer PowerShell 5.1 ou superior"
    $issues++
}

# 3. Verificar privilegios de administrador
Write-Host ""
Write-Host "PRIVILEGIOS" -ForegroundColor Yellow
Write-Host "----------------------------------------------------------------" -ForegroundColor DarkGray

$currentUser = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
$isAdmin = $currentUser.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if ($isAdmin) {
    Write-Check "Executando como Administrador" "OK"
} else {
    Write-Check "NAO esta executando como Administrador" "FAIL" "Execute o PowerShell como Administrador"
    $issues++
}

# 4. Verificar conexao com internet
Write-Host ""
Write-Host "CONECTIVIDADE" -ForegroundColor Yellow
Write-Host "----------------------------------------------------------------" -ForegroundColor DarkGray

try {
    $null = Test-Connection -ComputerName "8.8.8.8" -Count 1 -Quiet
    Write-Check "Conexao com a Internet" "OK"
    
    # Testar acesso a alguns sites
    $sites = @{
        "GitHub (Ventoy)" = "https://github.com"
        "Kali Linux" = "https://cdimage.kali.org"
        "Ubuntu" = "https://releases.ubuntu.com"
    }
    
    foreach ($site in $sites.Keys) {
        try {
            $response = Invoke-WebRequest -Uri $sites[$site] -Method Head -TimeoutSec 5 -UseBasicParsing
            Write-Check "Acesso a $site" "OK"
        } catch {
            Write-Check "Acesso a $site" "WARN" "Site pode estar inacessivel"
        }
    }
} catch {
    Write-Check "Conexao com a Internet" "FAIL" "Sem conexao detectada"
    $issues++
}

# 5. Verificar espaco em disco (Downloads)
Write-Host ""
Write-Host "ESPACO EM DISCO" -ForegroundColor Yellow
Write-Host "----------------------------------------------------------------" -ForegroundColor DarkGray

$systemDrive = $env:SystemDrive
$drive = Get-PSDrive -Name $systemDrive.TrimEnd(':')
$freeSpaceGB = [math]::Round($drive.Free / 1GB, 2)
$requiredGB = 20

if ($freeSpaceGB -ge $requiredGB) {
    Write-Check "Espaco disponivel em $systemDrive : $freeSpaceGB GB" "OK"
} else {
    Write-Check "Espaco disponivel em $systemDrive : $freeSpaceGB GB" "FAIL" "Necessario pelo menos $requiredGB GB"
    $issues++
}

# 6. Listar unidades removiveis disponiveis
Write-Host ""
Write-Host "DISPOSITIVOS REMOVIVEIS" -ForegroundColor Yellow
Write-Host "----------------------------------------------------------------" -ForegroundColor DarkGray

$removableDrives = Get-Volume | Where-Object { 
    $_.DriveType -eq 'Removable' -or 
    (Get-Disk | Where-Object { $_.Number -eq (Get-Partition | Where-Object { $_.DriveLetter -eq $_.DriveLetter }).DiskNumber }).BusType -eq 'USB'
} | Where-Object { $_.DriveLetter }

if ($removableDrives) {
    Write-Check "Dispositivos USB/Removiveis encontrados:" "INFO"
    
    foreach ($vol in $removableDrives) {
        $sizeGB = [math]::Round($vol.Size / 1GB, 2)
        $freeGB = [math]::Round($vol.SizeRemaining / 1GB, 2)
        
        $status = if ($sizeGB -ge 32) { "OK" } else { "WARN" }
        $details = "Tamanho: $sizeGB GB | Livre: $freeGB GB | Sistema: $($vol.FileSystem)"
        
        Write-Check "  $($vol.DriveLetter): $($vol.FileSystemLabel)" $status $details
        
        if ($sizeGB -lt 32) {
            Write-Host "     [AVISO] Recomendado: 32 GB ou mais" -ForegroundColor Yellow
        }
    }
} else {
    Write-Check "Nenhum dispositivo USB/Removivel encontrado" "WARN" "Conecte o SSD/pendrive antes de executar o script"
    $issues++
}

# 7. Verificar arquivos do script
Write-Host ""
Write-Host "ARQUIVOS DO SCRIPT" -ForegroundColor Yellow
Write-Host "----------------------------------------------------------------" -ForegroundColor DarkGray

$scriptPath = $PSScriptRoot
$mainScript = Join-Path $scriptPath "bootssd.ps1"

if (Test-Path $mainScript) {
    Write-Check "Script principal encontrado" "OK" $mainScript
} else {
    Write-Check "Script principal NAO encontrado" "FAIL" "Esperado em: $mainScript"
    $issues++
}

# 8. Verificar policy de execucao
Write-Host ""
Write-Host "POLITICA DE EXECUCAO" -ForegroundColor Yellow
Write-Host "----------------------------------------------------------------" -ForegroundColor DarkGray

$policy = Get-ExecutionPolicy
if ($policy -eq "Restricted") {
    Write-Check "ExecutionPolicy: $policy" "WARN" "Execute: Set-ExecutionPolicy Bypass -Scope Process -Force"
    Write-Host "   Ou execute o script com: powershell -ExecutionPolicy Bypass -File bootssd.ps1" -ForegroundColor Gray
} else {
    Write-Check "ExecutionPolicy: $policy" "OK"
}

# 9. Verificar .NET Framework
Write-Host ""
Write-Host "DEPENDENCIAS" -ForegroundColor Yellow
Write-Host "----------------------------------------------------------------" -ForegroundColor DarkGray

try {
    [System.IO.Compression.ZipFile] | Out-Null
    Write-Check ".NET (System.IO.Compression)" "OK"
} catch {
    Write-Check ".NET (System.IO.Compression)" "WARN" "Pode ser necessario instalar .NET Framework 4.5+"
}

# 10. Resumo
Write-Host ""
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "                         RESUMO" -ForegroundColor Cyan
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""

if ($issues -eq 0) {
    Write-Host "[OK] TUDO PRONTO!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Seu sistema atende a todos os requisitos." -ForegroundColor White
    Write-Host ""
    Write-Host "Para executar o script principal:" -ForegroundColor Cyan
    Write-Host "  1. Anote a letra do dispositivo USB (ex: E:)" -ForegroundColor White
    Write-Host "  2. Execute: .\bootssd.ps1 -TargetDriveLetter `"E:`"" -ForegroundColor White
    Write-Host ""
    Write-Host "[ATENCAO] Todo o conteudo do dispositivo sera APAGADO!" -ForegroundColor Yellow
} else {
    Write-Host "[ERRO] PROBLEMAS ENCONTRADOS: $issues" -ForegroundColor Red
    Write-Host ""
    Write-Host "Corrija os problemas acima antes de executar o script." -ForegroundColor Yellow
    Write-Host "Consulte o README.md para mais informacoes." -ForegroundColor Gray
}

Write-Host ""
Write-Host "----------------------------------------------------------------" -ForegroundColor DarkGray
Write-Host "Documentacao completa: README.md" -ForegroundColor Gray
Write-Host "Pressione qualquer tecla para sair..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')