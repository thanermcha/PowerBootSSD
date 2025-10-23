<#
    prepare_bootssd.ps1
    ---------------------------------------------------------------
    Prepara um SSD/pendrive multi-boot com Ventoy e ISOs de resgate.
    - Instala Ventoy no disco indicado (apaga o conteudo do disco!)
    - Baixa ISOs para C:\Users\<Voce>\Downloads\bootssd
    - Copia as ISOs para a particao "Ventoy"
    - Cria ventoy.json com persistencia para Kali/Ubuntu/Debian (4GB cada)
    - Gera um relatorio em bootssd\_relatorio_instalacao.md
    Requisitos: Windows 10/11, PowerShell 5+, internet, executar como ADMIN.
#>

param(
  [Parameter(Mandatory=$false)]
  [ValidatePattern('^[A-Z]:$')]
  [string]$TargetDriveLetter = 'E:',

  [Parameter(Mandatory=$false)]
  [int]$KaliPersistGB = 4,

  [Parameter(Mandatory=$false)]
  [int]$UbuntuPersistGB = 4,

  [Parameter(Mandatory=$false)]
  [int]$DebianPersistGB = 4
)

$ErrorActionPreference = 'Stop'

function Assert-Admin {
  $currentUser = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
  if (-not $currentUser.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host '[!] Reexecutando como Administrador...' -ForegroundColor Yellow
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = 'powershell.exe'
    $psi.Arguments = "-ExecutionPolicy Bypass -File `"$($MyInvocation.PSCommandPath)`" -TargetDriveLetter `"$TargetDriveLetter`" -KaliPersistGB $KaliPersistGB -UbuntuPersistGB $UbuntuPersistGB -DebianPersistGB $DebianPersistGB"
    $psi.Verb = 'runas'
    try { 
      [System.Diagnostics.Process]::Start($psi) | Out-Null 
      exit 0
    } catch { 
      throw "Nao foi possivel elevar privilegios: $_" 
    }
  }
}

function New-Dir($path) {
  if (-not (Test-Path $path)) { 
    New-Item -ItemType Directory -Path $path | Out-Null 
  }
}

function Download-File($url, $dest) {
  Write-Host "Download: $url" -ForegroundColor Cyan
  try {
    $ProgressPreference = 'SilentlyContinue'
    Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing -TimeoutSec 300
    $ProgressPreference = 'Continue'
    return $true
  } catch {
    Write-Warning "Falha no download: $url -> $($_.Exception.Message)"
    return $false
  }
}

function Expand-Zip($zip, $dest) {
  Write-Host "Extraindo: $([IO.Path]::GetFileName($zip))" -ForegroundColor Cyan
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  [System.IO.Compression.ZipFile]::ExtractToDirectory($zip, $dest, $true)
}

function Get-VolumeLetterByLabel($label) {
  $vol = Get-Volume | Where-Object { $_.FileSystemLabel -eq $label } | Select-Object -First 1
  if ($vol -and $vol.DriveLetter) {
    return "$($vol.DriveLetter):"
  }
  return $null
}

function Write-Report($path, $content) {
  $ts = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
  $header = "# Relatorio de preparacao do SSD Bootavel`n`nGerado em: $ts`n`n"
  $header + $content | Set-Content -Path $path -Encoding UTF8
}

# 1) Checagens iniciais
Write-Host ""
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "  BOOTSSD - Preparacao de SSD Multi-Boot com Ventoy" -ForegroundColor Cyan
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""

Assert-Admin

# Verificar se o disco existe
$disk = Get-Volume | Where-Object { $_.DriveLetter -eq $TargetDriveLetter.TrimEnd(':') }
if (-not $disk) { 
  throw "Letra de unidade invalida ou nao encontrada: $TargetDriveLetter. Use Get-Volume para listar os discos disponiveis." 
}

$sizeGB = [math]::Round($disk.Size/1GB, 1)
Write-Host "[OK] Disco alvo: $TargetDriveLetter ($sizeGB GB disponiveis)" -ForegroundColor Green

$userHome = [Environment]::GetFolderPath('UserProfile')
$dl = Join-Path $userHome 'Downloads\bootssd'
New-Dir $dl

$logFile = Join-Path $dl '_relatorio_instalacao.md'
$log = New-Item -ItemType File -Path $logFile -Force

