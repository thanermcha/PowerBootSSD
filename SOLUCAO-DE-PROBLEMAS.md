# 🔧 Solução de Problemas - BOOTSSD

Este guia ajuda a resolver problemas comuns durante a execução do script.

---

## 🚫 Erros de Execução do PowerShell

### ❌ "Não é possível carregar o arquivo porque a execução de scripts foi desabilitada"

**Causa**: Política de execução do PowerShell está restritiva.

**Solução**:
```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
```

Ou execute diretamente:
```powershell
powershell -ExecutionPolicy Bypass -File .\bootssd.ps1 -TargetDriveLetter "E:"
```

---

### ❌ "Acesso negado" ou "Unauthorized Access"

**Causa**: Script não está sendo executado com privilégios de administrador.

**Solução**:
1. Feche o PowerShell
2. Clique com botão direito no PowerShell
3. Selecione "Executar como Administrador"
4. Execute o script novamente

O script tentará se auto-elevar, mas em alguns casos pode falhar.

---

### ❌ "O termo 'XXX' não é reconhecido como nome de cmdlet"

**Causa**: Versão antiga do PowerShell ou cmdlet não disponível.

**Solução**:
```powershell
# Verificar versão do PowerShell
$PSVersionTable.PSVersion

# Se for menor que 5.1, atualize o PowerShell
# Windows 10/11 geralmente já tem a versão adequada
```

Para atualizar: https://aka.ms/powershell

---

## 💾 Erros de Disco

### ❌ "Letra de unidade inválida: X:"

**Causa**: O dispositivo não está conectado ou a letra está incorreta.

**Solução**:
```powershell
# Listar todos os volumes
Get-Volume

# Ou listar apenas removíveis
Get-Volume | Where-Object { $_.DriveType -eq 'Removable' }

# Identificar a letra correta e executar novamente
.\bootssd.ps1 -TargetDriveLetter "F:"  # Ajuste conforme necessário
```

---

### ❌ "Não foi possível identificar a partição"

**Causa**: Disco pode ter problemas de formatação ou estrutura.

**Solução**:
1. Abra o Gerenciamento de Disco (diskmgmt.msc)
2. Identifique o disco
3. Se necessário, formate-o como NTFS ou exFAT
4. Certifique-se de que tem uma letra atribuída
5. Execute o script novamente

---

### ❌ "Espaço insuficiente no disco"

**Causa**: SSD/pendrive muito pequeno ou já ocupado.

**Solução**:
- Use um dispositivo de **pelo menos 32 GB** (recomendado 64 GB)
- Se o dispositivo já tem arquivos, faça backup e formate-o
- Reduza o tamanho das imagens de persistência:
  ```powershell
  .\bootssd.ps1 -TargetDriveLetter "E:" -KaliPersistGB 2 -UbuntuPersistGB 2 -DebianPersistGB 2
  ```

---

## 🌐 Erros de Download

### ❌ "Falha no download: [URL]"

**Causa**: Problema de conexão, link desatualizado ou site temporariamente indisponível.

**Soluções**:

#### Opção 1: Tentar novamente
Execute o script novamente. Ele pulará downloads já concluídos.

#### Opção 2: Download manual
1. Baixe a ISO manualmente do site oficial
2. Salve em: `%USERPROFILE%\Downloads\bootssd`
3. Renomeie conforme esperado:
   - Kaspersky: `krd.iso`
   - ESET: `eset_sysrescue_live.iso`
   - Hiren's: `Hirens.BootCD.PE.x64.iso`
   - SystemRescue: `systemrescue.iso`
   - Kali: `kali-linux-live-amd64.iso`
   - Ubuntu: `ubuntu-22.04.5-desktop-amd64.iso`
   - Debian: `debian-live-amd64-standard.iso`
   - Rescuezilla: `rescuezilla.iso`
4. Execute o script novamente

#### Opção 3: Atualizar URL
Consulte `URLs-ISOs.md` para instruções de como atualizar URLs desatualizadas.

#### Opção 4: Usar proxy
Se sua rede requer proxy:
```powershell
# Configurar proxy para a sessão
$proxy = "http://seu-proxy:porta"
[System.Net.WebRequest]::DefaultWebProxy = New-Object System.Net.WebProxy($proxy)

# Executar o script
.\bootssd.ps1 -TargetDriveLetter "E:"
```

---

### ❌ "Timeout" durante o download

**Causa**: Download muito lento ou interrompido.

**Solução**:
- Verifique sua conexão de internet
- Tente em horário de menor tráfego
- Baixe manualmente (veja acima)
- Use um gerenciador de downloads (IDM, Free Download Manager, etc.)

