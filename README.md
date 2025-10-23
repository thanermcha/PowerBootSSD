# 🚀 BootSSD - Criador de SSD Multi-Boot com Ventoy

[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blue.svg)](https://github.com/PowerShell/PowerShell)
[![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D6.svg)](https://www.microsoft.com/windows)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Ventoy](https://img.shields.io/badge/Ventoy-1.0.99-orange.svg)](https://www.ventoy.net)

Script PowerShell automatizado para criar um SSD/pendrive multi-boot profissional usando **Ventoy**, com ISOs de resgate, antivírus bootáveis e distribuições Linux com persistência.

---

## 📋 O que este projeto faz?

Este script automatiza completamente a criação de um **SSD/pendrive bootável multi-ISO**, incluindo:

### 🦠 Antivírus Bootáveis
- ✅ **Kaspersky Rescue Disk** - Remoção de malware
- ✅ **ESET SysRescue Live** - Antivírus bootável

### 🔧 Ferramentas de Sistema
- ✅ **Hiren's Boot CD PE** - Conjunto completo de ferramentas
- ✅ **SystemRescue** - Recuperação e manutenção
- ✅ **Rescuezilla** - Clone e backup de discos

### 🐧 Linux Live (com persistência de 4 GB)
- ✅ **Kali Linux** - Testes de segurança
- ✅ **Ubuntu Desktop** - Sistema completo
- ✅ **Debian Live** - Sistema minimalista

### 🎯 Funcionalidades
- ⚙️ Instalação automática do Ventoy
- ⬇️ Download automático de todas as ISOs (~15-20 GB)
- 📁 Cópia automática para o dispositivo
- 🔧 Configuração de persistência para Linux
- 📊 Relatório detalhado com hashes SHA256
- 🛡️ Validações e confirmações de segurança

---

## 📸 Preview

```
╔═══════════════════════════════════════════════════════════╗
║  BOOTSSD - Preparação de SSD Multi-Boot com Ventoy       ║
╚═══════════════════════════════════════════════════════════╝

✓ Disco alvo: E: (64.0 GB disponíveis)

📥 BAIXANDO ARQUIVOS...
  ✓ Ventoy baixado
  ✓ Kaspersky Rescue Disk baixado
  ✓ Kali Linux baixado
  [...]

⚙ INSTALANDO VENTOY...
  ✓ Ventoy instalado com sucesso

📁 COPIANDO ISOs...
  ✓ Todas as ISOs copiadas

✅ FINALIZADO!
```

---

## ⚡ Início Rápido

### 1️⃣ Download do Projeto
```powershell
# Clone o repositório
git clone https://github.com/SEU-USUARIO/bootssd.git
cd bootssd
```

Ou baixe o ZIP: [Download](https://github.com/SEU-USUARIO/bootssd/archive/refs/heads/main.zip)

### 2️⃣ Verificar Requisitos (Recomendado)
```powershell
# Execute como Administrador
.\verificar-requisitos.ps1
```

### 3️⃣ Executar o Script
```powershell
# Execute como Administrador
Set-ExecutionPolicy Bypass -Scope Process -Force
.\bootssd.ps1 -TargetDriveLetter "E:"  # Ajuste a letra do seu dispositivo!
```

### 4️⃣ Aguardar (30-90 minutos)

---

## 📋 Requisitos

- **Windows 10/11** (64-bit)
- **PowerShell 5.1+** (já incluído no Windows)
- **Acesso à Internet** (banda larga recomendada)
- **20 GB livres** no disco C: (para downloads temporários)
- **SSD/Pendrive de 32 GB ou mais** (recomendado 64 GB)
- **Privilégios de Administrador**

---

## ⚠️ Avisos Importantes

- 🔴 **TODO O CONTEÚDO DO DISPOSITIVO SERÁ APAGADO!** Faça backup primeiro!
- 🔴 Execute sempre como **Administrador**
- 🔴 Processo pode demorar **30-90 minutos** (dependendo da internet)
- 🔴 Não remova o dispositivo durante a execução

---

## 📚 Documentação

| Arquivo | Descrição |
|---------|-----------|
| [LEIA-ME-PRIMEIRO.txt](LEIA-ME-PRIMEIRO.txt) | 📄 Visão geral do projeto e início rápido |
| [INICIO-RAPIDO.txt](INICIO-RAPIDO.txt) | 🚀 Guia de início rápido com checklist |
| [SOLUCAO-DE-PROBLEMAS.md](SOLUCAO-DE-PROBLEMAS.md) | 🔧 Guia completo de troubleshooting |
| [URLs-ISOs.md](URLs-ISOs.md) | 🔗 Referência de URLs e como atualizar |
| [GITHUB-SETUP.md](GITHUB-SETUP.md) | 📤 Como fazer push para o GitHub |
| [RELATORIO-ANALISE.md](RELATORIO-ANALISE.md) | 📊 Relatório técnico de análise |

---

## 🎯 Uso

### Opções do Script

```powershell
# Uso básico
.\bootssd.ps1 -TargetDriveLetter "E:"

# Personalizar persistência
.\bootssd.ps1 -TargetDriveLetter "E:" `
              -KaliPersistGB 8 `
              -UbuntuPersistGB 8 `
              -DebianPersistGB 4
```

### Parâmetros

| Parâmetro | Padrão | Descrição |
|-----------|--------|-----------|
| `-TargetDriveLetter` | E: | Letra do dispositivo alvo |
| `-KaliPersistGB` | 4 | Tamanho da persistência do Kali (GB) |
| `-UbuntuPersistGB` | 4 | Tamanho da persistência do Ubuntu (GB) |
| `-DebianPersistGB` | 4 | Tamanho da persistência do Debian (GB) |

---

## 🔧 O que o Script Faz?

1. ✅ Verifica privilégios e requisitos
2. ⬇️ Baixa Ventoy e todas as ISOs
3. ⚙️ Instala Ventoy no dispositivo (formata!)
4. 📁 Copia ISOs para o dispositivo
5. 🔧 Cria imagens de persistência (4 GB cada)
6. 📝 Configura Ventoy com persistência
7. 📄 Cria README no dispositivo
8. 📊 Gera relatório detalhado
9. 🎉 Abre o Explorer no dispositivo

---

## 🖥️ Como Usar o SSD Criado

1. **Configure a BIOS/UEFI** para dar boot pelo USB
2. **Reinicie** o computador
3. **Escolha a ISO** desejada no menu do Ventoy
4. **Use** a ferramenta selecionada

### Configurar Persistência (Primeira Vez)

Para sistemas Linux com persistência, siga as instruções no arquivo `README-BOOTSSD.txt` no dispositivo ou consulte a [documentação completa](LEIA-ME-PRIMEIRO.txt).

---

## 📊 Estatísticas do Projeto

- 📦 **2 Scripts PowerShell** (800+ linhas)
- 📚 **6 Documentos** completos
- 💾 **9 ISOs** incluídas
- 🔧 **3 Sistemas** com persistência
- 📝 **2.500+ linhas** de código e documentação

---

## 🔐 Segurança

- ✅ **Código open source** - revise antes de usar
- ✅ **Downloads oficiais** - apenas de sites originais
- ✅ **Hashes SHA256** - verificação de integridade
- ✅ **Sem coleta de dados** - privacidade garantida
- ✅ **Confirmações** - antes de ações destrutivas

---

## 🤝 Contribuições

Contribuições são bem-vindas! Se você encontrou um bug ou tem uma sugestão:

1. 🐛 Abra uma [Issue](../../issues)
2. 🔀 Faça um Fork do projeto
3. 🌿 Crie uma branch: `git checkout -b minha-feature`
4. 💾 Commit suas mudanças: `git commit -m 'Adiciona feature X'`
5. 📤 Push para a branch: `git push origin minha-feature`
6. 🎉 Abra um Pull Request

---

## 📝 Roadmap

- [ ] Suporte para mais distribuições Linux
- [ ] Interface gráfica (GUI) opcional
- [ ] Download paralelo de ISOs
- [ ] Verificação automática de updates das ISOs
- [ ] Suporte para temas personalizados do Ventoy
- [ ] Script de atualização automática

---

## ❓ FAQ

<details>
<summary><b>Posso adicionar mais ISOs depois?</b></summary>
Sim! Basta copiar arquivos .iso para a raiz do dispositivo.
</details>

<details>
<summary><b>Funciona em Mac/Linux?</b></summary>
A criação só funciona no Windows. O boot funciona em qualquer sistema.
</details>

<details>
<summary><b>Posso usar um HD externo?</b></summary>
Sim, mas TODO O CONTEÚDO será apagado!
</details>

<details>
<summary><b>E se um download falhar?</b></summary>
Execute o script novamente. Ele pula downloads já concluídos.
</details>

<details>
<summary><b>Como atualizar as ISOs?</b></summary>
Consulte o arquivo [URLs-ISOs.md](URLs-ISOs.md) para instruções.
</details>

---

## 🆘 Problemas?

1. 📖 Consulte [SOLUCAO-DE-PROBLEMAS.md](SOLUCAO-DE-PROBLEMAS.md)
2. 🔍 Execute `.\verificar-requisitos.ps1`
3. 💬 Abra uma [Issue](../../issues)

---

## 📜 Licença

Este projeto está licenciado sob a [Licença MIT](LICENSE) - veja o arquivo LICENSE para detalhes.

---

## 🌟 Star o Projeto!

Se este projeto foi útil para você, considere dar uma ⭐ no repositório!

---

## 🔗 Links Úteis

### Projetos Relacionados
- [Ventoy](https://www.ventoy.net) - Boot multi-ISO
- [Kali Linux](https://www.kali.org) - Penetration testing
- [SystemRescue](https://www.system-rescue.org) - System recovery

### Documentação
- [PowerShell Docs](https://docs.microsoft.com/powershell/)
- [Ventoy Docs](https://www.ventoy.net/en/doc_start.html)
- [Git Docs](https://git-scm.com/doc)

---

## 👥 Autor

**BootSSD Project** - *Projeto inicial* - 2025

---

## 🙏 Agradecimentos

- [Ventoy](https://www.ventoy.net) - Pelo excelente software de multi-boot
- Comunidades do Kali, Ubuntu e Debian - Pelas distribuições
- Kaspersky, ESET, Hiren's - Pelas ferramentas de resgate
- Comunidade PowerShell - Pela linguagem incrível

---

<div align="center">

**Desenvolvido com ❤️ para a comunidade de TI**

[⬆ Voltar ao topo](#-bootssd---criador-de-ssd-multi-boot-com-ventoy)

</div>
