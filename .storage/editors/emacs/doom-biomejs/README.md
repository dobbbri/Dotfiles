# Doom Emacs Dotfiles (Astro, TypeScript, Tailwind v4 & BiomeJS)

Configuração minimalista e rápida do **Doom Emacs** otimizada para desenvolvimento web moderno (**Astro**, **React/TSX**, **TypeScript**, **Tailwind CSS v4** e formatação/linting 100% via **BiomeJS**), além de integração nativa com **Magit** e **Org-mode**.

## Pré-requisitos (macOS)

- **Emacs** (via MacPorts em `/Applications/MacPorts/Emacs.app` ou Homebrew)
- **Git**, **Ripgrep (`rg`)**, **fd**, **Compilador C (`cc`)**
- **Node.js & npm**
- **Fonte:** `Nerdwand Mono`

## Instalação Rápida

```bash
chmod +x install.sh uninstall.sh
./install.sh
```

## Atalhos Mais Utilizados

No Doom Emacs, a tecla **Leader (`SPC`)** é a barra de espaço no Modo Normal.

### Geral & Arquivos

| Atalho | Ação |
| :--- | :--- |
| `SPC f f` | Buscar arquivo no projeto (`projectile-find-file`) |
| `SPC f r` | Abrir arquivos recentes (`recentf`) |
| `SPC f l` | Alternar para o último arquivo aberto |
| `SPC f s` | Salvar arquivo atual |
| `SPC /` | Buscar texto em todo o projeto (`ripgrep`) |
| `SPC ,` | Alternar entre buffers abertos |
| `SPC b k` | Fechar buffer atual |
| `SPC b h` | Abrir tela inicial (Dashboard) |
| `SPC h r r` | Recarregar o `config.el` sem reiniciar |
| `SPC q q` | Sair do Emacs (salva buffers automaticamente) |

### Janelas (Splits)

| Atalho | Ação |
| :--- | :--- |
| `SPC w v` | Dividir janela verticalmente |
| `SPC w s` | Dividir janela horizontalmente |
| `SPC w h/j/k/l` | Navegar entre janelas (esquerda/baixo/cima/direita) |
| `SPC w c` | Fechar janela atual |
| `SPC w m` | Maximizar/restaurar janela atual |

### Código, LSP & BiomeJS (Customizados)

| Atalho | Ação |
| :--- | :--- |
| `SPC c f` | Formatar e aplicar auto-fix com **BiomeJS** |
| `SPC c a` | Code Actions (auto-imports, correções rápidas) |
| `SPC c r` | Renomear símbolo em todo o projeto |
| `SPC c o` | Organizar imports |
| `SPC c R` | Reiniciar servidores LSP |
| `g d` | Ir para a definição do símbolo |
| `g r` | Listar todas as referências do símbolo |
| `K` | Ver documentação / tipagem sob o cursor |
| `[ d` / `] d` | Ir para o erro/aviso anterior ou próximo |

### Terminal & Git

| Atalho | Ação |
| :--- | :--- |
| `SPC o t` | Abrir terminal integrado (`vterm`) |
| `SPC g g` | Abrir status do Git (**Magit**) |
| `SPC g b` | Ver Git Blame linha a linha |