---

## 🔧 Erros do Ventoy

### ❌ "Ventoy2Disk.exe não encontrado dentro do pacote"

**Causa**: Arquivo ZIP do Ventoy corrompido ou incompleto.

**Solução**:
```powershell
# Deletar arquivo corrompido
Remove-Item "$env:USERPROFILE\Downloads\bootssd\ventoy-windows.zip" -Force

# Executar o script novamente para re-baixar
.\bootssd.ps1 -TargetDriveLetter "E:"
```

Ou baixe manualmente:
1. Acesse: https://github.com/ventoy/Ventoy/releases
2. Baixe `ventoy-X.X.XX-windows.zip`
3. Salve em: `%USERPROFILE%\Downloads\bootssd\ventoy-windows.zip`
4. Execute o script

---

### ❌ "Ventoy retornou código de saída: X"

**Causa**: Instalação do Ventoy falhou.

**Possíveis causas e soluções**:

**Código 1**: Disco pode estar em uso
- Feche todas as janelas do Explorer no disco
- Desmonte partições montadas
- Tente novamente

**Código 2**: Dispositivo protegido contra gravação
- Remova proteção física (chave no pendrive)
- Desative proteção de software no Windows

**Código 3**: Dispositivo não suportado
- Tente outro SSD/pendrive
- Verifique se é USB 2.0 ou 3.0 (ambos devem funcionar)

**Solução geral**:
```powershell
# Verificar processos usando o disco
# No PowerShell como Admin:
$letra = "E"  # Ajuste conforme necessário
Get-Process | Where-Object { $_.Path -like "$letra*" }

# Forçar desmontagem (CUIDADO!)
# diskpart
# list volume
# select volume X  (número do volume)
# remove letter=E
# exit
```

---

### ❌ "Não consegui localizar volume 'Ventoy' por rótulo"

**Causa**: Ventoy foi instalado mas o Windows não reconheceu imediatamente.

**Solução**:
O script perguntará a letra. Para identificar:
```powershell
# Listar todos os volumes
Get-Volume | Format-Table DriveLetter, FileSystemLabel, Size

# Procure por:
# - Volume grande (próximo ao tamanho do seu dispositivo)
# - Sistema de arquivos: exFAT ou NTFS
# - Pode ter o label "Ventoy" ou estar sem label
```

Digite a letra quando solicitado.

---

## 📁 Erros de Cópia de Arquivos

### ❌ "Erro ao copiar [arquivo].iso"

**Causa**: Espaço insuficiente, arquivo corrompido ou disco com erro.

**Solução**:

1. **Verificar espaço**:
```powershell
Get-Volume | Where-Object { $_.DriveLetter -eq 'E' }  # Ajuste a letra
```

2. **Verificar integridade do disco**:
```powershell
# Como Admin
chkdsk E: /F  # Ajuste a letra
```

3. **Excluir ISO problemática e copiar manualmente**:
```powershell
# Copiar manualmente
Copy-Item "C:\Users\Você\Downloads\bootssd\kali-linux-live-amd64.iso" "E:\" -Force
```

---

## 🔐 Erros de Permissão

### ❌ "Acesso ao caminho XXX foi negado"

**Causa**: Sem permissões adequadas ou arquivo em uso.

**Solução**:
```powershell
# 1. Verificar se é admin
$currentUser = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
$isAdmin = $currentUser.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
Write-Host "É Admin? $isAdmin"

# 2. Tomar propriedade do arquivo/pasta (se necessário)
takeown /F "caminho\do\arquivo" /R /D Y
icacls "caminho\do\arquivo" /grant Administrators:F /T

# 3. Fechar processos que possam estar usando o arquivo
# Task Manager → Detalhes → Procurar processos relacionados
```

---

## 🧪 Erros de Configuração

### ❌ "Erro ao criar imagem: [arquivo].img"

**Causa**: Espaço insuficiente no dispositivo.

**Solução**:
1. Reduza o tamanho das imagens de persistência:
```powershell
.\bootssd.ps1 -TargetDriveLetter "E:" -KaliPersistGB 2 -UbuntuPersistGB 2 -DebianPersistGB 2
```

2. Ou não use persistência (edite o script, comentando as linhas 173-175)

---

### ❌ "Erro ao salvar configuração: ventoy.json"

**Causa**: Disco cheio, somente leitura ou corrompido.

**Solução**:
```powershell
# Verificar se o disco está somente leitura
Get-Volume -DriveLetter E | Format-List *

# Remover atributo somente leitura se necessário
attrib -R E:\ventoy\ventoy.json

# Criar manualmente
New-Item -Path "E:\ventoy" -ItemType Directory -Force
# Copie o conteúdo do ventoy.json do relatório e salve manualmente
```