# 2) URLs das ISOs (atualizadas para Out 2025)
$urls = @{
  "ventoy_zip"  = "https://github.com/ventoy/Ventoy/releases/download/v1.0.99/ventoy-1.0.99-windows.zip"
  "kaspersky"   = "https://rescuedisk.s.kaspersky-labs.com/updatable/krd.iso"
  "eset"        = "https://download.eset.com/com/eset/tools/recovery/rescue_live/latest/eset_sysrescue_live_enu.iso"
  "hirens"      = "https://www.hirensbootcd.org/files/HBCD_PE_x64.iso"
  "systemrescue"= "https://sourceforge.net/projects/systemrescuecd/files/sysresccd/11.01/systemrescue-11.01-amd64.iso/download"
  "kali"        = "https://cdimage.kali.org/kali-2024.3/kali-linux-2024.3-live-amd64.iso"
  "ubuntu"      = "https://releases.ubuntu.com/22.04.5/ubuntu-22.04.5-desktop-amd64.iso"
  "debian"      = "https://cdimage.debian.org/debian-cd/current-live/amd64/iso-hybrid/debian-live-12.7.0-amd64-standard.iso"
  "rescuezilla" = "https://github.com/rescuezilla/rescuezilla/releases/download/2.5.1/rescuezilla-2.5.1-64bit.jammy.iso"
}

Write-Host ""
Write-Host "BAIXANDO ARQUIVOS..." -ForegroundColor Yellow
Write-Host ""

# 3) Baixar Ventoy (Windows) e ISOs para Downloads\bootssd
$downloads = @()
foreach ($k in $urls.Keys) {
  $name = switch ($k) {
    "ventoy_zip"   { "ventoy-windows.zip" }
    "kaspersky"    { "krd.iso" }
    "eset"         { "eset_sysrescue_live.iso" }
    "hirens"       { "Hirens.BootCD.PE.x64.iso" }
    "systemrescue" { "systemrescue.iso" }
    "kali"         { "kali-linux-live-amd64.iso" }
    "ubuntu"       { "ubuntu-22.04.5-desktop-amd64.iso" }
    "debian"       { "debian-live-amd64-standard.iso" }
    "rescuezilla"  { "rescuezilla.iso" }
  }
  $dest = Join-Path $dl $name
  
  if (-not (Test-Path $dest)) {
    Write-Host "  [$k] Baixando..." -ForegroundColor Gray
    $ok = Download-File $urls[$k] $dest
    if (-not $ok) { 
      "`n- [ERRO] Falhou: $k -> $($urls[$k])" | Add-Content $log 
    } else {
      Write-Host "  [OK] $name baixado" -ForegroundColor Green
    }
  } else {
    Write-Host "  [OK] Ja existe: $name" -ForegroundColor DarkGreen
  }
  
  if (Test-Path $dest) { $downloads += $dest }
}

# 4) Instalar/atualizar Ventoy no disco selecionado
Write-Host ""
Write-Host "INSTALANDO VENTOY..." -ForegroundColor Yellow
Write-Host ""

$ventoyZip = Join-Path $dl 'ventoy-windows.zip'
if (-not (Test-Path $ventoyZip)) { 
  throw "Pacote do Ventoy nao encontrado em $ventoyZip" 
}

$temp = New-Item -ItemType Directory -Path (Join-Path $env:TEMP ("ventoy_" + [Guid]::NewGuid())) -Force
Expand-Zip $ventoyZip $temp.FullName

$ventoyExe = Get-ChildItem -Path $temp -Recurse -Filter 'Ventoy2Disk.exe' | Select-Object -First 1
if (-not $ventoyExe) { 
  throw "Ventoy2Disk.exe nao encontrado dentro do pacote" 
}

# Obter numero do disco fisico a partir da letra
$partition = Get-Partition | Where-Object { $_.DriveLetter -eq $TargetDriveLetter.TrimEnd(':') } | Select-Object -First 1
if (-not $partition) {
  throw "Nao foi possivel identificar a particao para $TargetDriveLetter"
}
$diskNumber = $partition.DiskNumber

