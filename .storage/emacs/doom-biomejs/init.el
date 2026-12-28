;;; $DOOMDIR/init.el -*- lexical-binding: t; -*-

;; Garante que o Tree-sitter nativo do Emacs 31.1 carregue antes dos autoloads
(require 'treesit nil t)

(doom! :input

       :completion
       (corfu +orderless +icons)
       (vertico +orderless +icons)

       :ui
       doom              ; tema padrão limpo
       dashboard         ; tela inicial minimalista (antes chamado doom-dashboard)
       hl-todo           ; destaca TODO/FIXME
       modeline          ; barra de status enxuta
       ophints           ; feedback visual ao editar
       (popup +defaults) ; gerencia janelas auxiliares/LSP
       (vc-gutter +diff-hl +pretty)

       :editor
       (evil +everywhere); atalhos estilo Vim
       file-templates    ; templates de arquivos
       fold              ; dobrar blocos de código
       (format +onsave)  ; formata automaticamente ao salvar
       snippets          ; templates de código (YASnippet)
       multiple-cursors  ; editing in many places at once

       :emacs
       (dired +icons)             ; gerenciador de arquivos
       electric          ; fecha parênteses/chaves automaticamente
       undo              ; histórico de desfazer

       :checkers
       syntax            ; verificação de erros em tempo real

       :tools
       lookup            ; gd, K e afins (usa o LSP quando ativo)
       lsp               ; lsp-mode nativo (múltiplos servidores simultâneos)
       magit             ; interface git
       tree-sitter       ; suporte nativo ao Tree-sitter

       :os
       (:if (featurep :system 'macos) macos)  ; improve compatibility with macOS

       :lang
       emacs-lisp        ; para editar esta configuração
       (javascript +lsp +tree-sitter) ; cobre JS, TS, TSX/React
       (json +lsp +tree-sitter)       ; suporte a JSON
       (markdown +tree-sitter)        ; suporte a Markdown
       (web +lsp +tree-sitter)        ; cobre HTML, CSS e base web
       sh                ; she sells {ba,z,fi}sh shells on the C xor
       
       :term
       vterm             ; terminal rápido em C integrado ao Doom

       :config
       (default +bindings +smartparens))

;; If you're a dark-mode user who suffers from the "flash of white Emacs" when
;; you first open Emacs, uncomment this (and adjust the color as you like).
;; (add-to-list 'initial-frame-alist '(background-color . "#000000"))
