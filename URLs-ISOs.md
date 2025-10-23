# 🔗 URLs das ISOs - Referência e Atualização

Este arquivo documenta todas as URLs utilizadas no script `bootssd.ps1` e como atualizá-las se necessário.

## 📅 Última Atualização: Outubro 2025

---

## 🔧 Ventoy

**Versão atual no script**: 1.0.99

**URL no script**:
```
https://github.com/ventoy/Ventoy/releases/download/v1.0.99/ventoy-1.0.99-windows.zip
```

**Como atualizar**:
1. Acesse: https://github.com/ventoy/Ventoy/releases
2. Encontre a versão mais recente para Windows
3. Copie o link do arquivo `ventoy-X.X.XX-windows.zip`
4. Substitua no script (linha ~103)

---

## 🦠 Kaspersky Rescue Disk

**URL no script**:
```
https://rescuedisk.s.kaspersky-labs.com/updatable/krd.iso
```

**Status**: ✅ URL permanente (sempre atualizada)

**Site oficial**: https://www.kaspersky.com/downloads/thank-you/free-rescue-disk

**Observação**: Esta URL aponta sempre para a versão mais recente, não requer atualização.

---

## 🛡️ ESET SysRescue Live

**URL no script**:
```
https://download.eset.com/com/eset/tools/recovery/rescue_live/latest/eset_sysrescue_live_enu.iso
```

**Status**: ✅ URL permanente (sempre atualizada)

**Site oficial**: https://www.eset.com/int/home/support/rescue-disk/

**Observação**: Esta URL aponta sempre para a versão mais recente, não requer atualização.

---

## 💿 Hiren's Boot CD PE

**Versão atual**: Link genérico

**URL no script**:
```
https://www.hirensbootcd.org/files/HBCD_PE_x64.iso
```

**Status**: ⚠️ VERIFICAR - Este link pode não ser direto

**Site oficial**: https://www.hirensbootcd.org/

**Como atualizar**:
1. Acesse o site oficial
2. Procure pela versão mais recente
3. O download geralmente é feito via links externos (ex: Mega, Google Drive)
4. **Recomendação**: Baixe manualmente e copie para a pasta bootssd

**Alternativas**:
- Algumas versões estão disponíveis em: https://archive.org/
- Verificar fóruns especializados para links atualizados

---

## 🔧 SystemRescue

**Versão atual no script**: 11.01

**URL no script**:
```
https://sourceforge.net/projects/systemrescuecd/files/sysresccd/11.01/systemrescue-11.01-amd64.iso/download
```

**Site oficial**: https://www.system-rescue.org/

**Como atualizar**:
1. Acesse: https://www.system-rescue.org/Download/
2. Encontre a versão mais recente
3. Copie o link do SourceForge
4. Substitua no script (linha ~106), mantendo `/download` no final

**Formato da URL**:
```
https://sourceforge.net/projects/systemrescuecd/files/sysresccd/[VERSÃO]/systemrescue-[VERSÃO]-amd64.iso/download
```

---

## 🐉 Kali Linux

**Versão atual no script**: 2024.3

**URL no script**:
```
https://cdimage.kali.org/kali-2024.3/kali-linux-2024.3-live-amd64.iso
```

**Site oficial**: https://www.kali.org/get-kali/

**Como atualizar**:
1. Acesse: https://cdimage.kali.org/
2. Entre na pasta da versão mais recente (ex: kali-2024.4, kali-2025.1)
3. Copie o link do arquivo `kali-linux-XXXX.X-live-amd64.iso`
4. Substitua no script (linha ~107)

**Formato da URL**:
```
https://cdimage.kali.org/kali-[ANO].[VERSÃO]/kali-linux-[ANO].[VERSÃO]-live-amd64.iso
```

**Observação**: Kali é atualizado trimestralmente (aproximadamente)

---

## 🐧 Ubuntu Desktop

**Versão atual no script**: 22.04.5 LTS

