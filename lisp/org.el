;;; org.el --- Org, agenda, capture, and dashboard configuration. -*- lexical-binding: t; -*-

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
  (setq org-default-notes-file     (concat org-directory "soppa.org"))
  ;; ORG-CAPTURE
  (setq +org-capture-notes-file    (concat org-directory "soppa.org"))
  (setq +org-capture-todo-file     (concat org-directory "soppa.org"))
  (setq +org-capture-projects-file (concat org-directory "soppa.org"))
  (setq +org-capture-calendar-file (concat org-directory "calendar.org"))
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
           "* %U %?\n%i" :prepend t))))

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
  :hook org-mode)

(use-package! denote
  :commands denote
  :config
  (setq denote-directory (expand-file-name "notes/" org-directory)))

(defun alkc/org-capture-journal ()
  "Open a capture buffer using the journal template."
  (interactive)
  (org-capture nil "j"))

(defun alkc/org-soppa ()
  "Dive straight into soup"
  (interactive)
  (switch-to-buffer (find-file-noselect "~/org/soppa.org")))

(map! "C-c j" #'alkc/org-capture-journal
      "C-c A" #'alkc/org-agenda-now
      "C-c N" #'alkc/org-soppa)