Write-Host "[ATENCAO] O Ventoy sera instalado em $TargetDriveLetter (Disco $diskNumber)" -ForegroundColor Red
Write-Host "[ATENCAO] TODO O CONTEUDO DO DISCO SERA APAGADO!" -ForegroundColor Red
Write-Host ""
Write-Host "Pressione qualquer tecla para continuar ou Ctrl+C para cancelar..." -ForegroundColor Yellow
$null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')

Write-Host ""
Write-Host "  Instalando Ventoy... (isso pode demorar alguns minutos)" -ForegroundColor Cyan

# /I = instalacao, /r = modo automatico (non-GUI)
$ventoyArgs = "/i /r \\.\PhysicalDrive$diskNumber"
$process = Start-Process -FilePath $ventoyExe.FullName -ArgumentList $ventoyArgs -Wait -PassThru -NoNewWindow

if ($process.ExitCode -ne 0) {
  Write-Warning "Ventoy retornou codigo de saida: $($process.ExitCode). Verifique se a instalacao foi bem-sucedida."
}

Start-Sleep -Seconds 5

# 5) Descobrir particao 'Ventoy' (letra pode mudar apos a instalacao)
Write-Host ""
Write-Host "  Localizando particao Ventoy..." -ForegroundColor Cyan
$ventoyLetter = $null
$maxRetries = 10
for ($i = 0; $i -lt $maxRetries; $i++) {
  $ventoyLetter = Get-VolumeLetterByLabel 'Ventoy'
  if ($ventoyLetter) { break }
  Write-Host "  Aguardando sistema reconhecer o volume... ($($i+1)/$maxRetries)" -ForegroundColor Gray
  Start-Sleep -Seconds 2
}

if (-not $ventoyLetter) {
  Write-Warning "Nao consegui localizar volume 'Ventoy' por rotulo."
  Write-Host "Volumes disponiveis:" -ForegroundColor Yellow
  Get-Volume | Where-Object { $_.DriveLetter } | Format-Table DriveLetter, FileSystemLabel, Size, FileSystem
  
  $ventoyLetter = Read-Host "Digite a letra da unidade Ventoy (ex: F:)"
  if (-not (Test-Path $ventoyLetter)) {
    throw "Unidade $ventoyLetter nao encontrada"
  }
}

Write-Host "  [OK] Particao Ventoy encontrada: $ventoyLetter" -ForegroundColor Green

# 6) Copiar ISOs para a particao Ventoy
Write-Host ""
Write-Host "COPIANDO ISOs PARA $ventoyLetter..." -ForegroundColor Yellow
Write-Host ""

$isoFiles = $downloads | Where-Object { $_.ToLower().EndsWith('.iso') }
$isoCount = 0
foreach ($f in $isoFiles) {
  $isoCount++
  $fileName = Split-Path $f -Leaf
  $destPath = Join-Path $ventoyLetter $fileName
  
  Write-Host "  [$isoCount/$($isoFiles.Count)] Copiando $fileName..." -ForegroundColor Cyan
  
  try {
    Copy-Item $f -Destination $destPath -Force
    Write-Host "    [OK] Copiado" -ForegroundColor Green
  } catch {
    Write-Warning "    [ERRO] Erro ao copiar $fileName : $_"
  }
}

# 7) Criar ventoy.json com configuracao de persistencia
Write-Host ""
Write-Host "CONFIGURANDO PERSISTENCIA..." -ForegroundColor Yellow
Write-Host ""

$ventoyDir = Join-Path $ventoyLetter "ventoy"
New-Dir $ventoyDir

function New-BlankImg($path, $sizeGB) {
  if (Test-Path $path) { 
    Write-Host "  [OK] Imagem ja existe: $([IO.Path]::GetFileName($path))" -ForegroundColor DarkGreen
    return 
  }
  $bytes = [int64]$sizeGB * 1024 * 1024 * 1024
  Write-Host "  Criando imagem: $([IO.Path]::GetFileName($path)) ($sizeGB GB)..." -ForegroundColor Cyan
  
  try {
    $fs = [System.IO.File]::Create($path)
    $fs.SetLength($bytes)
    $fs.Close()
    Write-Host "    [OK] Criado" -ForegroundColor Green
  } catch {
    Write-Warning "    [ERRO] Erro ao criar imagem: $_"
  }
}

