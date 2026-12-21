;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; (setq debug-on-error t)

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
;; - `doom-unicode-font' -- for unicode glyphs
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
(setq doom-theme 'ef-dream)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")

(after! epg
  (setq epg-pinentry-mode 'loopback))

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
(setq display-time-24hr-format t)
(setq display-time-day-and-date t)
(display-time-mode -1)

(use-package! fuzzy-clock
  :config
  (setq fuzzy-clock-fuzziness 'part-of-day)
  (setq fuzzy-clock-update-interval 3600)
  (fuzzy-clock-mode 1))

(let ((local-bin (expand-file-name "~/.local/bin")))
  (when (file-directory-p local-bin)
    (setenv "PATH" (concat local-bin path-separator (getenv "PATH")))
    (add-to-list 'exec-path local-bin)))

(let ((splash-image "/home/alkc/.config/emacs/modules/ui/doom-dashboard/M-x_butterfly.png"))
  (when (file-exists-p splash-image)
    (setq fancy-splash-image splash-image)))

;; Store backups centrally.
(setq backup-directory-alist `(("." . "~/.saves")))
(setq backup-by-copying t)
(setq delete-old-versions t
      kept-new-versions 6
      kept-old-versions 2
      version-control t)

;; Allow theme changes without confirmation.
(setq custom-safe-themes t)

(use-package! heaven-and-hell
  :config
  (setq heaven-and-hell-theme-type 'dark)
  (setq heaven-and-hell-themes
        '((light . (modus-operandi))
          (dark . (ef-dream))))
  (setq heaven-and-hell-load-theme-no-confirm t)
  :hook (after-init . heaven-and-hell-init-hook)
  :bind ("C-c t h" . heaven-and-hell-toggle-theme))

(setq confirm-kill-emacs nil)