**URL no script**:
```
https://releases.ubuntu.com/22.04.5/ubuntu-22.04.5-desktop-amd64.iso
```

**Site oficial**: https://ubuntu.com/download/desktop

**Como atualizar**:
1. Acesse: https://releases.ubuntu.com/
2. Escolha a versão LTS mais recente (ex: 22.04, 24.04)
3. Entre na subpasta da versão
4. Copie o link do arquivo `ubuntu-XX.XX.X-desktop-amd64.iso`
5. Substitua no script (linha ~108)

**Formato da URL**:
```
https://releases.ubuntu.com/[VERSÃO]/ubuntu-[VERSÃO]-desktop-amd64.iso
```

**Versões LTS** (suporte de longo prazo):
- 22.04 LTS - Suportado até 2027
- 24.04 LTS - Suportado até 2029

---

## 🌀 Debian Live

**Versão atual no script**: 12.7.0

**URL no script**:
```
https://cdimage.debian.org/debian-cd/current-live/amd64/iso-hybrid/debian-live-12.7.0-amd64-standard.iso
```

**Site oficial**: https://www.debian.org/CD/live/

**Como atualizar**:
1. Acesse: https://cdimage.debian.org/debian-cd/current-live/amd64/iso-hybrid/
2. Procure pelo arquivo `debian-live-XX.X.X-amd64-standard.iso`
3. Copie o link completo
4. Substitua no script (linha ~109)

**Formato da URL**:
```
https://cdimage.debian.org/debian-cd/current-live/amd64/iso-hybrid/debian-live-[VERSÃO]-amd64-standard.iso
```

**Observação**: `current-live` sempre aponta para a versão estável mais recente

**Variantes disponíveis**:
- `standard.iso` - Mínimo (recomendado para boot)
- `xfce.iso` - Com interface gráfica XFCE
- `gnome.iso` - Com interface gráfica GNOME
- `kde.iso` - Com interface gráfica KDE
- `cinnamon.iso` - Com interface gráfica Cinnamon

---

## 💾 Rescuezilla

**Versão atual no script**: 2.5.1

**URL no script**:
```
https://github.com/rescuezilla/rescuezilla/releases/download/2.5.1/rescuezilla-2.5.1-64bit.jammy.iso
```

**Site oficial**: https://rescuezilla.com/

**Como atualizar**:
1. Acesse: https://github.com/rescuezilla/rescuezilla/releases
2. Encontre a versão mais recente
3. Baixe o arquivo que termina com `.jammy.iso` (baseado em Ubuntu 22.04)
4. Copie o link direto
5. Substitua no script (linha ~110)

**Formato da URL**:
```
https://github.com/rescuezilla/rescuezilla/releases/download/[VERSÃO]/rescuezilla-[VERSÃO]-64bit.jammy.iso
```

**Variantes**:
- `.jammy.iso` - Ubuntu 22.04 LTS (recomendado)
- `.focal.iso` - Ubuntu 20.04 LTS
- `.impish.iso` - Ubuntu 21.10

---

## 🔄 Como Atualizar URLs no Script

### Método 1: Editar manualmente

1. Abra o arquivo `bootssd.ps1` em um editor de texto
2. Localize a seção `$urls = @{` (aproximadamente linha 100-111)
3. Atualize a URL desejada
4. Salve o arquivo

### Método 2: Usando PowerShell

```powershell
# Exemplo: Atualizar Kali para versão 2024.4
$scriptPath = "C:\BootSSD\bootssd.ps1"
$content = Get-Content $scriptPath -Raw
$content = $content -replace 'kali-2024.3', 'kali-2024.4'
$content | Set-Content $scriptPath
```

---

## ✅ Verificar URLs

### Método rápido (PowerShell):