$kaliImg = Join-Path $ventoyDir "kali-persistence-$($KaliPersistGB)GB.img"
$ubuImg  = Join-Path $ventoyDir "ubuntu-persistence-$($UbuntuPersistGB)GB.img"
$debImg  = Join-Path $ventoyDir "debian-persistence-$($DebianPersistGB)GB.img"

New-BlankImg $kaliImg $KaliPersistGB
New-BlankImg $ubuImg  $UbuntuPersistGB
New-BlankImg $debImg  $DebianPersistGB

# Criar configuracao JSON do Ventoy
$ventoyConfig = @{
  control = @(
    @{ VTOY_DEFAULT_MENU_MODE = "list" }
    @{ VTOY_TREE_VIEW_MENU_STYLE = "1" }
    @{ VTOY_FILT_DOT_UNDERSCORE_FILE = "1" }
    @{ VTOY_DEFAULT_SEARCH_ROOT = "/" }
  )
  persistence = @(
    @{
      image = "/kali-linux-live-amd64.iso"
      backend = "persistence"
      autosel = 1
      hint = "Kali com persistencia (finalizar dentro do Kali)"
      persistence = @(
        @{ 
          path = "/ventoy/kali-persistence-$($KaliPersistGB)GB.img"
          autosel = 1 
        }
      )
    },
    @{
      image = "/ubuntu-22.04.5-desktop-amd64.iso"
      backend = "persistence"
      autosel = 1
      hint = "Ubuntu com persistencia (finalizar dentro do Ubuntu)"
      persistence = @(
        @{ 
          path = "/ventoy/ubuntu-persistence-$($UbuntuPersistGB)GB.img"
          autosel = 1 
        }
      )
    },
    @{
      image = "/debian-live-amd64-standard.iso"
      backend = "persistence"
      autosel = 1
      hint = "Debian Live com persistencia (finalizar dentro do Debian)"
      persistence = @(
        @{ 
          path = "/ventoy/debian-persistence-$($DebianPersistGB)GB.img"
          autosel = 1 
        }
      )
    }
  )
}

$ventoyJsonPath = Join-Path $ventoyLetter "ventoy\ventoy.json"
Write-Host "  Salvando configuracao: ventoy.json" -ForegroundColor Cyan

try {
  $ventoyConfig | ConvertTo-Json -Depth 6 | Set-Content -Path $ventoyJsonPath -Encoding UTF8
  Write-Host "  [OK] Configuracao salva" -ForegroundColor Green
} catch {
  Write-Warning "  [ERRO] Erro ao salvar configuracao: $_"
}

# 8) README no SSD
Write-Host ""
Write-Host "CRIANDO README..." -ForegroundColor Yellow
Write-Host ""

$readme = @"
===============================================================
                    BOOT SSD - Ventoy Multi-Boot
===============================================================

Este disco foi preparado com Ventoy. Para usar:
1. Configure sua BIOS/UEFI para dar boot por este dispositivo
2. Reinicie o computador
3. Escolha a ISO desejada no menu do Ventoy

===============================================================
ISOs INCLUIDAS
===============================================================

ANTIVIRUS E RESGATE:
  - Kaspersky Rescue Disk - Remocao de malware e virus
  - ESET SysRescue Live - Antivirus bootavel
  
FERRAMENTAS DE SISTEMA:
  - Hiren's Boot CD PE - Conjunto completo de ferramentas
  - SystemRescue - Recuperacao e manutencao de sistemas
  - Rescuezilla - Clone e backup de discos
  
LINUX LIVE (com persistencia):
  - Kali Linux - Testes de penetracao e seguranca
  - Ubuntu Desktop - Sistema completo
  - Debian Live - Sistema minimalista

===============================================================
PERSISTENCIA (Kali/Ubuntu/Debian)
===============================================================

Os arquivos .img foram criados em /ventoy/ mas ainda PRECISAM SER 
FORMATADOS na primeira vez que voce usar.

Para configurar a persistencia (exemplo com Kali):

1. De boot pelo Kali Linux
2. Abra um terminal e execute:

   sudo su
   lsblk
   # Identifique o dispositivo USB (ex: /dev/sdb)
   
   mkdir -p /mnt/persist
   losetup -fP /media/usb/ventoy/kali-persistence-4GB.img
   loopdev=$(losetup -J | jq -r '.loopdevices[-1].name')
   
   mkfs.ext4 -L persistence $loopdev
   mount $loopdev /mnt/persist
   echo "/ union" > /mnt/persist/persistence.conf
   umount /mnt/persist
   losetup -d $loopdev

