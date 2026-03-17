;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-
;; Projectile: performance + predictable project roots
(after! projectile
  ;; Keep $HOME from being treated as a project root.
  ;; `package.json` in ~/ can trigger top-down root detection.
  (setq projectile-project-root-files-bottom-up
        (remove ".git" projectile-project-root-files-bottom-up)
        projectile-project-root-files
        (remove "package.json" projectile-project-root-files)
        projectile-project-root-files-top-down-recurring
        (remove "package.json" projectile-project-root-files-top-down-recurring)
        projectile-ignored-projects '("~/" "/Users/mmar/")
        projectile-indexing-method 'alien
        projectile-enable-caching t)
  (dolist (dir '("^\\.elixir_ls$"
                 "^\\.nextls$"
                 "^\\.lexical$"
                 "^_build$"
                 "^deps$"
                 "^.shadow-cljs$"
                 "^.cpcache$"))
    (add-to-list 'projectile-globally-ignored-directories dir))
  ;; Ensure these projects are always discoverable in switch-project flows.
  (dolist (project '("~/dev/clojure/mythometry" "~/dev/elixir/mythoven"))
    (projectile-add-known-project project)))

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

;; Line-based scrolling for stable, predictable Emacs behavior
(setq scroll-margin 0
      scroll-step 1
      scroll-conservatively 101
      scroll-preserve-screen-position nil
      auto-window-vscroll nil
      fast-but-imprecise-scrolling t
      mouse-wheel-progressive-speed nil
      mouse-wheel-scroll-amount '(1 ((shift) . 1)))
(when (fboundp 'pixel-scroll-precision-mode)
  (pixel-scroll-precision-mode -1))

;; PATH FIX FOR MACOS
(when (memq window-system '(mac ns x))
  (exec-path-from-shell-initialize))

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

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; 2. THE "LOVE ZONE" (CLOJURE & ELIXIR)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; CLOJURE: Optimized for MythOven logic
(after! clojure-mode
  (add-hook 'clojure-mode-hook #'smartparens-strict-mode)
  (setq cider-show-error-buffer nil)

  ;; Mythometry mode-aware REPL helpers
  (defvar my/mythometry-root (expand-file-name "~/dev/clojure/mythometry/")
    "Absolute path to the Mythometry project root.")

  (defvar my/mythometry-networked-start-form
    "(do (require '[myth.web :as web]) (require '[myth.core]) (web/start!))"
    "Form to initialize Mythometry in networked mode.")

  (defvar my/mythometry-solo-start-form
    "(do (require '[myth.core]))"
    "Form to initialize Mythometry in solo mode.")

  (defun my/cider--mythometry-dir-p (&optional dir)
    "Return non-nil when DIR (or `default-directory`) is inside Mythometry."
    (file-in-directory-p (expand-file-name (or dir default-directory))
                         my/mythometry-root))

  (defun my/cider-start-mythometry-networked ()
    "Require Mythometry namespaces and start the web bridge in the REPL."
    (interactive)
    (unless (cider-connected-p)
      (user-error "No active CIDER connection"))
    (cider-interactive-eval my/mythometry-networked-start-form))

  (defun my/cider-start-mythometry-solo ()
    "Require Mythometry core namespaces in the REPL."
    (interactive)
    (unless (cider-connected-p)
      (user-error "No active CIDER connection"))
    (cider-interactive-eval my/mythometry-solo-start-form))

  (defun my/cider--start-mythometry-networked-once ()
    "Run networked startup once after CIDER connects."
    (remove-hook 'cider-connected-hook #'my/cider--start-mythometry-networked-once)
    (when (my/cider--mythometry-dir-p (cider-current-dir))
      (my/cider-start-mythometry-networked)
      (message "Mythometry networked mode started.")))

  (defun my/cider--start-mythometry-solo-once ()
    "Run solo startup once after CIDER connects."
    (remove-hook 'cider-connected-hook #'my/cider--start-mythometry-solo-once)
    (when (my/cider--mythometry-dir-p (cider-current-dir))
      (my/cider-start-mythometry-solo)
      (message "Mythometry solo mode started.")))

  (defun my/cider--clear-mythometry-connect-hooks ()
    "Clear pending Mythometry CIDER connection startup hooks."
    (remove-hook 'cider-connected-hook #'my/cider--start-mythometry-networked-once)
    (remove-hook 'cider-connected-hook #'my/cider--start-mythometry-solo-once))

  (defun my/cider-jack-in-networked ()
    "Jack in to Mythometry with MYTH_MODE=networked and start web bridge."
    (interactive)
    (unless (file-directory-p my/mythometry-root)
      (user-error "Mythometry root not found: %s" my/mythometry-root))
    (let ((cider-preferred-build-tool 'clojure-cli)
          (process-environment (cons "MYTH_MODE=networked" process-environment)))
      (my/cider--clear-mythometry-connect-hooks)
      (add-hook 'cider-connected-hook #'my/cider--start-mythometry-networked-once)
      (cider-jack-in-clj `(:project-dir ,my/mythometry-root))))

  (defun my/cider-jack-in-solo ()
    "Jack in to Mythometry with MYTH_MODE=solo and require core namespaces."
    (interactive)
    (unless (file-directory-p my/mythometry-root)
      (user-error "Mythometry root not found: %s" my/mythometry-root))
    (let ((cider-preferred-build-tool 'clojure-cli)
          (process-environment (cons "MYTH_MODE=solo" process-environment)))
      (my/cider--clear-mythometry-connect-hooks)
      (add-hook 'cider-connected-hook #'my/cider--start-mythometry-solo-once)
      (cider-jack-in-clj `(:project-dir ,my/mythometry-root))))

  (map! :map clojure-mode-map
        :localleader
        "j" nil
        (:prefix ("j" . "jack-in")
         :desc "Jet Command Builder" "j" #'jet
         :desc "Jack-in Networked" "n" #'my/cider-jack-in-networked
         :desc "Jack-in Solo" "s" #'my/cider-jack-in-solo
         :desc "Start Networked Bridge" "N" #'my/cider-start-mythometry-networked
         :desc "Start Solo Init" "S" #'my/cider-start-mythometry-solo)
        :desc "Switch to REPL"    "s i" #'cider-switch-to-repl-buffer)

  (with-eval-after-load 'clojure-ts-mode
    (map! :map clojure-ts-mode-map
          :localleader
          "j" nil
          (:prefix ("j" . "jack-in")
           :desc "Jet Command Builder" "j" #'jet
           :desc "Jack-in Networked" "n" #'my/cider-jack-in-networked
           :desc "Jack-in Solo" "s" #'my/cider-jack-in-solo
           :desc "Start Networked Bridge" "N" #'my/cider-start-mythometry-networked
           :desc "Start Solo Init" "S" #'my/cider-start-mythometry-solo)
          :desc "Switch to REPL"    "s i" #'cider-switch-to-repl-buffer)))

(after! cider-mode
  ;; Ensure CIDER buffers always prioritize Mythometry jack-in keys over Doom's
  ;; default single-key `jet` binding.
  (map! :map cider-mode-map
        :localleader
        "j" nil
        (:prefix ("j" . "jack-in")
         :desc "Jet Command Builder" "j" #'jet
         :desc "Jack-in Networked" "n" #'my/cider-jack-in-networked
         :desc "Jack-in Solo" "s" #'my/cider-jack-in-solo
         :desc "Start Networked Bridge" "N" #'my/cider-start-mythometry-networked
         :desc "Start Solo Init" "S" #'my/cider-start-mythometry-solo)))

;; EGLOT: Stability tweaks
(after! eglot
  (setq eglot-ignored-server-capabilities '(:workspaceWatchers :documentHighlightWatcher))
  (setq eglot-connect-timeout 10) ; Don't hang forever
  (add-to-list 'eglot-server-programs
               `(elixir-mode . ("/opt/homebrew/bin/elixir-ls")))
  (add-to-list 'eglot-server-programs
               `(clojure-mode . ("/opt/homebrew/bin/clojure-lsp"))))

;; PANIC BUTTON: Kill all LSP and Elixir processes if Emacs hangs
(defun my/kill-lsp-ghosts ()
  (interactive)
  (eglot-shutdown-all)
  (message "Requested shutdown of all Eglot servers."))

;; ELIXIR: Optimized for Phoenix development
(after! elixir-mode
  (add-hook 'elixir-mode-hook #'smartparens-strict-mode))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; GPTEL: LLM Chat in Org-mode
(use-package! gptel
  :config
  (setq gptel-default-mode 'org-mode)
  (setq gptel-backend (gptel-make-gemini "Gemini"
                        :key (lambda () (auth-source-pick-first-password
                                         :host "aistudio.google.com"
                                         :user "apikey"))
                        :stream t))
  (setq gptel-model 'gemini-1.5-pro-latest))

;; PANES & BUFFERS: Intuitive Shift-Arrow navigation
(map! :n "S-<left>"  #'windmove-left
      :n "S-<right>" #'windmove-right
      :n "S-<up>"    #'windmove-up
      :n "S-<down>"  #'windmove-down
      :n "C-S-<left>"  #'buf-move-left
      :n "C-S-<right>" #'buf-move-right
      :n "C-S-<up>"    #'buf-move-up
      :n "C-S-<down>"  #'buf-move-down)

;; ORG-MODE + WINDMOVE Compatibility
(after! org
  (setq org-replace-disputed-keys t)) ; Allows S-Arrows to work for window movement

;; Notes: fast timestamp insertion with explicit timezone for git comparison.
(defvar my/org-note-timezone "Asia/Seoul"
  "IANA timezone name used by `my/org-insert-zoned-timestamp'.")

(defun my/org-insert-zoned-timestamp (&optional ask)
  "Insert current time as Org timestamp plus timezone offset and name.
With prefix argument ASK, prompt for timezone and save it for later inserts."
  (interactive "P")
  (let* ((tz (if ask
                 (setq my/org-note-timezone
                       (read-string "TZ (IANA, e.g. Asia/Seoul): "
                                    my/org-note-timezone))
               my/org-note-timezone))
         (process-environment (cons (format "TZ=%s" tz) process-environment))
         (org-stamp (format-time-string "[%Y-%m-%d %a %H:%M]"))
         (offset (format-time-string "%z")))
    (insert (format "%s %s %s" org-stamp offset tz))))

;; 3. KEYBINDINGS & UTILITIES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Function to beam the current file to VS Code (for Docker/Linter needs)
(defun my/open-in-vscode ()
  (interactive)
  (let ((file (buffer-file-name)))
    (if file
        (shell-command (format "code %s" (shell-quote-argument file)))
      (message "Buffer is not visiting a file!"))))

;; Workspace safety toggle: jump between a single-window org workspace and
;; your normal dev workspace layout without losing window state.
(defvar my/safe-workspace-name "org-safe"
  "Workspace name for focused/safe mode.")

(defvar my/dev-workspace-fallback "dev"
  "Fallback workspace name when no previous dev workspace is known.")

(defvar my/workspace-last-dev-name nil
  "Last non-safe workspace name, used when returning from safe mode.")

(defun my/workspace--switch-or-create (name)
  "Switch to workspace NAME, creating it when needed."
  (if (+workspace-exists-p name)
      (+workspace/switch-to name)
    (+workspace/new name)))

(defun my/workspace-enter-safe ()
  "Switch to safe workspace and reduce to one org window."
  (interactive)
  (unless (string= (+workspace-current-name) my/safe-workspace-name)
    (setq my/workspace-last-dev-name (+workspace-current-name)))
  (my/workspace--switch-or-create my/safe-workspace-name)
  (delete-other-windows)
  (find-file "~/dev/clojure/mythometry/org/brainstorm.org")
  (message "Safe workspace active: %s" my/safe-workspace-name))

(defun my/workspace-enter-dev ()
  "Return from safe workspace to the last known dev workspace."
  (interactive)
  (let ((target (cond ((and my/workspace-last-dev-name
                            (not (string= my/workspace-last-dev-name my/safe-workspace-name))
                            (+workspace-exists-p my/workspace-last-dev-name))
                       my/workspace-last-dev-name)
                      ((+workspace-exists-p my/dev-workspace-fallback)
                       my/dev-workspace-fallback)
                      (t my/dev-workspace-fallback))))
    (my/workspace--switch-or-create target)
    (message "Dev workspace active: %s" target)))

(defun my/workspace-toggle-safe-dev ()
  "Toggle between safe org workspace and your dev workspace."
  (interactive)
  (if (string= (+workspace-current-name) my/safe-workspace-name)
      (my/workspace-enter-dev)
    (my/workspace-enter-safe)))

(map! :leader
      (:prefix-map ("t" . "toggle")
       :desc "Smartparens strict mode" "s" #'smartparens-strict-mode
       :desc "Toggle Safe/Dev Workspace" "d" #'my/workspace-toggle-safe-dev
       :desc "Enter Safe Workspace" "S" #'my/workspace-enter-safe
       :desc "Enter Dev Workspace" "D" #'my/workspace-enter-dev)
      (:prefix-map ("o" . "open")
       :desc "Open in VS Code"        "v" #'my/open-in-vscode
       :desc "GPTel Chat"             "g" #'gptel
       :desc "GPTel Send"             "G" #'gptel-send
       :desc "Open Mythometry"        "m" (lambda () (interactive) (when (y-or-n-p "Save all buffers before switching?") (save-some-buffers t)) (let ((default-directory "~/dev/clojure/mythometry")) (projectile-find-file)))
       :desc "Open MythOven"          "O" (lambda () (interactive) (when (y-or-n-p "Save all buffers before switching?") (save-some-buffers t)) (let ((default-directory "~/dev/elixir/mythoven")) (projectile-find-file)))
       :desc "Project Brainstorm"     "b" (lambda () (interactive) (find-file "~/dev/clojure/mythometry/org/brainstorm.org"))
       :desc "Project Playbook"       "p" (lambda () (interactive) (find-file "~/dev/clojure/mythometry/org/playbook.org"))
       :desc "Kill LSP Ghosts"        "K" #'my/kill-lsp-ghosts))

;; Corfu: keep global completion, but never in org-mode buffers.
(after! corfu
  (let ((entry (car-safe global-corfu-modes)))
    (if (and (listp entry) (eq (car entry) 'not))
        (unless (memq 'org-mode (cdr entry))
          (setcdr entry (cons 'org-mode (cdr entry))))
      (setq global-corfu-modes '((not org-mode)))))
  ;; Re-enable global mode so exclusion changes apply immediately on reload.
  (when (bound-and-true-p global-corfu-mode)
    (global-corfu-mode -1)
    (global-corfu-mode 1)))

;; Org-Mode: Thinking & Playbook setup
(after! org
  ;; In org buffers, prioritize prose editing over popup completion UIs.
  (defun my/org-writing-setup ()
    (setq-local corfu-auto nil)
    (when (bound-and-true-p corfu-mode)
      (corfu-mode -1))
    (when (bound-and-true-p company-mode)
      (company-mode -1))
    (visual-line-mode 1))
  (add-hook 'org-mode-hook #'my/org-writing-setup)
  ;; Apply immediately to already-open org buffers on config reload.
  (dolist (buf (buffer-list))
    (with-current-buffer buf
      (when (derived-mode-p 'org-mode)
        (my/org-writing-setup))))
  (setq org-capture-templates
        '(("b" "Brainstorm Idea" entry
           (file+headline "~/dev/clojure/mythometry/org/brainstorm.org" "Inbox")
           "* %?\n%i\n%a" :prepend t)
          ("p" "Playbook Snippet" entry
           (file+headline "~/dev/clojure/mythometry/org/playbook.org" "Snippets")
           "* %?\n#+begin_src %^{language}\n%i\n#+end_src\n%a" :prepend t)))
  (map! :map org-mode-map
        :localleader
        (:prefix ("i" . "insert")
         :desc "Insert zoned timestamp" "z" #'my/org-insert-zoned-timestamp)))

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

(setq evil-escape-delay 0.2) ; Only escapes if typed quickly (200ms)
(setq evil-escape-key-sequence "fd")
(map! :i "C-q" #'evil-normal-state)

;; Better Folding
(map! :n [tab] #'+fold/toggle
      :n "TAB" #'+fold/toggle)

;; Hover documentation: readable floating docs for LSP/eglot buffers
(setq eldoc-idle-delay 0.15
      eldoc-echo-area-use-multiline-p nil)

(use-package! eldoc-box
  :hook (eglot-managed-mode . eldoc-box-hover-at-point-mode)
  :init
  (setq eldoc-box-clear-with-C-g t
        eldoc-box-only-multi-line t
        eldoc-box-max-pixel-width 760
        eldoc-box-max-pixel-height 420
        eldoc-box-offset '(16 12 18))
  :config
  (set-face-attribute 'eldoc-box-border nil :background "#3b4261")
  (set-face-attribute 'eldoc-box-body nil :background "#1f2335"))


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
