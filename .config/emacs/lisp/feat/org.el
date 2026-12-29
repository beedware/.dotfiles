;;; org.el --- Org configuration -*- lexical-binding: t; -*-

(defconst conf/journal-directory
  (file-truename (expand-file-name "~/Compendium/Journal/")))

(defun conf/journal-file (file)
  "Return FILE inside `conf/journal-directory'."
  (expand-file-name file conf/journal-directory))

(defun conf/org-find-file ()
  "Find an Org file under `org-directory', skipping dotfiles and dot directories."
  (interactive)
  (require 'org)
  (unless (file-directory-p org-directory)
    (user-error "Org directory not found: %s" org-directory))
  (let ((files
         (directory-files-recursively
          org-directory "\\`[^.][^/]*\\.org\\'" nil
          (lambda (directory)
            (not (string-prefix-p "." (file-name-nondirectory
                                       (directory-file-name directory))))))))
    (unless files
      (user-error "No Org files found in %s" org-directory))
    (let* ((names (mapcar (lambda (file) (file-relative-name file org-directory))
                          files))
           (name (completing-read "Find Org file: " names nil t)))
      (find-file (expand-file-name name org-directory)))))

(defun conf/org-agenda-skip-hijri-outside-day-view ()
  "Hide Hijri entries unless the agenda is showing a single day."
  (when (and (equal buffer-file-name (conf/journal-file "hijri.org"))
             (not (and (buffer-live-p org-agenda-buffer)
                       (eq (buffer-local-value 'org-agenda-current-span
                                               org-agenda-buffer)
                           'day))))
    (point-max)))

(use-package org
  :ensure nil
  :bind (("C-c a" . org-agenda)
         ("C-c c" . org-capture)
         ("C-c l" . org-store-link)
         ("C-c o f" . conf/org-find-file))
  :config
  (setq org-ellipsis "..."
        org-startup-folded 'content
        org-startup-indented t
        org-hide-leading-stars t
        org-adapt-indentation nil
        org-return-follows-link t
        org-log-done 'time
        org-log-into-drawer t
        org-use-speed-commands t
        org-src-fontify-natively t
        org-src-tab-acts-natively t
        org-edit-src-content-indentation 0
        org-tags-column 0)

  (setq org-todo-keywords
        '((sequence "TODO(t)" "PROG(p)" "WAIT(w)" "|"
                    "DONE(d)" "KILL(k)")))

  (setq org-directory conf/journal-directory)

  (setq org-agenda-files
        (mapcar #'conf/journal-file
                '("folio.org" "kings.org" "hijri.org" "sched.org")))

  (setq org-default-notes-file (conf/journal-file "folio.org"))

  (setq org-capture-templates
        `(("f" "Folio" entry
           (file ,(conf/journal-file "folio.org"))
           "* %<%Y%m%d/%H%M%S> - %?"
           :prepend t
           :empty-lines-before 0)
          ("i" "Inbox" entry
           (file ,(conf/journal-file "folio.org"))
           "* %<%Y%m%d/%H%M%S> %^{Title} :inbox:\n\n%?"
           :prepend t
           :empty-lines-before 0)
          ("m" "Mark" entry
           (file ,(conf/journal-file "marks.org"))
           "* %^{Title} %^g\n:PROPERTIES:\n:REPLACE: %^{REPLACE}\n:END:\n\n%?"
           :after-finalize ,(lambda ()
                              (let ((default-directory conf/journal-directory))
                                (call-process
                                 (expand-file-name "~/Compendium/Journal/.scripts/format")
                                 nil nil nil "-s" "marks.org"))))
          ("n" "Name" entry
           (file ,(conf/journal-file "names.org"))
           "* %^{Name}\n:PROPERTIES:\n:PHONE: %^{Phone}\n:EMAIL: %^{Email}\n:ADDRESS: %^{Address}\n:END:\n\n%?\n\n** %\\1's birthday\n%^{Birthday}t")
          ("d" "Device" item
           (file+headline ,(conf/journal-file "names.org") "Devices")
           "- %^{Name} : %^{Description}"
           :empty-lines-before 0)
          ("t" "Task" entry
           (file ,(conf/journal-file "sched.org"))
           "* TODO %^{Title} %^g\n%?"
           :prepend t
           :empty-lines-before 0)
          ("e" "Event" entry
           (file ,(conf/journal-file "sched.org"))
           "* %^{Title} %^g\n%?"
           :prepend t
           :empty-lines-before 0)))

  (setq org-refile-targets `((,(mapcar #'conf/journal-file
                                     '("folio.org" "sched.org" "trail.org"))
                              :maxlevel . 2))
        org-refile-use-outline-path 'file
        org-reverse-note-order t
        org-outline-path-complete-in-steps nil
        org-agenda-window-setup 'current-window
        org-agenda-span 'day
        org-agenda-skip-function-global #'conf/org-agenda-skip-hijri-outside-day-view
        org-agenda-use-time-grid nil
        org-agenda-scheduled-leaders '("" "")
        org-agenda-deadline-leaders '("" "" "")
        org-agenda-start-with-log-mode nil
        org-agenda-skip-scheduled-if-done t
        org-agenda-skip-deadline-if-done t
        org-deadline-warning-days 0
        org-agenda-inhibit-startup t
        org-agenda-skip-deadline-prewarning-if-scheduled t
        org-agenda-custom-commands
        '(("b" "Backlog"
           ((todo ""
                  ((org-agenda-overriding-header "Backlog")
                   (org-agenda-skip-function
                    '(org-agenda-skip-entry-if 'notdeadline 'scheduled))))
            (todo ""
                  ((org-agenda-overriding-header "")
                   (org-agenda-skip-function
                    '(org-agenda-skip-entry-if 'scheduled 'deadline)))))
           ((org-agenda-block-separator nil)
            (org-agenda-sorting-strategy '(priority-down deadline-up category-keep)))))))

(provide 'feat/org)
;;; org.el ends here
