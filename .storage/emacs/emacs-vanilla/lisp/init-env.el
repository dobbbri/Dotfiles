;;; init-env.el --- Ambiente: PATH, macOS e clipboard do terminal -*- lexical-binding: t; -*-

;;; Commentary:

;; Tudo o que depende do sistema onde o Emacs roda: o PATH (LSPs, Biome, MacPorts), as
;; teclas e opções do macOS (equivalente ao módulo :os macos do Doom) e a ponte com a
;; área de transferência no Emacs de terminal. Carrega logo depois do init-core, porque
;; os módulos seguintes procuram executáveis (gls, servidores LSP) no PATH.

;;; Code:

;;;; PATH
(defun my/add-to-path (dir)
  "Põe DIR no `exec-path' e, se faltar, na frente do PATH do ambiente."
  (add-to-list 'exec-path dir)
  (unless (member dir (split-string (or (getenv "PATH") "") ":"))
    (setenv "PATH" (concat dir ":" (getenv "PATH")))))

;; ~/.local/bin (LSPs, Biome) e MacPorts: garante os dois mesmo se o exec-path-from-shell
;; falhar. ~/.local/bin fica na frente, então vence cópias antigas.
(dolist (dir (delq nil (list (and (eq system-type 'darwin) "/opt/local/bin")
                             (expand-file-name "~/.local/bin"))))
  (my/add-to-path dir))

;; No macOS o Emacs gráfico não herda o PATH do shell.
(use-package exec-path-from-shell
  :if (memq window-system '(mac ns))
  :demand t
  :custom
  ;; O PATH vem do .zshrc (nvm, MacPorts...), então o shell precisa ser interativo,
  ;; o que leva ~1 s. Sobe o limite para o Emacs não avisar a cada inicialização.
  (exec-path-from-shell-warn-duration-millis 3000)
  :config (exec-path-from-shell-initialize))

;;;; macOS
(defun my/text-scale-reset ()
  "Volta o tamanho do texto ao normal."
  (interactive)
  (text-scale-set 0))

(when (eq system-type 'darwin)
  (setq ns-command-modifier 'super          ; Command = super
        ns-option-modifier 'meta            ; Option  = meta
        ns-right-option-modifier 'none      ; Option direito livre para acentos
        ns-use-proxy-icon nil
        ns-pop-up-frames nil
        delete-by-moving-to-trash t)        ; apagar manda para a Lixeira

  (dolist (atalho '(("s-c"  . kill-ring-save)
                    ("s-v"  . yank)
                    ("s-x"  . kill-region)
                    ("s-a"  . mark-whole-buffer)
                    ("s-s"  . save-buffer)
                    ("s-q"  . save-buffers-kill-emacs)
                    ("s-w"  . delete-window)
                    ("s-n"  . make-frame)
                    ("s-k"  . kill-current-buffer)
                    ("s-`"  . other-frame)
                    ("s-+"  . text-scale-increase)
                    ("s-="  . text-scale-increase)
                    ("s--"  . text-scale-decrease)
                    ("s-0"  . my/text-scale-reset)
                    ("s-f"  . consult-line)))
    (keymap-global-set (car atalho) (cdr atalho))))

;;;; Clipboard no Emacs de terminal (macOS)
;; No `emacs -nw' o Emacs não enxerga a área de transferência do sistema: o que você copia
;; no navegador não chega ao `p', ao `C-y' nem ao `yank'. Aqui ele passa a usar o pbpaste e
;; o pbcopy, então `y' no Emacs copia para o macOS e `p' cola o que veio de fora.
;; (O Cmd+V do terminal continua funcionando por conta própria, como colagem do terminal.)
(defun my/clipboard-copiar (texto)
  "Envia TEXTO para a área de transferência do macOS (pbcopy)."
  (let ((process-connection-type nil)
        (proc (start-process "pbcopy" nil "pbcopy")))
    (process-send-string proc texto)
    (process-send-eof proc)))

(defun my/clipboard-colar ()
  "Devolve o texto da área de transferência do macOS (pbpaste), se for novo."
  (let ((texto (shell-command-to-string "pbpaste")))
    (unless (or (string-empty-p texto) (string= texto (car kill-ring)))
      texto)))

(when (and (eq system-type 'darwin) (not (display-graphic-p))
           (executable-find "pbcopy") (executable-find "pbpaste"))
  (setq interprogram-cut-function #'my/clipboard-copiar
        interprogram-paste-function #'my/clipboard-colar))

(provide 'init-env)
;;; init-env.el ends here
