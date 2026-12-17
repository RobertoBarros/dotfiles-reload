# Dotfiles para macOS

Configuração pessoal para preparar um Mac como ambiente de desenvolvimento, com foco em Ruby, JavaScript, Python e produtividade no terminal. O projeto centraliza preferências de shell, terminais, editor, Git e gerenciamento de janelas, permitindo recriar o ambiente com um único script.

> Este repositório contém preferências pessoais e deve ser revisado antes da instalação, principalmente a identidade do Git, a configuração SSH e os atalhos do OmniWM.

## Atalhos rápidos

### OmniWM

Com o Hyperkey configurado para enviar `Control+Option+Command`, os atalhos em [`omniwm/init.luau`](omniwm/init.luau) focam a janela usada mais recentemente ou abrem o app. Use `Caps+C` para Chrome, `F` para Finder, `G` para Gmail, `H` para ChatGPT, `K` para Slack, `M` para Google Meet, `S` para Spotify, `T` para Herdr, `V` para VS Code, `W` para WhatsApp, `X` para X e `Y` para YouTube. `Caps+Shift+C` abre o Chrome como convidado e `Caps+L` abre ou seleciona a aba de `localhost:3000`.

Estes são os atalhos de fábrica. Para ver ou mudar os atalhos ativos, abra **Settings → Keyboard Shortcuts** pelo ícone do OmniWM na barra de menus.

| Atalho | Ação |
| --- | --- |
| `Option+Setas` | Move o foco entre as janelas |
| `Option+Shift+Setas` | Move a janela em foco |
| `Option+1` a `Option+9` | Alterna entre os workspaces |
| `Option+Shift+O` | Abre a visão geral |

### WezTerm

| Atalho           | Ação                                 |
| ---------------- | ------------------------------------ |
| `Cmd+Option+←/→` | Alterna entre as abas                |
| `Cmd+D`          | Divide o painel horizontalmente      |
| `Cmd+Shift+D`    | Divide o painel verticalmente        |
| `Shift+Setas`    | Move o foco entre os painéis         |
| `Cmd+W`          | Fecha o painel atual sem confirmação |
| `Cmd+K`          | Limpa o histórico e a área visível   |
| `Cmd+F`          | Pesquisa no terminal                 |

### cmux

| Atalho              | Ação                                   |
| ------------------- | -------------------------------------- |
| `Cmd+Control+Setas` | Move o foco entre os painéis           |
| `Cmd+Option+↑/↓`    | Alterna entre as abas da barra lateral |
| `Cmd+Option+←/→`    | Alterna entre as superfícies           |

## O que o instalador faz

Ao executar [`install.sh`](install.sh), o script:

1. verifica se as dependências necessárias para o alvo escolhido estão disponíveis;
2. instala ferramentas de linha de comando, aplicativos e fontes pelo Homebrew;
3. instala e define versões globais de Ruby, Node.js, Yarn e Python pelo Mise;
4. aplica preferências do macOS, configura exclusões do Time Machine e lista as pastas a excluir do Spotlight;
5. instala as extensões listadas em [`visual-studio-code/extensions.txt`](visual-studio-code/extensions.txt);
6. cria links simbólicos entre este repositório e os arquivos de configuração no diretório pessoal;
7. abre o OmniWM e registra sua abertura no login em Macs compatíveis;
8. reinicia a sessão atual do Zsh.

## Softwares instalados

### Ferramentas e aplicativos via Homebrew

| Grupo                      | Software                                         | Objetivo                                                                               |
| -------------------------- | ------------------------------------------------ | -------------------------------------------------------------------------------------- |
| Dependências de compilação | `openssl`, `libyaml`, `pkg-config`               | Bibliotecas e metadados usados na compilação de runtimes e pacotes, especialmente Ruby |
| Terminal e navegação       | `eza`, `yazi`, `fzf`                             | Listagem moderna de arquivos, gerenciador de arquivos no terminal e busca interativa   |
| Git                        | `lazygit`                                        | Interface de terminal para operações do Git                                            |
| Zsh                        | `zsh-syntax-highlighting`, `zsh-autosuggestions` | Destaque de comandos e sugestões baseadas no histórico                                 |
| Terminais                  | WezTerm e cmux                                   | Emuladores/ambientes de terminal configurados pelo repositório                         |
| Terminais e agentes         | Herdr                                            | Aplicativo desktop para terminais e agentes de programação                            |
| Gerenciamento de janelas   | OmniWM                                        | Organização automática das janelas em layouts e workspaces                             |
| Atalhos                    | Hyperkey                                         | Transforma uma tecla em `Cmd + Option + Control` para uso em atalhos personalizados  |
| Barra de menus             | Thaw                                             | Gerencia os itens da barra de menus                                                   |
| Utilitários                | Vorssaint                                        | Mantém o Mac acordado, monitora o sistema e controla o volume por aplicativo            |
| Fontes                     | Fira Code Nerd Font e JetBrains Mono Nerd Font   | Fontes com ligaduras e ícones para editor e terminal                                   |

