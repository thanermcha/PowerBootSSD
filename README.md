# 🚀 BOOTSSD - Criador de SSD Multi-Boot

Este script automatiza a criação de um SSD/pendrive bootável multi-ISO usando o **Ventoy**.

## 📋 O que faz este script?

1. ✅ Instala o **Ventoy** no disco selecionado (apaga todo o conteúdo!)
2. ⬇️ Baixa automaticamente as seguintes ISOs:
   - **Kaspersky Rescue Disk** - Antivírus bootável
   - **ESET SysRescue** - Ferramenta de recuperação
   - **Hiren's Boot CD PE** - Conjunto de ferramentas
   - **SystemRescue** - Sistema de recuperação Linux
   - **Kali Linux** - Testes de segurança (com persistência)
   - **Ubuntu Desktop** - Sistema completo (com persistência)
   - **Debian Live** - Sistema minimalista (com persistência)
   - **Rescuezilla** - Clone e backup de discos
3. 📁 Copia todas as ISOs para o SSD
4. 🔧 Configura persistência de dados para Kali/Ubuntu/Debian (4GB cada)
5. 📄 Gera relatório completo da instalação

## ⚠️ Requisitos

- **Windows 10/11** (64-bit)
- **PowerShell 5.1+** (já vem no Windows)
- **Acesso à Internet** (para baixar ISOs - ~15-20 GB total)
- **Privilégios de Administrador**
- **SSD/Pendrive de 32 GB ou mais** (recomendado 64 GB)
- **Espaço em disco** para downloads (~15-20 GB em Downloads\bootssd)

## 📝 Como usar

### Passo 1: Preparação

1. **Conecte seu SSD/pendrive** ao computador
2. **Anote a letra da unidade** (ex: E:, F:, G:)
   - Abra o Explorador de Arquivos para verificar
   - ⚠️ **ATENÇÃO**: Todo o conteúdo será apagado!
3. **Faça backup** de dados importantes do dispositivo

### Passo 2: Executar o script

Abra o **PowerShell como Administrador**:
- Pressione `Win + X` e escolha "Windows PowerShell (Admin)" ou "Terminal (Admin)"

Navegue até a pasta do script:
```powershell
cd C:\BootSSD
```

Execute o script:
```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
.\bootssd.ps1 -TargetDriveLetter "E:"
```

> **Substitua "E:" pela letra correta do seu dispositivo!**

### Passo 3: Aguardar

O script irá:
- ⬇️ Baixar todas as ISOs (~15-20 GB) - pode demorar bastante
- ⚙️ Instalar o Ventoy no dispositivo
- 📁 Copiar as ISOs para o dispositivo
- 🔧 Configurar persistência
- 📊 Gerar relatório

**Tempo estimado**: 30-90 minutos (depende da velocidade da sua internet)

## 🎛️ Opções Avançadas

Você pode personalizar os tamanhos das imagens de persistência:

```powershell
.\bootssd.ps1 -TargetDriveLetter "E:" -KaliPersistGB 8 -UbuntuPersistGB 8 -DebianPersistGB 4
```

Parâmetros disponíveis:
- `-TargetDriveLetter` - Letra do disco (padrão: E:)
- `-KaliPersistGB` - Tamanho da persistência do Kali em GB (padrão: 4)
- `-UbuntuPersistGB` - Tamanho da persistência do Ubuntu em GB (padrão: 4)
- `-DebianPersistGB` - Tamanho da persistência do Debian em GB (padrão: 4)

## 🎯 Como usar o SSD criado

### Dar boot pelo SSD

1. **Reinicie** o computador
2. Entre na **BIOS/UEFI** (geralmente F2, F12, DEL ou ESC durante a inicialização)
3. Configure para dar **boot** pelo SSD/pendrive
4. Salve e reinicie

### Menu do Ventoy

Você verá um menu com todas as ISOs disponíveis. Use as setas para navegar e Enter para selecionar.