3. Reinicie. Na proxima vez, suas alteracoes serao salvas!

Para Ubuntu e Debian, o processo e similar, ajustando o caminho 
do arquivo .img correspondente.

===============================================================
OBSERVACOES
===============================================================

- Este SSD tem duas particoes:
  - Uma pequena com o Ventoy (nao visivel no Windows)
  - Uma grande onde estao as ISOs (visivel como drive normal)
  
- Voce pode adicionar mais ISOs simplesmente copiando-as para
  a raiz desta particao
  
- Para atualizar o Ventoy, execute novamente o script ou use o
  VentoyGUI.exe da pasta de instalacao

- Mais informacoes: https://www.ventoy.net

===============================================================

Preparado em: $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')
"@

$readmePath = Join-Path $ventoyLetter 'README-BOOTSSD.txt'
Set-Content -Path $readmePath -Value $readme -Encoding UTF8
Write-Host "  [OK] README criado" -ForegroundColor Green

# 9) Relatorio
Write-Host ""
Write-Host "GERANDO RELATORIO..." -ForegroundColor Yellow
Write-Host ""

function Get-Sha256($path){ 
  try {
    return (Get-FileHash -Algorithm SHA256 -Path $path).Hash 
  } catch {
    return "ERRO"
  }
}

$report = @()
$report += "## Disco preparado: $TargetDriveLetter -> $ventoyLetter"
$report += ""
$report += "### ISOs copiadas:"
$report += ""

Get-ChildItem -Path $ventoyLetter -Filter *.iso -ErrorAction SilentlyContinue | ForEach-Object {
  $sha = Get-Sha256 $_.FullName
  $size = "{0:N2} GB" -f ($_.Length/1GB)
  $report += ("- **{0}** ($size)`n  SHA256: ``{1}``" -f $_.Name, $sha)
}

$report += ""
$report += "### Persistencia criada (imagens brutas):"
$report += ""

Get-ChildItem -Path $ventoyDir -Filter *.img -ErrorAction SilentlyContinue | ForEach-Object {
  $report += ("- **{0}**  ({1:N2} GB)" -f $_.Name, ($_.Length/1GB))
}

$report += ""
$report += "### Arquivo de configuracao:"
$report += ""
$report += "````json"
$report += (Get-Content $ventoyJsonPath -Raw -ErrorAction SilentlyContinue)
$report += "````"
$report += ""
$report += "---"
$report += "**Observacao:** As imagens de persistencia foram criadas mas ainda precisam"
$report += "ser formatadas dentro do sistema Linux correspondente. Veja o README-BOOTSSD.txt"
$report += "na raiz do disco para instrucoes detalhadas."

Write-Report -path $logFile -content ($report -join "`n")
Write-Host "  [OK] Relatorio salvo em: $logFile" -ForegroundColor Green

# Limpar arquivos temporarios
if (Test-Path $temp) {
  Remove-Item -Path $temp -Recurse -Force -ErrorAction SilentlyContinue
}

# 10) Finalizacao
Write-Host ""
Write-Host "================================================================" -ForegroundColor Green
Write-Host "                    [OK] FINALIZADO!" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor Green
Write-Host ""

Write-Host "Seu SSD Multi-Boot esta pronto!" -ForegroundColor White
Write-Host ""
Write-Host "Proximos passos:" -ForegroundColor Cyan
Write-Host "  1. Reinicie o computador" -ForegroundColor White
Write-Host "  2. Configure a BIOS para dar boot pelo SSD" -ForegroundColor White
Write-Host "  3. Escolha a ISO desejada no menu do Ventoy" -ForegroundColor White
Write-Host "  4. Leia o README-BOOTSSD.txt no disco para mais informacoes" -ForegroundColor White
Write-Host ""
Write-Host "  Relatorio completo: $logFile" -ForegroundColor Gray
Write-Host ""

# Abrir explorador no local
Start-Process explorer.exe -ArgumentList $ventoyLetter

Write-Host "Pressione qualquer tecla para sair..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')