(setq projectile-project-search-path '("~/projects/"))
(setopt display-fill-column-indicator-column 100)

;; Keep nallo changelogs in plain text, regardless of other Markdown files.
(add-to-list 'auto-mode-alist '("/nallo/CHANGELOG\\.md\\'" . fundamental-mode))

(use-package! python-mode
  :hook (python-mode . display-fill-column-indicator-mode))

(defun alkc/csv-display-setup ()
  "Align CSV and TSV records and keep the first row visible."
  (visual-line-mode -1)
  (setq-local truncate-lines t
              csv-align-max-width most-positive-fixnum)
  (csv-align-mode 1)
  (unless (bound-and-true-p csv--header-line)
    (csv-header-line)))

(use-package! csv-mode
  :hook (csv-mode . alkc/csv-display-setup)
  :bind (:map csv-mode-map
              ("C-c t l" . toggle-truncate-lines)))

(use-package! nextflow-mode
  :config
  (set-docsets! 'nextflow-mode "Groovy")
  :init
  (add-hook 'nextflow-mode-hook #'lsp-deferred))

(use-package! lsp-mode
  :config
  (setq lsp-nextflow-server-file "/home/alkc/.config/emacs/.local/etc/lsp/nextflow-language-server-26.04.4.jar"))

(use-package! quiver
  :hook (lsp-managed-mode . quiver-lsp-mode-setup))

(after! apheleia
  (setf (alist-get 'shfmt apheleia-formatters)
        '("shfmt" "-i" "4" "-filename" filepath "-")))

;; Connect to `main` workspace in new emacsclient sessions
(setq persp-emacsclient-init-frame-behaviour-override "main")

;; Run the custom layout after Doom switches to the project's workspace.
(setq +workspaces-switch-project-function #'alkc/projectile-open-project)

;; Use the Docker Compose plugin instead of docker-compose.
(eval-after-load 'docker-compose
  '(setq docker-compose-command "docker compose"))

(use-package! nov
  :config
  (add-to-list 'auto-mode-alist '("\\.epub\\'" . nov-mode)))

(map! "C-c T" #'+vterm/toggle)

(after! vterm
  (add-to-list 'vterm-environment "EMACS_VTERM=1")

  ;; TODO: Check shells that skip .bashrc and its aliases.
  (setq vterm-tramp-shells '(("docker" "sh")
                             ("ssh" "bash -l")))

  (defun alkc/vterm-ssh-disconnect ()
    "Send the OpenSSH disconnect escape at the start of an input line."
    (interactive)
    (vterm-send-return)
    (vterm-send-string "~."))

  (keymap-set vterm-mode-map "C-c C-." #'alkc/vterm-ssh-disconnect))

(defun alkc/insert-docker-host-ip ()
  "Insert the default Docker bridge host IP at point."
  (interactive "*")
  (insert "172.17.0.1"))

(use-package! consult
  ;; Free up C-' for Avy.
  :bind ("M-'" . consult-imenu))

(use-package! avy
  :init
  (define-key isearch-mode-map (kbd "C-'") 'avy-isearch)
  :bind (("C-ä"     . avy-goto-char)
         ("C-'"     . avy-goto-char-2)
         ("M-ä"     . avy-goto-char-timer)
         ("M-g g"   . avy-goto-line)
         ("M-g M-g" . avy-goto-line)
         ("M-g w"   . avy-goto-word-1)
         ("M-g e"   . avy-goto-word-0)
         ("M-g k r" . avy-kill-region))
  :config
  (setq avy-timeout-seconds 0.8)
  (setq avy-all-windows t))

(load! "lisp/ai")

(load! "lisp/org")

;; Replace the default spelling shortcut.
(global-unset-key (kbd "M-$"))
(map! "M-å" #'ispell-word)

(after! ispell
  (let* ((alkc/ispell-dictionaries '("sv_SE" "en_US" "pl_PL"))
         (alkc/ispell-dictionary (mapconcat #'identity alkc/ispell-dictionaries ",")))
    (setq ispell-program-name "hunspell"
          ispell-really-hunspell t
          ispell-dictionary alkc/ispell-dictionary)
    (when (fboundp 'ispell-hunspell-add-multi-dic)
      (ispell-set-spellchecker-params)
      (let* ((available-dictionaries (mapcar #'car ispell-hunspell-dict-paths-alist))
             (installed-dictionaries
              (delq nil
                    (mapcar (lambda (dictionary)
                              (and (member dictionary available-dictionaries)
                                   dictionary))
                            alkc/ispell-dictionaries))))
        (setq ispell-dictionary (mapconcat #'identity installed-dictionaries ","))
        (when installed-dictionaries
          (ispell-hunspell-add-multi-dic ispell-dictionary))))))

(when (string= (system-name) "RS30211241")
  (load-file "/home/alkc/.local/SMD-dotfiles/smd.el"))

(defun alkc/split-window-right-and-focus ()
  "Split the selected window to the right and move focus to the new window."
  (interactive)
  (split-window-right)
  (other-window 1))

(defun alkc/split-window-below-and-focus ()
  "Split the selected window below and move focus to the new window."
  (interactive)
  (split-window-below)
  (other-window 1))

(defun alkc/magit-status-other-window ()
  (interactive)
  (alkc/split-window-right-and-focus)
  (let ((magit-window (selected-window)))
    (set-window-parameter magit-window 'magit-dedicated t)
    (magit-status)
    (let ((magit-buffer (current-buffer)))
      (add-hook 'kill-buffer-hook
                (lambda ()
                  (when (and (window-live-p magit-window)
                             (eq (window-buffer magit-window) magit-buffer))
                    (ignore-errors
                      (delete-window magit-window))))
                nil t))))

(after! magit
  (map! "C-x G" #'alkc/magit-status-other-window))

(after! avy
  (defun alkc/avy-action-embark (pt)
    (unwind-protect
        (save-excursion
          (goto-char pt)
          (embark-act))
      (select-window
       (cdr (ring-ref avy-ring 0))))
    t)

  (defun alkc/avy-action-helpful (pt)
    (save-excursion
      (goto-char pt)
      (helpful-at-point))
    (select-window
     (cdr (ring-ref avy-ring 0)))
    t)

  (setf (alist-get ?H avy-dispatch-alist) 'alkc/avy-action-helpful)
  (setf (alist-get ?. avy-dispatch-alist) 'alkc/avy-action-embark))

(after! projectile
  (setq projectile-current-project-on-switch 'keep)
  (defun alkc/projectile-agent-shell-session-strategy (context)
    "Ask whether to start fresh or resume the latest session in CONTEXT."
    (let* ((session (seq-first (alist-get :sessions context)))
           (title (alist-get 'title session))
           (updated (alist-get 'updatedAt session))
           (new "Start a new default shell")
           (latest (when session
                     (format "Resume latest: %s%s"
                             (if (and title (not (string-blank-p title)))
                                 title
                               (alist-get 'sessionId session))
                             (if updated (format " (%s)" updated) "")))))
      (if (equal (completing-read "Project agent shell: "
                                  (delq nil (list new latest))
                                  nil t nil nil new)
                 new)
          'new
        'latest)))

  (defun alkc/projectile-open-project (root)
    "Show status or Dired for project ROOT alongside the chosen agent shell."
    (let* ((default-directory (file-name-as-directory root))
           ;; Match Agent Shell's default: the most recently used project shell.
           (shell-buffer (when (fboundp 'agent-shell-project-buffers)
                           (car (agent-shell-project-buffers default-directory)))))
      (if (locate-dominating-file default-directory ".git")
          (magit-status default-directory)
        (dired default-directory))
      (let ((ignore-window-parameters t))
        (delete-other-windows))
      (let ((split-width-threshold 0))
        (when (window-splittable-p (selected-window) t)
          (unless (buffer-live-p shell-buffer)
            (require 'agent-shell)
            (setq shell-buffer
                  (agent-shell--start
                   :config agent-shell-preferred-agent-config
                   :cwd root
                   :no-focus t
                   :new-session t
                   :session-strategy
                   #'alkc/projectile-agent-shell-session-strategy)))
          (when (buffer-live-p shell-buffer)
            (set-window-buffer (split-window-right) shell-buffer))))))

  ;; Disable projectile project detection for remote buffers. Fixes issue where switching remote
  ;; dirs in tramp took 5-12 seconds as projectile searched dir structure for some project file.
  (defun alkc/projectile-track-known-projects-skip-remote-a (orig-fn &rest args)
    (unless (file-remote-p default-directory)
      (apply orig-fn args)))

  (advice-add #'projectile-track-known-projects-find-file-hook
              :around #'alkc/projectile-track-known-projects-skip-remote-a))

;; General editing and window shortcuts.
(map!
 "M-n" #'forward-paragraph
 "M-p" #'backward-paragraph
 "M-o" #'other-window
 "C-<tab>" #'next-buffer
 "C-<iso-lefttab>" #'previous-buffer
 "C-c i d" #'alkc/insert-docker-host-ip
 "C-x 2" #'alkc/split-window-below-and-focus
 "C-x 3" #'alkc/split-window-right-and-focus
 "C-x O" #'+popup/other)

(after! embark
  (keymap-set embark-identifier-map "o" #'xref-find-definitions-other-window)
  (keymap-set embark-file-map "SPC" #'view-file-other-window)
  (keymap-set embark-file-map "-" #'embark-dired-jump)
  (keymap-unset embark-region-map "$")
  (keymap-unset embark-identifier-map "$")
  (keymap-unset embark-prose-map "$")
  (keymap-set embark-region-map "w" #'ispell-region)
  (keymap-set embark-identifier-map "w" #'ispell-word)
  (keymap-set embark-prose-map "w" #'ispell-region))

(after! project
  ;; Move the native project prefix from C-x p to C-x P, leaving C-x p
  ;; available for the built-in minibuffer switcher again.
  (define-key ctl-x-map (kbd "P") project-prefix-map)
  (define-key ctl-x-map (kbd "p") #'switch-to-minibuffer))

(use-package! wizard
  :bind ("C-x x w" . wizard-reload-current-buffer))