### Persistência (Kali/Ubuntu/Debian)

As imagens de persistência já foram criadas, mas precisam ser formatadas na **primeira vez** que você usar cada sistema.

#### Configurar persistência no Kali Linux:

1. Dê boot pelo Kali
2. Abra um terminal
3. Execute:

```bash
sudo su
lsblk  # Identifique o dispositivo USB

# Montar a partição Ventoy (geralmente /dev/sdb1 ou similar)
mkdir -p /media/usb
mount /dev/sdb1 /media/usb  # Ajuste sdb1 conforme necessário

# Configurar a imagem de persistência
mkdir -p /mnt/persist
losetup -fP /media/usb/ventoy/kali-persistence-4GB.img
loopdev=$(losetup -J | jq -r '.loopdevices[-1].name')

# Formatar e configurar
mkfs.ext4 -L persistence $loopdev
mount $loopdev /mnt/persist
echo "/ union" > /mnt/persist/persistence.conf
umount /mnt/persist
losetup -d $loopdev

# Desmontar e reiniciar
umount /media/usb
reboot
```

4. Na próxima inicialização, suas alterações serão salvas automaticamente!

> O processo é similar para Ubuntu e Debian. Ajuste o caminho do arquivo .img.

## 📊 Relatório

Após a execução, você encontrará:
- **Relatório completo**: `%USERPROFILE%\Downloads\bootssd\_relatorio_instalacao.md`
- **README no SSD**: Arquivo `README-BOOTSSD.txt` na raiz do dispositivo

## 🔧 Verificação de Links

As URLs das ISOs foram atualizadas para Outubro de 2025. Se algum link falhar:

1. Verifique o arquivo de log em `Downloads\bootssd\_relatorio_instalacao.md`
2. Baixe manualmente a ISO do site oficial
3. Copie para a raiz do dispositivo Ventoy

### Sites oficiais:

- **Ventoy**: https://www.ventoy.net
- **Kaspersky**: https://www.kaspersky.com/downloads/thank-you/free-rescue-disk
- **ESET**: https://www.eset.com/int/home/support/rescue-disk/
- **Hiren's Boot CD**: https://www.hirensbootcd.org/
- **SystemRescue**: https://www.system-rescue.org/
- **Kali Linux**: https://www.kali.org/get-kali/
- **Ubuntu**: https://ubuntu.com/download/desktop
- **Debian**: https://www.debian.org/CD/live/
- **Rescuezilla**: https://rescuezilla.com/

## ❓ Problemas Comuns

### "Ventoy2Disk.exe não encontrado"
- Verifique se o download do Ventoy completou corretamente
- Baixe manualmente de https://github.com/ventoy/Ventoy/releases

### "Falha no download"
- Verifique sua conexão com a internet
- Alguns sites podem estar temporariamente indisponíveis
- Baixe manualmente e copie para `%USERPROFILE%\Downloads\bootssd`

### "Disco não encontrado"
- Verifique se o dispositivo está conectado
- Confirme a letra da unidade no Explorador de Arquivos
- Execute `Get-Volume` no PowerShell para listar unidades

### Script não executa
```powershell
# Permitir execução de scripts
Set-ExecutionPolicy Bypass -Scope Process -Force

# Verificar versão do PowerShell (deve ser 5.1+)
$PSVersionTable.PSVersion
```

## 🛡️ Segurança

- O script **não coleta** nem **envia** dados
- Todas as ISOs são baixadas dos **sites oficiais**
- O código é **open source** - você pode revisar antes de executar
- Recomendado verificar os **hashes SHA256** das ISOs no relatório

## 📜 Licença

Este script é fornecido "como está", sem garantias. Use por sua conta e risco.

## 🤝 Contribuições

Encontrou um problema ou tem sugestões? Contribuições são bem-vindas!

---

**Desenvolvido com ❤️ para a comunidade de TI**

**Versão**: 1.0  
**Data**: Outubro 2025

