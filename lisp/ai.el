;;; ai.el --- GPTel, QA sidebar, and Agent Shell configuration. -*- lexical-binding: t; -*-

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

(defun alkc/gptel-qa-send-and-return ()
  "Send from *QA* and return focus to the previous window.
Signal a user error when invoked outside the QA buffer."
  (interactive)
  (unless (eq (current-buffer) (get-buffer "*QA*"))
    (user-error "Open QA with C-c Q and run this command there"))
  (let ((previous (window-parameter (selected-window) 'alkc/qa-previous-window)))
    (gptel-send)
    (when (and (window-live-p previous)
               (not (eq previous (selected-window))))
      (select-window previous))))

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

(defun alkc/show-gptel-qa (&optional send)
  "Copy the active region to *QA*, or toggle its sidebar.
With prefix argument SEND, require a region, send it from QA and
return focus to the original window with the region deactivated.
Otherwise, leave it for editing.
Focus the trailing empty Org prompt when opening the sidebar."
  (interactive "P")
  (when (and send (not (use-region-p)))
    (user-error "Select text first to send it to QA"))
  (if (use-region-p)
      (let ((previous (selected-window)))
        (alkc/gptel-qa-region (region-beginning) (region-end))
        (when send
          (gptel-send)
          (when (window-live-p previous)
            (select-window previous)
            (deactivate-mark))))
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
