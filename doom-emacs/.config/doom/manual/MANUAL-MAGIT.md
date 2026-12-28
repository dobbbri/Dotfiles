# Manual Express: Magit (Git no Doom Emacs)

O **Magit** transforma o Git em uma interface interativa onde cada tecla executa um comando diretamente sobre o item sob o cursor.

## 1. Abrindo o Magit
- **`SPC g g`**: Abre a tela principal (`magit-status`) do repositório atual.
- **`q`**: Fecha qualquer janela ou menu do Magit.
- **`g r`**: Atualiza o status do repositório.

## 2. Navegação na Tela de Status
- **`j` / `k`**: Move o cursor entre arquivos e seções (*Untracked*, *Unstaged*, *Staged*, *Recent commits*).
- **`TAB`**: Expande ou recolhe o diff (alterações) de um arquivo ou commit.
- **`n` / `p`**: Pula diretamente para o próximo arquivo ou bloco de alteração (*hunk*).

## 3. Staging (Preparando Arquivos e Linhas)
Coloque o cursor sobre um arquivo ou sobre um trecho específico (`@@ ... @@`) dentro do diff:
- **`s`**: Adiciona (*Stage*) o arquivo inteiro ou apenas o trecho sob o cursor.
- **`u`**: Remove (*Unstage*) o arquivo ou trecho.
- **`S`**: Adiciona **todas** as alterações (*Stage all*).
- **`U`**: Remove tudo da área de stage (*Unstage all*).
- **`x`**: Descarta alterações não salvas (pede confirmação).
- **Modo Visual (`V`) + `s`**: Seleciona linhas exatas dentro de um diff e faz stage apenas delas.

## 4. Commit
1. Pressione **`c`** para abrir o menu de commit.
2. Pressione **`c`** novamente para criar um novo commit (ou **`a`** para *Amend* no último commit).
3. Digite a mensagem no buffer que abrir:
   - **`C-c C-c`** (ou `Z Z` no modo Normal): Confirma e finaliza o commit.
   - **`C-c C-k`**: Cancela o commit.

## 5. Push, Pull e Fetch
- **`P`** (maiúsculo): Abre o menu de **Push**.
  - `P p`: Envia para a branch remota padrão (*push to origin/branch*).
- **`F`** (maiúsculo): Abre o menu de **Pull**.
  - `F p`: Puxa alterações da branch remota (*pull from origin/branch*).
- **`f`** (minúsculo): Abre o menu de **Fetch** (`f a` baixa de todos os remotes).

## 6. Branches, Histórico e Stash
- **`b`**: Menu de **Branches**.
  - `b b`: Trocar de branch (*checkout*).
  - `b c`: Criar nova branch a partir da atual.
- **`l`**: Menu de **Log** (histórico).
  - `l l`: Mostra o gráfico de commits da branch atual.
  - `Enter` sobre um commit: Abre o diff completo daquele commit.
- **`z`**: Menu de **Stash**.
  - `z z`: Guarda alterações atuais no stash.
  - `z p`: Aplica e remove o último stash (*pop*).
