;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-
;; Prevent Doom from ever treating the Home directory as a project
(setq projectile-ignored-projects '("~/" "/Users/mmar/"))

;; Force Magit to stop looking for parent repositories
(setq magit-repository-directories nil)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; 1. PERSONAL IDENTITY & UI
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(setq user-full-name "Mallo Margueron"
      user-mail-address "malloryerik@gmail.com")

;; 2. FONTS (The "Retina" setup)

(defvar monaco "Monaco Nerd Font Mono")
(defvar sfmono "SF Mono")
(setq doom-font (font-spec :family sfmono :size 13)
      ;; For your interactive fiction/narrative writing
      doom-variable-pitch-font (font-spec :family "SF Pro Text" :size 15)
      ;; Ensures icons and symbols don't look squished
      doom-symbol-font (font-spec :family "Symbols Nerd Font Mono" :size 12))




(setq ns-use-thin-smoothing t) ; Makes fonts look more like VS Code on macOS
(setq doom-line-spacing 0.2)   ; Adds a tiny bit of "breathing room" between lines

;; ;; Use 'default-text-scale' for smooth, global zooming
;; (after! default-text-scale
;;   (setq default-text-scale-amount 1) ; Very small steps for fine-tuning on M1
;;   (map! :n "M-=" #'default-text-scale-increase
;;         :n "M--" #'default-text-scale-decrease))
;; Smooth Scaling for M1 Retina
(use-package! default-text-scale
  :config
  (setq default-text-scale-amount 1) ; Change to 1 for even finer control
  (map! :n "M-=" #'default-text-scale-increase
        :n "M--" #'default-text-scale-decrease))

;; Theme and Visuals
(setq doom-theme 'doom-one)
;; (setq display-line-numbers-type 'relative) ; Changed to relative for easier jumping
(setq org-directory "~/org/")

;; Performance hack for 8GB M1: Use 'alien' indexing to save CPU
(after! projectile
  (setq projectile-indexing-method 'alien))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; 2. THE "LOVE ZONE" (CLOJURE & ELIXIR)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; CLOJURE: Optimized for MythOven logic
(after! clojure
  (add-hook 'clojure-mode-hook #'smartparens-strict-mode)
  ;; Prevent the error buffer from popping up and stealing focus
  (setq cider-show-error-buffer nil))

;; ELIXIR: Optimized for Phoenix development
(after! elixir
  (add-hook 'elixir-mode-hook #'smartparens-strict-mode))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; 3. KEYBINDINGS & UTILITIES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Function to beam the current file to VS Code (for Docker/Linter needs)
(defun my/open-in-vscode ()
  (interactive)
  (let ((file (buffer-file-name)))
    (if file
        (shell-command (format "code %s" (shell-quote-argument file)))
      (message "Buffer is not visiting a file!"))))

(map! :leader
      (:prefix-map ("t" . "toggle")
       :desc "Smartparens strict mode" "s" #'smartparens-strict-mode)
      (:prefix-map ("o" . "open")
       :desc "Open in VS Code"        "v" #'my/open-in-vscode))

;; Calva-style "Chord Emulation" (Optional: Remove if you want to learn Doom way)
(after! smartparens
  (map! :map smartparens-mode-map
        "C-M-<right>" #'sp-forward-slurp-sexp
        "C-M-<left>"  #'sp-forward-barf-sexp
        "M-s"         #'sp-splice-sexp
        "M-r"         #'sp-raise-sexp))



(add-hook 'prog-mode-hook #'rainbow-delimiters-mode)

(after! rainbow-delimiters
  ;; This makes the nested parens follow a clear, bright color cycle
  (set-face-foreground 'rainbow-delimiters-depth-1-face "#c678dd") ; Purple
  (set-face-foreground 'rainbow-delimiters-depth-2-face "#51afef") ; Blue
  (set-face-foreground 'rainbow-delimiters-depth-3-face "#98be65") ; Green
  (set-face-foreground 'rainbow-delimiters-depth-4-face "#da8548") ; Orange
  (set-face-foreground 'rainbow-delimiters-depth-5-face "#a9a1e1") ; Light Purple
  )

(after! default-text-scale
  ;; Set the increment to a very small value (default is 20)
  (setq default-text-scale-amount 5)

  ;; Map to standard macOS keys for a VS Code feel
  (map! :n "M-=" #'default-text-scale-increase
        :n "M--" #'default-text-scale-decrease))


(setq evil-escape-delay 0.2) ; Only escapes if typed quickly (200ms)
(setq evil-escape-key-sequence "fd")



;;;;;;;;;;;;;;;;;;;;;;; OLD STOCK VERSION STARTS  ;;;;;;;;;;;;;;;;;;;;;;;;;





;; ;; Place your private configuration here! Remember, you do not need to run 'doom
;; ;; sync' after modifying this file!


;; ;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; ;; clients, file templates and snippets. It is optional.
;; ;; (setq user-full-name "John Doe"
;; ;;       user-mail-address "john@doe.com")

;; ;; Doom exposes five (optional) variables for controlling fonts in Doom:
;; ;;
;; ;; - `doom-font' -- the primary font to use
;; ;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; ;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;; ;;   presentations or streaming.
;; ;; - `doom-symbol-font' -- for symbols
;; ;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;; ;;
;; ;; See 'C-h v doom-font' for documentation and more examples of what they
;; ;; accept. For example:
;; ;;
;; ;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;; ;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;; ;;
;; ;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; ;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; ;; refresh your font settings. If Emacs still can't find your font, it likely
;; ;; wasn't installed correctly. Font issues are rarely Doom issues!

;; ;; There are two ways to load a theme. Both assume the theme is installed and
;; ;; available. You can either set `doom-theme' or manually load a theme with the
;; ;; `load-theme' function. This is the default:
;; (setq doom-theme 'doom-one)

;; ;; This determines the style of line numbers in effect. If set to `nil', line
;; ;; numbers are disabled. For relative line numbers, set this to `relative'.
;; (setq display-line-numbers-type t)

;; ;; If you use `org' and don't want your org files in the default location below,
;; ;; change `org-directory'. It must be set before org loads!
;; (setq org-directory "~/org/")


;; ;; Whenever you reconfigure a package, make sure to wrap your config in an
;; ;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; ;; settings. E.g.
;; ;;
;; ;;   (with-eval-after-load 'PACKAGE
;; ;;     (setq x y))
;; ;;
;; ;; The exceptions to this rule:
;; ;;
;; ;;   - Setting file/directory variables (like `org-directory')
;; ;;   - Setting variables which explicitly tell you to set them before their
;; ;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;; ;;   - Setting doom variables (which start with 'doom-' or '+').
;; ;;
;; ;; Here are some additional functions/macros that will help you configure Doom.
;; ;;
;; ;; - `load!' for loading external *.el files relative to this one
;; ;; - `add-load-path!' for adding directories to the `load-path', relative to
;; ;;   this file. Emacs searches the `load-path' when you load packages with
;; ;;   `require' or `use-package'.
;; ;; - `map!' for binding new keys
;; ;;
;; ;; To get information about any of these functions/macros, move the cursor over
;; ;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; ;; This will open documentation for it, including demos of how they are used.
;; ;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; ;; etc).
;; ;;
;; ;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; ;; they are implemented.
