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

;; Comment out not to skip over underscores when moving by word
;; For a majority of programming languages, an underscore is part of a word or symbol.
;;(modify-syntax-entry  ?_ "w" (standard-syntax-table))

(let ((splash-image "/home/alkc/.config/emacs/modules/ui/doom-dashboard/M-x_butterfly.png"))
  (when (file-exists-p splash-image)
    (setq fancy-splash-image splash-image)))

;; Setup central bkp dir:
(setq backup-directory-alist `(("." . "~/.saves")))
(setq backup-by-copying t)
(setq delete-old-versions t
      kept-new-versions 6
      kept-old-versions 2
      version-control t)

;; SHUT UP:
(setq custom-safe-themes t)

;; Config dark/light mode switcher
(use-package! heaven-and-hell
  :config
  (setq heaven-and-hell-theme-type 'dark) ;; Omit to use light by default
  (setq heaven-and-hell-themes
        '(
          (light . (modus-operandi))
          (dark . (ef-dream))
          )
        ) 
  (setq heaven-and-hell-load-theme-no-confirm t)
  :hook (after-init . heaven-and-hell-init-hook)
  :bind ("C-c t h" . heaven-and-hell-toggle-theme))

(setq confirm-kill-emacs nil)

(setq projectile-project-search-path '("~/projects/" ))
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

;; NEXTFLOW:

(use-package! nextflow-mode
  :config
  (set-docsets! 'nextflow-mode "Groovy")
  :init
  (add-hook 'nextflow-mode-hook #'lsp-deferred)
  )

(use-package! lsp-mode
  :config
  (setq lsp-nextflow-server-file "/home/alkc/.config/emacs/.local/etc/lsp/nextflow-language-server-26.04.4.jar")
  )


;; Connect to `main` workspace in new emacsclient sessions
(setq persp-emacsclient-init-frame-behaviour-override "main")

;; Use the docker compose plugin instead if docker-compose
(eval-after-load 'docker-compose
  '(setq docker-compose-command "docker compose"))

(use-package! nov
  :config
  (add-to-list 'auto-mode-alist '("\\.epub\\'" . nov-mode))
  )


(after! vterm
  (add-to-list 'vterm-environment "EMACS_VTERM=1")

  ;; TODO: Sometimes opens non-login shell? W/O sourcing .bashrc + precious aliases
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

(use-package! avy
  :init
  (define-key isearch-mode-map (kbd "C-'") 'avy-isearch)
  :bind (("C-ä"     . avy-goto-char      )
         ("C-'"     . avy-goto-char-2    )
         ("M-ä"     . avy-goto-char-timer)
         ("M-g g"   . avy-goto-line      )
         ("M-g M-g" . avy-goto-line      )
         ("M-g w"   . avy-goto-word-1    )
         ("M-g e"   . avy-goto-word-0    )
         ("M-g k r" . avy-kill-region    )
         )
  :config
  (setq avy-timeout-seconds 0.8)
  (setq avy-all-windows t))

(use-package! gptel
  :config
  (setq gptel-backend (gptel-make-openai-oauth "OpenAI-sub")
        gptel-model 'gpt-5.6-luna)
  (add-hook 'gptel-post-response-functions #'gptel-end-of-response)
  (add-hook 'gptel-post-stream-hook #'gptel-auto-scroll))

(defun alkc/gptel-qa-buffer ()
  "Return the reusable *QA* gptel buffer, creating it if needed."
  (or (get-buffer "*QA*")
      (progn
        (require 'gptel)
        (let ((buffer (gptel "*QA*")))
          (with-current-buffer buffer
            (setq-local gptel-model 'gpt-5.6-sol)
            ;; (local-set-key (kbd "C-c s") #'alkc/gptel-qa-send-and-return)
            (setq-local gptel--system-message
                        "
- Answer directly in a clear, concise, matter-of-fact style.
- Lead with the answer and avoid preambles, tangents, and closing pleasantries.
- Use short paragraphs; number steps only when the user needs to take several actions.
- Treat Org #+begin_example and #+end_example markers as delimiters around selected text. Focus on their contents, and explain the markers only if asked.
- If the user sends code without a question, briefly explain what it does and any important behavior or uncertainty.
- If the user sends only a technical term, define it in a few sentences.
- Treat other context-free input as a request for a brief explanation. Expand when the user asks for detail."))
          buffer))))

(defun alkc/gptel-qa (question)
  "Ask QUESTION in the reusable *QA* gptel session."
  (interactive (list (read-string "Ask QA: ")))
  (when (string-blank-p question)
    (user-error "Question cannot be empty"))
  (let ((buffer (alkc/gptel-qa-buffer)))
    (with-current-buffer buffer
      (goto-char (point-max))
      (insert question)
      (gptel-send))
    (pop-to-buffer buffer)))

(defun alkc/gptel-qa-region (beg end)
  "Add the active region from BEG to END to the QA sidebar."
  (interactive (if (use-region-p)
                   (list (region-beginning) (region-end))
                 (user-error "Select text first")))
  (let* ((text (buffer-substring-no-properties beg end))
         (previous (selected-window))
         (buffer (alkc/gptel-qa-buffer))
         (window (or (get-buffer-window buffer)
                     (display-buffer-in-side-window
                      buffer '((side . right) (window-width . 0.33))))))
    (with-current-buffer buffer
      (goto-char (point-max))
      (unless (bolp) (insert "\n"))
      (insert "\n#+begin_example\n" (org-escape-code-in-string text))
      (unless (bolp) (insert "\n"))
      (insert "#+end_example\n\n"))
    (unless (eq previous window)
      (set-window-parameter window 'alkc/qa-previous-window previous))
    (select-window window)
    (goto-char (point-max))))

(defun alkc/show-gptel-qa ()
  "Send the active region to *QA*, or toggle its sidebar.
Focus the trailing empty Org prompt when opening the sidebar."
  (interactive)
  (if (use-region-p)
      (call-interactively #'alkc/gptel-qa-region)
    (let ((buffer (alkc/gptel-qa-buffer)))
      (if-let* ((window (get-buffer-window buffer)))
          (let ((previous (window-parameter window 'alkc/qa-previous-window)))
            (quit-window nil window)
            (when (window-live-p previous)
              (select-window previous)))
        (let* ((previous (selected-window))
               (window (display-buffer-in-side-window
                        buffer '((side . right) (window-width . 0.33)))))
          (when (window-live-p window)
            (set-window-parameter window 'alkc/qa-previous-window previous)
            (select-window window)
            (let ((prompt-end
                   (save-excursion
                     (goto-char (point-max))
                     (save-match-data
                       (when (re-search-backward "^\\(\\*+ +\\)[\n \t]*\\'" nil t)
                         (match-end 1))))))
              (when prompt-end
                (goto-char prompt-end)))))))))

(with-eval-after-load 'gptel-magit
  (setq gptel-magit-model 'gpt-5.6-luna
        gptel-magit-commit-prompt
        "Write a short, clear Git commit message summarizing the staged diff.

- Use a plain subject line, ideally under 60 characters.
- Do not use Conventional Commits types or scope prefixes such as feat:, chore:, fix(parser):, (feat), or (chore).
- Capitalize the subject, use the imperative mood, and omit ending punctuation.
- Add a concise body after a blank line only when useful.
- Return only the commit message, without Markdown fences or commentary.
- Do Not Capitalize Every Word Like This"
        )
  )

(defun alkc/agent-shell-emacs-config ()
  "Open or create an agent shell for the active Doom config directory."
  (interactive)
  (let ((default-directory (file-name-as-directory
                            (expand-file-name doom-user-dir))))
    (agent-shell)))

(use-package! agent-shell
  :config
  ;; Keep typing q even if the inherited comint map binds it to quit-window.
  (keymap-set agent-shell-mode-map "q" #'self-insert-command)
  (setq agent-shell-openai-authentication
        (agent-shell-openai-make-authentication :login t))
  (setq agent-shell-openai-default-model-id "gpt-6.2-sol"
        agent-shell-openai-default-config-options
        '(("reasoning_effort" . "medium")))
  (setq agent-shell-preferred-agent-config
        (agent-shell-openai-make-codex-config))
  :bind
  (
   ("C-c o a" . agent-shell)
   ("C-x A" . agent-shell-switch-buffer)
   ;; This keybind overrides C-c C-s. Stupid.
   ;; ("C-c C-S" . agent-shell-prompt-steer)
   )
  )


(use-package! org
  :init
  (add-hook! 'org-mode-hook
    (display-line-numbers-mode -1))
  :config
  (require 'org-tempo)
  ;; Org's pcomplete CAPF can fail during Company's idle completion.
  ;; Keep other completion sources and Org's structure templates available.
  (add-hook 'org-mode-hook
            (lambda ()
              (remove-hook 'completion-at-point-functions
                           #'pcomplete-completions-at-point t))
            100)
  (require 'org-habit)
  (setq calendar-week-start-day 1)
  (setq org-hide-emphasis-markers t)
  (setq org-todo-keywords
        '((sequence "TODO(t)" "WAIT(w@)" "PROG(p)" "NEXT(x)" "IDEA(i)"
           "|" "DONE(d)" "NOPE(n@)")))
  (setq org-log-done t)
  (setq org-log-refile 'time)
  (setq org-log-into-drawer t)
  (setq org-startup-folded 'fold)
  (setq org-agenda-include-diary t)
  (setq org-archive-location  "./archive/%s_archive::")
  (setq org-agenda-archives-mode t)
  (setq org-default-notes-file     (concat org-directory "soppa.org"    ))
  ;; ORG-CAPTURE
  (setq +org-capture-notes-file    (concat org-directory "soppa.org"    ))
  (setq +org-capture-todo-file     (concat org-directory "soppa.org"    ))
  (setq +org-capture-projects-file (concat org-directory "soppa.org"    ))
  (setq +org-capture-calendar-file (concat org-directory "calendar.org" ))
  (setq org-capture-templates
        '(("t" "TODO Inbox" entry (file+headline +org-capture-todo-file "Inbox")
           "* TODO %?\n%i" :prepend t)
          ("T" "TODO Inbox w/ link" entry (file+headline +org-capture-todo-file "Inbox")
           "* TODO %?\n%i\n%a" :prepend t)
          ("i" "IDEA Inbox" entry (file+headline +org-capture-todo-file "Inbox")
           "* IDEA %?\n%i" :prepend t)
          ("c" "Calendar" entry (file+headline +org-capture-calendar-file "Inbox")
           "* %?\n%i" :prepend t)
          ("n" "Personal notes" entry (file+headline +org-capture-notes-file "Inbox")
           "* %u %?\n%i" :prepend t)
          ("j" "Journal" entry (file+olp+datetree +org-capture-journal-file)
           "* %U %?\n%i" :prepend t)
          )
        ))

(defun alkc/org-agenda-now ()
  "Open the Now, today, and other tasks agenda."
  (interactive)
  (org-agenda nil "n"))

(let ((entry (or (assoc "Now, today, and other tasks" +dashboard-menu-sections)
                 (assoc "Open org-agenda" +dashboard-menu-sections))))
  (when entry
    (setcar entry "Now, today, and other tasks")
    (setcdr entry (plist-put (cdr entry) :action #'alkc/org-agenda-now))
    (setq +dashboard-menu-sections
          (cons entry (delq entry +dashboard-menu-sections)))))
(define-key +dashboard-mode-map [remap org-agenda] #'alkc/org-agenda-now)

(defun alkc/org-agenda-next-first (a b)
  "Sort agenda entries A and B with the next tag first."
  (let ((a-next (member "next" (get-text-property 0 'tags a)))
        (b-next (member "next" (get-text-property 0 'tags b))))
    (cond ((and a-next (not b-next)) -1)
          ((and b-next (not a-next)) 1))))

(after! org-agenda
  (add-to-list 'org-agenda-custom-commands
               '("n" "Now, today, and other tasks"
                 ((tags-todo "now"
                             ((org-agenda-overriding-header "Now")))
                  (agenda ""
                          ((org-agenda-span 1)
                           (org-agenda-start-day "0d")
                           (org-agenda-overriding-header "Today")))
                  (tags-todo "-now"
                             ((org-agenda-overriding-header "Other tasks")
                              (org-agenda-cmp-user-defined #'alkc/org-agenda-next-first)
                              (org-agenda-sorting-strategy
                               '(user-defined-up priority-down category-keep))))))))

(use-package! org-appear
  :init
  (setq org-appear-delay 0.2)
  :hook
  org-mode
  )

(defun alkc/capture-journal ()
  "Open a capture buffer using the journal template."
  (interactive)
  (org-capture nil "j"))

(defun alkc/soppa ()
  "Dive straight into soup"
  (interactive)
  (switch-to-buffer (find-file-noselect "~/org/soppa.org")))

(after! ispell
  (let* ((my/ispell-dictionaries '("sv_SE" "en_US" "pl_PL"))
         (my/ispell-dictionary (mapconcat #'identity my/ispell-dictionaries ",")))
    (setq ispell-program-name "hunspell"
          ispell-really-hunspell t
          ispell-dictionary my/ispell-dictionary)
    (when (fboundp 'ispell-hunspell-add-multi-dic)
      (ispell-set-spellchecker-params)
      (let* ((available-dictionaries (mapcar #'car ispell-hunspell-dict-paths-alist))
             (installed-dictionaries
              (delq nil
                    (mapcar (lambda (dictionary)
                              (and (member dictionary available-dictionaries)
                                   dictionary))
                            my/ispell-dictionaries))))
        (setq ispell-dictionary (mapconcat #'identity installed-dictionaries ","))
        (when installed-dictionaries
          (ispell-hunspell-add-multi-dic ispell-dictionary))))))

(when (string= (system-name) "RS30211241")
  (load-file "/home/alkc/.local/SMD-dotfiles/smd.el"))

(defun my/split-window-right-and-focus ()
  "Split the selected window to the right and move focus to the new window."
  (interactive)
  (split-window-right)
  (other-window 1))

(defun my/split-window-below-and-focus ()
  "Split the selected window below and move focus to the new window."
  (interactive)
  (split-window-below)
  (other-window 1))


(defun my/magit-status-other-window ()
  (interactive)
  (my/split-window-right-and-focus)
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


(after! avy

  ;; ACTIONS
  (defun avy-action-embark (pt)
    (unwind-protect
        (save-excursion
          (goto-char pt)
          (embark-act))
      (select-window
       (cdr (ring-ref avy-ring 0))))
    t)
  
  (defun avy-action-helpful (pt)
    (save-excursion
      (goto-char pt)
      (helpful-at-point))
    (select-window
     (cdr (ring-ref avy-ring 0)))
    t)

  ;; AVY KEYMAP
  (setf (alist-get ?H avy-dispatch-alist) 'avy-action-helpful)
  (setf (alist-get ?. avy-dispatch-alist) 'avy-action-embark)
  )

(after! projectile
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

  (defun alkc/projectile-open-project ()
    "Show project status or Dired alongside the chosen agent shell."
    (let* ((root (projectile-project-root))
           (default-directory root)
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

  (setq projectile-switch-project-action #'alkc/projectile-open-project)

  ;; Disable projectile project detection for remote buffers. Fixes issue where switching remote
  ;; dirs in tramp took 5-12 seconds as projectile searched dir structure for some project file.
  (defun my/projectile-track-known-projects-skip-remote-a (orig-fn &rest args)
    (unless (file-remote-p default-directory)
      (apply orig-fn args)))

  (advice-add #'projectile-track-known-projects-find-file-hook
              :around #'my/projectile-track-known-projects-skip-remote-a)
  )

;; Custom keybindings
;; Package :bind declarations stay with use-package! to preserve autoloading.
;; Dashboard remapping, agent-shell's typing fix, and Avy dispatch actions
;; stay with the setup they customize.

;; Unset ispell:
(global-unset-key (kbd "M-$"))

(map!
 "M-å" #'ispell-word
 "M-n" #'forward-paragraph
 "M-p" #'backward-paragraph
 "M-o" #'other-window
 "C-<tab>" #'next-buffer
 "C-<iso-lefttab>" #'previous-buffer
 ;; Free up C-' for Avy.
 "M-'" #'consult-imenu
 "C-c f a" #'alkc/agent-shell-emacs-config
 "C-c Q" #'alkc/show-gptel-qa
 "C-c i d" #'alkc/insert-docker-host-ip
 "C-x 2" #'my/split-window-below-and-focus
 "C-x 3" #'my/split-window-right-and-focus
 "C-c j" #'alkc/capture-journal
 "C-c A" #'alkc/org-agenda-now
 "C-c N" #'alkc/soppa
 "C-x O" #'+popup/other)

(after! embark
  (keymap-set embark-general-map "?" #'gptel-quick)
  (keymap-set embark-identifier-map "o" #'xref-find-definitions-other-window)
  (keymap-set embark-file-map "SPC" #'view-file-other-window)
  (keymap-set embark-file-map "-" #'embark-dired-jump)
  (keymap-unset embark-region-map "$")
  (keymap-unset embark-identifier-map "$")
  (keymap-unset embark-prose-map "$")
  (keymap-set embark-region-map "w" #'ispell-region)
  (keymap-set embark-identifier-map "w" #'ispell-word)
  (keymap-set embark-prose-map "w" #'ispell-region)
  )

(after! magit
  (map! "C-x G" #'my/magit-status-other-window))

(after! project
  ;; Move the native project prefix from C-x p to C-x P, leaving C-x p
  ;; available for the built-in minibuffer switcher again.
  (define-key ctl-x-map (kbd "P") project-prefix-map)
  (define-key ctl-x-map (kbd "p") #'switch-to-minibuffer))

(use-package! wizard)
;; TODO:  Move to work.el 
(add-to-list 'auto-mode-alist
             '("/nallo/CHANGELOG\\.md\\'" . fundamental-mode))
