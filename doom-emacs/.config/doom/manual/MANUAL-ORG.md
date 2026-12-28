# Manual Express: Org-mode no Doom Emacs

O **Org-mode** é um sistema completo para anotações técnicas, listas de tarefas, planejamento de projetos e documentação em arquivos `.org`.

## 1. Estrutura Básica (Títulos e Listas)
Títulos são criados com asteriscos (`*`):
```org
* Título Principal (Nível 1)
** Subtítulo (Nível 2)
*** Tópico (Nível 3)

- Item de lista simples
- [ ] Caixa de seleção (Checkbox)
```

### Atalhos de Navegação e Estrutura
- **`TAB`** (sobre um título): Alterna entre recolher, mostrar subtítulos ou expandir tudo.
- **`Shift + TAB`**: Alterna a visibilidade de **todos** os títulos do arquivo.
- **`Alt + Enter`** (`M-RET`): Cria um novo título ou item de lista no mesmo nível.
- **`Alt + ← / →`**: Promove ou rebaixa o nível do título (`*` <-> `**`).
- **`Alt + ↑ / ↓`**: Move o bloco inteiro (título + conteúdo) para cima ou para baixo.
- **`SPC m c`** (ou `C-c C-c` sobre um checkbox): Marca/desmarca `[X]`.

## 2. Gerenciamento de Tarefas (`TODO`)
Qualquer título pode virar uma tarefa:
```org
** TODO Configurar deploy do site Astro
** DONE Instalar BiomeJS
```
- **`Shift + ← / →`** (sobre o título): Alterna o estado (`TODO` -> `DONE` -> vazio).
- **`SPC m t`**: Abre o menu rápido de seleção de status da tarefa.

## 3. Datas, Prazos e Agenda
Dentro de uma tarefa, adicione datas para acompanhar prazos:
- **`SPC m d s`** (`C-c C-s`): Define data de início (`SCHEDULED`).
- **`SPC m d d`** (`C-c C-d`): Define prazo final (`DEADLINE`).
- **`SPC o A`**: Abre a **Org Agenda** (visão consolidada de todas as tarefas e prazos).

## 4. Links e Blocos de Código
- **Criar/editar link:** `SPC m l l` (`C-c C-l`) — formato `[[https://exemplo.com][Texto do Link]]`.
- **Abrir link sob o cursor:** `Enter` (no Modo Normal).
- **Blocos de Código:** Digite `<s` e pressione `TAB` (ou escreva manualmente):
  ```org
  #+begin_src typescript
  const greeting: string = "Olá, Doom!";
  #+end_src
  ```
  - **`SPC m '` (`C-c '`)**: Abre o bloco de código em um buffer dedicado com o LSP/syntax highlighting completo da linguagem.

## 5. Tabelas Rápidas
Basta digitar colunas separadas por `|` e pressionar **`TAB`** para alinhar automaticamente:
```org
| Ferramenta | Função | Status |
|------------+--------+--------|
| Astro      | SSG    | Ativo  |
```

## 6. Exportação (Markdown, HTML, PDF)
- **`SPC m e`** (`C-c C-e`): Abre o menu de exportação para converter o arquivo `.org` em Markdown, HTML, PDF ou texto puro.