```powershell
# Testar uma URL
$url = "https://cdimage.kali.org/kali-2024.3/kali-linux-2024.3-live-amd64.iso"
try {
    $response = Invoke-WebRequest -Uri $url -Method Head -UseBasicParsing
    if ($response.StatusCode -eq 200) {
        Write-Host "✅ URL válida" -ForegroundColor Green
        Write-Host "Tamanho: $([math]::Round($response.Headers.'Content-Length'/1GB, 2)) GB"
    }
} catch {
    Write-Host "❌ URL inválida ou inacessível" -ForegroundColor Red
}
```

### Verificar todas as URLs:

```powershell
$urls = @{
  "Ventoy"      = "https://github.com/ventoy/Ventoy/releases/download/v1.0.99/ventoy-1.0.99-windows.zip"
  "Kaspersky"   = "https://rescuedisk.s.kaspersky-labs.com/updatable/krd.iso"
  "ESET"        = "https://download.eset.com/com/eset/tools/recovery/rescue_live/latest/eset_sysrescue_live_enu.iso"
  "SystemRescue"= "https://sourceforge.net/projects/systemrescuecd/files/sysresccd/11.01/systemrescue-11.01-amd64.iso/download"
  "Kali"        = "https://cdimage.kali.org/kali-2024.3/kali-linux-2024.3-live-amd64.iso"
  "Ubuntu"      = "https://releases.ubuntu.com/22.04.5/ubuntu-22.04.5-desktop-amd64.iso"
  "Debian"      = "https://cdimage.debian.org/debian-cd/current-live/amd64/iso-hybrid/debian-live-12.7.0-amd64-standard.iso"
  "Rescuezilla" = "https://github.com/rescuezilla/rescuezilla/releases/download/2.5.1/rescuezilla-2.5.1-64bit.jammy.iso"
}

foreach ($name in $urls.Keys) {
    Write-Host "`nTestando: $name" -ForegroundColor Cyan
    try {
        $response = Invoke-WebRequest -Uri $urls[$name] -Method Head -UseBasicParsing -TimeoutSec 10
        Write-Host "  ✅ OK" -ForegroundColor Green
    } catch {
        Write-Host "  ❌ FALHOU: $($_.Exception.Message)" -ForegroundColor Red
    }
}
```

---

## 📝 Notas Importantes

### URLs Permanentes (não requerem atualização frequente):
- ✅ Kaspersky Rescue Disk
- ✅ ESET SysRescue

### URLs com Versionamento (requerem atualização):
- 🔄 Ventoy
- 🔄 SystemRescue
- 🔄 Kali Linux
- 🔄 Ubuntu
- 🔄 Debian
- 🔄 Rescuezilla

### URLs Problemáticas:
- ⚠️ Hiren's Boot CD - Recomendado download manual

---

## 🆘 Em caso de links quebrados

Se um link não funcionar:

1. **Baixe manualmente** a ISO do site oficial
2. Salve na pasta: `%USERPROFILE%\Downloads\bootssd`
3. Renomeie conforme esperado pelo script:
   - Kaspersky: `krd.iso`
   - ESET: `eset_sysrescue_live.iso`
   - Hiren's: `Hirens.BootCD.PE.x64.iso`
   - SystemRescue: `systemrescue.iso`
   - Kali: `kali-linux-live-amd64.iso`
   - Ubuntu: `ubuntu-22.04.5-desktop-amd64.iso`
   - Debian: `debian-live-amd64-standard.iso`
   - Rescuezilla: `rescuezilla.iso`
4. Execute o script normalmente - ele detectará o arquivo e não tentará baixar novamente

---

## 📅 Calendário de Lançamentos (aproximado)

- **Kali Linux**: Trimestral (Mar, Jun, Set, Dez)
- **Ubuntu**: LTS a cada 2 anos (Abril dos anos pares)
- **Debian**: Estável a cada 2-3 anos
- **Ventoy**: Irregular (verificar GitHub)
- **SystemRescue**: Mensal
- **Rescuezilla**: Irregular

---

**Última revisão**: Outubro 2025  
**Próxima revisão recomendada**: Janeiro 2026