### Ferramentas via Mise

O instalador configura globalmente as versões atuais disponíveis de:

- Ruby
- Node.js
- Yarn
- Python

Como as versões não estão fixadas no repositório, uma instalação futura pode escolher versões mais novas do que uma instalação anterior.

### Visual Studio Code

São instaladas 35 extensões voltadas principalmente a Ruby/Rails, ERB, Stimulus, Tailwind CSS, JavaScript, ESLint, Prettier, TOML, Markdown, CSV, SQLite, depuração e colaboração. A relação completa e editável está em [`visual-studio-code/extensions.txt`](visual-studio-code/extensions.txt).

### Softwares configurados, mas não instalados pelo script

| Software                           | Como é usado                                                       |
| ---------------------------------- | ------------------------------------------------------------------ |
| Oh My Zsh                          | Carrega o tema, plugins, aliases, autocomplete e destaque do shell |
| Visual Studio Code                 | Recebe configurações e extensões; o comando `code` é obrigatório   |
| Mise                               | Gerencia as linguagens e ativa os runtimes no Zsh                  |
| Ghostty                            | Recebe tema, fonte e preferências por link simbólico               |
| Google Chrome                      | É usado pelo script de abertura de abas                           |

## Pré-requisitos

- macOS com Zsh;
- acesso à internet;
- Git e as Command Line Tools da Apple;
- [Homebrew](https://brew.sh/);
- [Mise](https://mise.jdx.dev/);
- [Visual Studio Code](https://code.visualstudio.com/) com o comando `code` no `PATH`;
- [Oh My Zsh](https://ohmyz.sh/).

Uma forma de preparar as dependências é:

```bash
xcode-select --install

/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

brew install mise
brew install --cask visual-studio-code

sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

Confirme que os comandos necessários estão acessíveis antes de continuar:

```bash
brew --version
mise --version
code --version
```

## Instalação

Alguns atalhos do repositório usam o caminho fixo `~/code/dotfiles-reload`. Por isso, este é o local recomendado para o clone:

```bash
mkdir -p ~/code
git clone https://github.com/RobertoBarros/dotfiles-reload.git ~/code/dotfiles-reload
cd ~/code/dotfiles-reload
./install.sh
```

Sem argumentos, o instalador executa todas as etapas. Para executar somente uma delas, informe o alvo desejado:

```bash
./install.sh brew
```

Os alvos disponíveis são:

| Alvo     | Ação                                                                     |
| -------- | ------------------------------------------------------------------------ |
| `all`    | Executa a instalação completa; é o padrão quando nenhum alvo é informado |
| `brew`   | Instala os pacotes e aplicativos do Homebrew                             |
| `mise`   | Instala e configura Ruby, Node.js, Yarn e Python                         |
| `macos`  | Aplica as preferências do macOS                                          |
| `exclusions` | Aplica as exclusões do Time Machine e lista as pastas para o Spotlight |
| `vscode` | Instala as extensões do VS Code                                          |
| `links`  | Cria os links simbólicos das configurações                               |

Use `./install.sh help` para consultar essa lista no terminal.

Para usar outro diretório, ajuste antes os caminhos presentes em [`oh-my-zsh/aliases.sh`](oh-my-zsh/aliases.sh).

### Atenção antes de executar

Durante a criação dos links simbólicos, o instalador remove qualquer arquivo, diretório ou link que já exista nos destinos abaixo. Ele **não cria backup automático**. Faça uma cópia das configurações que deseja preservar e revise, em especial:

- [`gitconfig`](gitconfig), que contém nome e e-mail usados nos commits;
- [`ssh/config`](ssh/config), que define a chave `~/.ssh/id_ed25519` como identidade padrão.

## Configurações aplicadas

### Spotlight e Time Machine

Os alvos `all`, `macos` e `exclusions` registram as exclusões das pastas existentes no Time Machine. Para excluir as mesmas pastas das buscas, adicione os caminhos exibidos pelo instalador em **Ajustes do Sistema → Spotlight → Privacidade na Busca**. No seletor de pastas, use `⌘⇧G` para informar o caminho, inclusive para pastas ocultas.

Se uma pasta ainda não existir ou for recriada, execute `./install.sh exclusions` e confira se ela aparece na lista de privacidade do Spotlight.

### Links simbólicos

Os links mantêm o repositório como fonte das configurações. Alterações feitas nos arquivos abaixo passam a valer diretamente nos respectivos aplicativos.

| Arquivo no repositório             | Destino no macOS                                        |
| ---------------------------------- | ------------------------------------------------------- |
| `visual-studio-code/settings.json` | `~/Library/Application Support/Code/User/settings.json` |
| `oh-my-zsh/zshrc.sh`               | `~/.zshrc`                                              |
| `oh-my-zsh/aliases.sh`             | `~/.aliases`                                            |
| `wezterm/wezterm.lua`              | `~/.wezterm.lua`                                        |
| `cmux/cmux.json`                   | `~/.config/cmux/cmux.json`                              |
| `ghostty/config`                   | `~/.config/ghostty/config`                              |
| `herdr-app/`                      | `~/.config/herdr-app`                                  |
| `omniwm/settings.luau`             | `~/.config/omniwm/settings.luau`                         |
| `omniwm/init.luau`                 | `~/.config/omniwm/init.luau`                             |
| `omniwm/shell/shell.luau`          | `~/.config/omniwm/shell/shell.luau`                      |
| `open_chrome_in_tab.sh`            | `~/.local/bin/open_chrome_in_tab`                        |
| `gitconfig`                        | `~/.gitconfig`                                          |
| `irbrc`                            | `~/.irbrc`                                              |
| `rspec`                            | `~/.rspec`                                              |
| `ssh/config`                       | `~/.ssh/config`                                         |

### Herdr

Herdr para organizar terminais, projetos e agentes de programação. Os alvos `all` e `links` do instalador selecionam o layout `dotfiles-reload` na janela aberta ou salvam a seleção para a próxima abertura.

### Docker Sandboxes

Na pasta de um projeto, o comando `sandbox` usa o nome dessa pasta como nome do sandbox e publica `localhost:3000`:

```bash
sandbox create codex
sandbox start
sandbox port 3001 # troca a porta publicada para localhost:3001
sandbox shell # abre um shell interativo dentro do sandbox
sandbox stop
sandbox remove
sandbox hunk # executa hunk diff --watch dentro do sandbox
```

### Preferências do macOS

O script reduz ou desativa animações globais, do Dock e do Finder, ativa a redução de movimento e diminui o intervalo de repetição do teclado. Algumas mudanças podem exigir encerrar a sessão ou reiniciar os aplicativos afetados.

### Shell e produtividade

O Zsh é configurado com Oh My Zsh, ativação automática do Mise, busca de histórico por prefixo, integração do `fzf` e aliases para Git, `eza`, `yazi`, servidor HTTP local e tarefas comuns de desenvolvimento.

### Gerenciamento de janelas

O OmniWM requer macOS 26 ou mais recente em Apple Silicon. Mantenha **Monitores têm Spaces separados** ativo em **Ajustes do Sistema → Mesa e Dock → Mission Control** e conceda **Acessibilidade** e **Monitoramento de Entrada** na primeira abertura. Se o macOS pedir permissão para o instalador gerenciar os itens de início, permita ou ative **Start at Login** em **OmniWM → Settings → General → Startup**. As preferências ficam em `~/.config/omniwm/settings.luau` e os atalhos para abrir apps em `~/.config/omniwm/init.luau`. [Guia do OmniWM](https://omniwm.app/guides/quick-start/)

Ao migrar uma instalação anterior, retire o AeroSpace dos itens de início e encerre o app se estiver aberto. Desative o serviço antigo de bordas com `launchctl disable "gui/$(id -u)/com.roberto.aerospace-borders"`. Se ainda estiver ativo, encerre-o com `aerospace-borders stop`. O Hammerspoon desta configuração exibe a lista antiga de atalhos e pode ser retirado dos itens de início.

## Estrutura do repositório

```text
.
├── aerospace/           # Configuração e scripts do AeroSpace para referência
├── cmux/                # Atalhos do cmux
├── ghostty/             # Tema e preferências do Ghostty
├── oh-my-zsh/           # Zsh, plugins, variáveis e aliases
├── omniwm/              # Preferências e atalhos do OmniWM
├── ssh/                 # Configuração do cliente SSH
├── visual-studio-code/  # Settings, perfil alternativo e extensões
├── wezterm/             # Tema, fonte, panes e atalhos do WezTerm
├── gitconfig            # Preferências e aliases globais do Git
└── install.sh           # Provisionamento do ambiente
```

## Verificação após a instalação

```bash
brew list
mise ls
code --list-extensions
ls -l ~/.zshrc ~/.gitconfig
```

Se o terminal não carregar as novas configurações automaticamente, abra uma nova janela ou execute `exec zsh`.
