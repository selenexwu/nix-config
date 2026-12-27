;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-one)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `after!' block, otherwise Doom's defaults may override your settings. E.g.
;;
;;   (after! PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look up their documentation).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `use-package!' for configuring packages
;; - `after!' for running code after a package has loaded
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.
(add-hook! 'tuareg-mode-hook
  (setq-local comment-style 'multi-line)
  (setq-local comment-continue "   "))

;; (use-package! ocamlformat
;;   :when (and (modulep! :lang ocaml) (modulep! :editor format))
;;   :commands ocamlformat
;;   :hook (tuareg-mode-local-vars . +ocaml-init-ocamlformat-h)
;;   :config
;;   (defun +ocaml-init-ocamlformat-h ()
;;     (when buffer-file-name
;;       (let ((ext (file-name-extension buffer-file-name t)))
;;         (cond ((equal ext ".eliom")
;;                (setq-local ocamlformat-file-kind 'implementation))
;;               ((equal ext ".eliomi")
;;                (setq-local ocamlformat-file-kind 'interface)))))
;;     (setq-local +format-with 'ocamlformat)))

(use-package! rgbds-mode
  :commands rgbds-mode)

(use-package lsp-pyright
  :custom
  (lsp-pyright-langserver-command "basedpyright")
  (lsp-pyright-type-checking-mode "all")
  :hook (python-mode . (lambda ()
                         (require 'lsp-pyright)
                         (lsp))))  ; or lsp-deferred

(setq major-mode-remap-alist major-mode-remap-defaults)

(setq +latex-viewers '(pdf-tools))
;; (add-hook! 'LaTeX-mode-hook
;;   (setq TeX-command-default "LaTeXMk"))

(add-to-list '+format-on-save-disabled-modes 'tuareg-mode)
(use-package! typst-ts-mode
  :custom
  (typst-ts-watch-options '("--open" "zathura"))
  (typst-ts-enable-raw-blocks-highlight t)
  :config
  (keymap-set typst-ts-mode-map "C-c C-p" #'typst-preview-start)
  )
(after! lsp-mode
  (add-to-list 'lsp-language-id-configuration '(typst-ts-mode . "typst"))
  (lsp-register-client (make-lsp-client
                        :new-connection (lsp-stdio-connection "tinymist")
                        :activation-fn (lsp-activate-on "typst")
                        :server-id 'tinymist))
  (add-hook 'typst-ts-mode-hook 'lsp))
(use-package! tip
  :defer t
  :custom
  (tip-server-basedir (expand-file-name "~/Documents/tip-server-py"))
  ;; (tip-enable-debug t)
  )

(use-package! uiua-ts-mode :mode "\\.ua\\'")
(after! lsp-mode
  (add-to-list 'lsp-language-id-configuration '(uiua-ts-mode . "uiua"))
  (lsp-register-client (make-lsp-client
                        :new-connection (lsp-stdio-connection '("uiua" "lsp"))
                        :activation-fn (lsp-activate-on "uiua")
                        :server-id 'uiua))
  (add-hook 'uiua-ts-mode-hook 'lsp))

(use-package! jdecomp
  :mode ("\\.class\\'" . jdecomp-mode)
  :custom
  (jdecomp-decompiler-paths '((cfr . "/opt/cfr/cfr-0.152.jar")) ))

;; For CS391J1
(setq tramp-kubernetes-namespace "bu-cs391-pmpp-437ae4")

(use-package! sweeprolog
  :mode ("\\.pl\\'" . sweeprolog-mode))

;; For annoying lean4-mode + lsp warnings
(defun my/suppress-lsp-inlayhint-warnings (orig-fun type message &rest args)
  "Suppress LSP inlayHint/refresh warnings."
  (unless (and (eq type 'lsp-mode)
               (string-match-p "workspace/inlayHint/refresh" message))
    (apply orig-fun type message args)))
(advice-add 'display-warning :around #'my/suppress-lsp-inlayhint-warnings)