---

## 🖥️ Problemas de Boot

### ❌ Computador não dá boot pelo SSD

**Causa**: Configuração da BIOS/UEFI ou boot seguro.

**Solução**:

1. **Entrar na BIOS/UEFI**:
   - Reinicie e pressione F2, F12, DEL ou ESC (varia por fabricante)

2. **Configurar boot**:
   - Procure opções: "Boot", "Boot Order", "Boot Priority"
   - Mova o dispositivo USB para o topo da lista
   - Salve (geralmente F10)

3. **Desabilitar Secure Boot** (se necessário):
   - Procure: "Security" → "Secure Boot"
   - Mude para "Disabled"
   - Salve e reinicie

4. **Modo UEFI vs Legacy**:
   - Ventoy funciona em ambos
   - Se não aparecer, tente alternar entre UEFI e Legacy/CSM

---

### ❌ Menu do Ventoy não aparece

**Causa**: Instalação incorreta ou dispositivo não configurado corretamente.

**Solução**:

1. **Verificar instalação**:
   - Conecte o SSD em outro computador
   - Verifique se há dois volumes: um pequeno (Ventoy Boot) e um grande (Ventoy)
   - As ISOs devem estar no volume grande

2. **Reinstalar Ventoy manualmente**:
   - Baixe Ventoy: https://github.com/ventoy/Ventoy/releases
   - Extraia e execute `Ventoy2Disk.exe`
   - Selecione o dispositivo e clique "Install"

---

## 🔍 Verificação de Integridade

### Verificar ISOs baixadas

```powershell
# Calcular SHA256 de uma ISO
Get-FileHash -Algorithm SHA256 -Path "caminho\para\arquivo.iso"

# Compare com os hashes oficiais dos sites
```

### Verificar estrutura do disco

```powershell
# Listar conteúdo
Get-ChildItem E:\ -Recurse  # Ajuste a letra

# Deve conter:
# - Arquivos .iso na raiz
# - Pasta /ventoy/ com:
#   - ventoy.json
#   - Arquivos .img (persistência)
# - README-BOOTSSD.txt
```

---

## 📊 Logs e Diagnóstico

### Onde encontrar logs:

1. **Relatório de instalação**:
   ```
   %USERPROFILE%\Downloads\bootssd\_relatorio_instalacao.md
   ```

2. **Logs do PowerShell**:
   - Se habilitado: `$env:USERPROFILE\Documents\PowerShell\`

3. **Event Viewer do Windows**:
   - `eventvwr.msc`
   - Procure em: "Windows Logs" → "Application"

### Modo de depuração:

Execute o script com mais informações:
```powershell
$VerbosePreference = "Continue"
$DebugPreference = "Continue"
.\bootssd.ps1 -TargetDriveLetter "E:" -Verbose
```

---

## 🆘 Última Alternativa: Processo Manual

Se o script continuar falhando, faça manualmente:

1. **Instalar Ventoy**:
   - Baixe de: https://github.com/ventoy/Ventoy/releases
   - Execute `Ventoy2Disk.exe`
   - Selecione o dispositivo e clique "Install"

2. **Baixar ISOs**:
   - Consulte `URLs-ISOs.md` para links
   - Baixe as ISOs desejadas

3. **Copiar ISOs**:
   - Copie todos os arquivos .iso para a raiz do dispositivo Ventoy

4. **Configurar persistência** (opcional):
   - Crie arquivos .img manualmente
   - Crie o arquivo `ventoy.json` (veja exemplo no README.md)

---

## 📞 Suporte Adicional

### Comunidades úteis:

- **Ventoy**: https://forums.ventoy.net/
- **Reddit**: r/sysadmin, r/techsupport
- **Stack Overflow**: https://stackoverflow.com/

### Documentação oficial:

- **Ventoy**: https://www.ventoy.net/en/doc_start.html
- **PowerShell**: https://docs.microsoft.com/powershell/

---

## ✅ Checklist de Problemas Resolvidos

Antes de pedir ajuda, verifique se tentou:

- [ ] Executar como Administrador
- [ ] Verificar letra do dispositivo (Get-Volume)
- [ ] Dispositivo tem pelo menos 32 GB
- [ ] Conexão de internet estável
- [ ] Pelo menos 20 GB livres no C:
- [ ] Antivírus não está bloqueando
- [ ] Firewall permite conexões
- [ ] PowerShell 5.1 ou superior
- [ ] Tentou em outro computador (se possível)
- [ ] Leu a mensagem de erro completa

---

**Última atualização**: Outubro 2025

