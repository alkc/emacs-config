;;; ai.el --- GPTel, QA sidebar, and Agent Shell configuration. -*- lexical-binding: t; -*-

(use-package! gptel
  :config
  (setq gptel-backend (gptel-make-openai-oauth "OpenAI-sub")
        gptel-model 'gpt-6.1-terra)
  (add-hook 'gptel-post-response-functions #'gptel-end-of-response)
  (add-hook 'gptel-post-stream-hook #'gptel-auto-scroll))

(defconst alkc/gptel-qa-system-message
  "
- Answer directly in a clear, concise, matter-of-fact style.
- Lead with the answer and avoid preambles, tangents, and closing pleasantries.
- Use short paragraphs; number steps only when the user needs to take several actions.
- Treat Org #+begin_example and #+end_example markers as delimiters around selected text. Focus on their contents, and explain the markers only if asked.
- If the user sends code without a question, briefly explain what it does and any important behavior or uncertainty.
- If the user sends only a technical term, define it in a few sentences.
- Treat other context-free input as a request for a brief explanation. Expand when the user asks for detail."
  "Instructions for the reusable QA session.")

(defun alkc/gptel-qa-buffer ()
  "Return the reusable *QA* gptel buffer, creating it if needed."
  (or (get-buffer "*QA*")
      (progn
        (require 'gptel)
        (let ((buffer (gptel "*QA*")))
          (with-current-buffer buffer
            (setq-local gptel-model 'gpt-6.1-terra
                        gptel--system-message alkc/gptel-qa-system-message))
          buffer))))

(defun alkc/gptel-qa-open ()
  "Open and focus the QA sidebar, remembering the previous window.
Move to the trailing empty Org prompt when present."
  (let* ((previous (selected-window))
         (buffer (alkc/gptel-qa-buffer))
         (window (or (get-buffer-window buffer)
                     (display-buffer-in-side-window
                      buffer '((side . right) (window-width . 0.33))))))
    (unless (eq previous window)
      (set-window-parameter window 'alkc/qa-previous-window previous))
    (select-window window)
    (let ((prompt-end
           (save-excursion
             (goto-char (point-max))
             (save-match-data
               (when (re-search-backward "^\\(\\*+ +\\)[\n \t]*\\'" nil t)
                 (match-end 1))))))
      (when prompt-end
        (goto-char prompt-end)))))

(defun alkc/gptel-qa-region (beg end)
  "Add the active region from BEG to END to the QA sidebar."
  (interactive (if (use-region-p)
                   (list (region-beginning) (region-end))
                 (user-error "Select text first")))
  (let ((text (buffer-substring-no-properties beg end)))
    (require 'org)
    (alkc/gptel-qa-open)
    (goto-char (point-max))
    (unless (bolp) (insert "\n"))
    (insert "\n#+begin_example\n" (org-escape-code-in-string text))
    (unless (bolp) (insert "\n"))
    (insert "#+end_example\n\n")))

(defun alkc/show-gptel-qa (&optional send)
  "Copy the active region to *QA*, or toggle its sidebar.
With prefix argument SEND, require a region, send it from QA and
return focus to the original window with the region deactivated.
Otherwise, leave it for editing."
  (interactive "P")
  (when (and send (not (use-region-p)))
    (user-error "Select text first to send it to QA"))
  (cond
   ((use-region-p)
    (let ((previous (selected-window)))
      (alkc/gptel-qa-region (region-beginning) (region-end))
      (when send
        (gptel-send)
        (when (window-live-p previous)
          (select-window previous)
          (deactivate-mark)))))
   ((get-buffer-window "*QA*")
    (let* ((window (get-buffer-window "*QA*"))
           (previous (window-parameter window 'alkc/qa-previous-window)))
      (quit-window nil window)
      (when (window-live-p previous)
        (select-window previous))))
   (t (alkc/gptel-qa-open))))

(map! "C-c Q" #'alkc/show-gptel-qa)

(after! embark
  (keymap-set embark-general-map "?" #'gptel-quick))

(after! gptel-magit
  (setq gptel-magit-model 'gpt-6-luna
        gptel-magit-commit-prompt
        "Summarize the main change in the staged diff in one short Git commit subject.

- Start with a lowercase imperative verb and aim for 3 to 5 words.
- Use only the words needed to identify the change. Omit file names and secondary details unless they are essential.
- Do not use Conventional Commits types or scope prefixes such as feat:, chore:, fix(parser):, (feat), or (chore).
- Return only the subject, without a body, ending punctuation, Markdown, or commentary.

Example for a diff that changes the default gptel models: update gptel models"))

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
  :bind (("C-c f a" . alkc/agent-shell-emacs-config)
         ("C-c o a" . agent-shell)
         ("C-x A" . agent-shell-switch-buffer)))
