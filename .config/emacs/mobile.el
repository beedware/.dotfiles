;;; mobile.el --- Org on native Android Emacs -*- lexical-binding: t; -*-

;; Install as ~/.emacs.d/init.el. The journal stays in shared storage.
;; If an Org prompt traps you with the keyboard hidden, press Volume Down
;; twice quickly to cancel it, then tap Keys in the header to reopen the keyboard.

;;; Journal and editing

(require 'org)
(setq org-directory (expand-file-name "Compendium/Journal/" "/sdcard/")
      org-default-notes-file (expand-file-name "folio.org" org-directory)
      org-ellipsis "..."
      org-startup-folded 'content
      org-startup-indented t
      org-hide-leading-stars t
      org-return-follows-link t
      org-log-done 'time
      org-log-into-drawer t
      org-use-speed-commands t
      org-tags-column 0
      org-todo-keywords '((sequence "TODO(t)" "PROG(p)" "WAIT(w)" "|"
                                    "DONE(d)" "KILL(k)"))
      org-reverse-note-order t)
(set (if (boundp 'org-src-content-indentation) 'org-src-content-indentation
       'org-edit-src-content-indentation)
     0)
(with-eval-after-load 'org-indent
  (setopt org-indent-indentation-per-level 1))
(add-hook 'org-mode-hook #'visual-line-mode)

(global-set-key (kbd "C-c a") #'org-agenda)
(global-set-key (kbd "C-c c") #'org-capture)
(global-set-key (kbd "C-c l") #'org-store-link)
(global-set-key (kbd "C-c o f") #'mobile-org-find-file)

(defun mobile-org-find-file ()
  "Find an Org file under `org-directory', skipping dotfiles and dot directories."
  (interactive)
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

(defun mobile-org-open-journal ()
  "Browse the journal directory."
  (interactive)
  (dired org-directory))

(with-eval-after-load 'dired
  (define-key dired-mode-map [mouse-2] #'dired-mouse-find-file)
  (setopt dired-kill-when-opening-new-dired-buffer t))

(setq-default indent-tabs-mode nil tab-width 4)
(setq require-final-newline t
      default-input-method "arabic"
      backup-by-copying t
      backup-directory-alist
      `(("." . ,(expand-file-name "backups/" user-emacs-directory))))

(defvar-local mobile-org--saved-paragraph-direction nil
  "Local binding and value of `bidi-paragraph-direction' before Arabic input.")

(defun mobile-org--enable-arabic-direction ()
  "Display the current buffer right-to-left when Arabic input is active."
  (when (equal current-input-method "arabic")
    (setq mobile-org--saved-paragraph-direction
          (cons (local-variable-p 'bidi-paragraph-direction) bidi-paragraph-direction))
    (setq-local bidi-paragraph-direction 'right-to-left)))

(defun mobile-org--restore-paragraph-direction ()
  "Restore the buffer's paragraph direction after leaving Arabic input."
  (when mobile-org--saved-paragraph-direction
    (if (car mobile-org--saved-paragraph-direction)
        (setq-local bidi-paragraph-direction (cdr mobile-org--saved-paragraph-direction))
      (kill-local-variable 'bidi-paragraph-direction))
    (setq mobile-org--saved-paragraph-direction nil)))

(add-hook 'input-method-activate-hook #'mobile-org--enable-arabic-direction)
(add-hook 'input-method-deactivate-hook #'mobile-org--restore-paragraph-direction)

(defun mobile-org-toggle-arabic ()
  "Toggle Arabic input in the current buffer."
  (interactive)
  (if (equal current-input-method "arabic")
      (deactivate-input-method)
    (activate-input-method "arabic")))

;;; Agenda and refile

(setq org-agenda-files '("inbox.org" "kings.org" "hijri.org" "sched.org")
      org-agenda-inhibit-startup t
      org-deadline-warning-days 0)

(defvar org-agenda-buffer)
(defvar org-agenda-current-span)

(defun mobile-org-skip-hijri-outside-day-view ()
  "Show the Hijri calendar only in the daily agenda."
  (when (and (equal (file-name-nondirectory (or buffer-file-name "")) "hijri.org")
             (not (and (buffer-live-p org-agenda-buffer)
                       (eq (buffer-local-value 'org-agenda-current-span
                                               org-agenda-buffer)
                           'day)))
             (file-equal-p buffer-file-name (expand-file-name "hijri.org" org-directory)))
    (point-max)))

(with-eval-after-load 'org-agenda
  (add-hook 'org-agenda-mode-hook #'visual-line-mode)
  (setopt org-agenda-window-setup 'current-window
          org-agenda-span 'day
          org-agenda-skip-function-global #'mobile-org-skip-hijri-outside-day-view
          org-agenda-use-time-grid nil
          org-agenda-scheduled-leaders '("" "")
          org-agenda-deadline-leaders '("" "" "")
          org-agenda-skip-scheduled-if-done t
          org-agenda-skip-deadline-if-done t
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
              (org-agenda-sorting-strategy
               '(priority-down deadline-up category-keep)))))))

(with-eval-after-load 'org-refile
  (setopt org-refile-targets
          `((,(mapcar (lambda (name) (expand-file-name name org-directory))
                      '("inbox.org" "sched.org" "trail.org"))
             :maxlevel . 2))
          org-refile-use-outline-path 'file
          org-outline-path-complete-in-steps nil))

;;; Capture

(declare-function org-capture-get "org-capture" (property &optional local))
(defvar org-capture-templates)

(defun mobile-org-capture-file (name)
  "Resolve an existing capture target NAME in the journal."
  (let ((file (expand-file-name name org-directory)))
    (unless (file-regular-p file)
      (user-error "Missing capture file: %s" file))
    file))

(defun mobile-org-sort-marks ()
  "Sort top-level marks by title after a successful capture."
  (unless org-note-abort
    (with-current-buffer (org-capture-get :buffer)
      (save-mark-and-excursion
        (save-restriction
          (widen)
          (goto-char (point-max))
          (when-let* ((last-heading (re-search-backward "^\\* " nil t)))
            (goto-char (point-min))
            (when (re-search-forward "^\\* " last-heading t)
              (beginning-of-line)
              (let ((transient-mark-mode t))
                (push-mark last-heading t t)
                (atomic-change-group
                  (org-sort-entries nil ?f
                                    (lambda () (downcase (org-get-heading t)))
                                    #'string-lessp)))
              (save-buffer))))))))

(with-eval-after-load 'org-capture
  (setopt org-capture-templates
          '(("f" "Folio" entry (file (lambda () (mobile-org-capture-file "folio.org")))
             "* %<%Y%m%d/%H%M%S> - %?"
             :prepend t :empty-lines-before 0)
            ("i" "Inbox" entry (file (lambda () (mobile-org-capture-file "inbox.org")))
             "* %?"
             :prepend t :empty-lines-before 0)
            ("m" "Mark" entry (file (lambda () (mobile-org-capture-file "marks.org")))
             "* %^{Title} %^g\n:PROPERTIES:\n:REPLACE: %^{REPLACE}\n:END:\n\n%?"
             :after-finalize mobile-org-sort-marks)
            ("n" "Name" entry (file (lambda () (mobile-org-capture-file "names.org")))
             "* %^{Name}\n:PROPERTIES:\n:PHONE: %^{Phone}\n:EMAIL: %^{Email}\n:ADDRESS: %^{Address}\n:END:\n\n%?\n\n** %\\1's birthday\n%^{Birthday}t")
            ("d" "Device" item
             (file+headline (lambda () (mobile-org-capture-file "names.org")) "Devices")
             "- %^{Name} : %^{Description}" :empty-lines-before 0)
            ("t" "Task" entry (file (lambda () (mobile-org-capture-file "sched.org")))
             "* TODO %^{Title} %^g\n%?"
             :prepend t :empty-lines-before 0)
            ("e" "Event" entry (file (lambda () (mobile-org-capture-file "sched.org")))
             "* %^{Title} %^g\n%?"
             :prepend t :empty-lines-before 0))))

;;; Appearance and touch controls

(defvar mobile-org-theme nil
  "Theme override, or nil to follow Android and fall back to Modus Vivendi.")

(defvar modus-themes-bold-constructs)
(setq modus-themes-bold-constructs t
      inhibit-startup-screen t
      initial-scratch-message nil
      split-width-threshold nil
      ring-bell-function #'ignore)

(defun mobile-org-apply-theme (mode)
  "Apply the Modus theme for Android's light or dark MODE."
  (let ((theme (or mobile-org-theme
                   (if (eq mode 'light) 'modus-operandi 'modus-vivendi))))
    (unless (memq theme custom-enabled-themes)
      (load-theme theme t))
    (dolist (other '(modus-operandi modus-vivendi))
      (when (and (not (eq other theme)) (memq other custom-enabled-themes))
        (disable-theme other)))))

(mobile-org-apply-theme (bound-and-true-p toolkit-theme))

(set-face-attribute 'default nil :height 140)
(when (display-graphic-p)
  (when (member "CommitMono Nerd Font" (font-family-list))
    (dolist (face '(default variable-pitch))
      (set-face-attribute face nil :family "CommitMono Nerd Font")))
  (blink-cursor-mode -1))

(declare-function org-capture-finalize "org-capture" (&optional stay-with-capture))
(declare-function org-capture-kill "org-capture" ())

(defun mobile-org-touch-agenda (event)
  "Select an agenda view from the menu at EVENT."
  (pcase (x-popup-menu
          event
          '("Agenda"
            ("Agenda"
             ("Today" . day)
             ("Week" . week)
             ("Fortnight" . fortnight)
             ("Month" . month)
             ("Year" . year)
             ("Backlog" . "b")
             ("All TODOs" . "t")
             ("TODOs by state…" . "T")
             ("Tags and properties…" . "m")
             ("TODOs by tags and properties…" . "M")
             ("Search entries…" . "s")
             ("Search TODOs…" . "S")
             ("Search by regexp…" . "/")
             ("Stuck projects" . "#")
             ("Agenda dispatcher…" . dispatcher))))
    ('nil nil)
    ('dispatcher (call-interactively #'org-agenda))
    ((and key (pred stringp)) (org-agenda nil key))
    (span (org-agenda-list nil nil span))))

(defun mobile-org-touch-capture (event)
  "Select a capture template from the menu at EVENT."
  (require 'org-capture)
  (let* ((items (mapcar (lambda (template)
                         (cons (nth 1 template) (car template)))
                       org-capture-templates))
         (key (x-popup-menu event (list "Capture" (cons "Capture" items)))))
    (when key (org-capture nil key))))

(defun mobile-org-header-button (label action)
  "Make a header button labeled LABEL whose ACTION takes a tap event."
  (let ((map (make-sparse-keymap)))
    (define-key map [header-line mouse-1]
                (lambda (event)
                  (interactive "e")
                  (select-window (posn-window (event-start event)))
                  (funcall action event)))
    (propertize label 'keymap map 'mouse-face 'highlight)))

(when (eq window-system 'android)
  (add-hook 'toolkit-theme-set-functions #'mobile-org-apply-theme)
  (menu-bar-mode -1)
  (tool-bar-mode -1)
  (let ((keys (mobile-org-header-button
               " Keys " (lambda (_) (frame-toggle-on-screen-keyboard nil nil))))
        (arabic (mobile-org-header-button
                 " Arabic " (lambda (_) (mobile-org-toggle-arabic)))))
    (setq-default header-line-format
                  (list keys
                        (mobile-org-header-button
                         " Org " (lambda (_) (mobile-org-find-file)))
                        (mobile-org-header-button " Agenda " #'mobile-org-touch-agenda)
                        (mobile-org-header-button " Capture " #'mobile-org-touch-capture)
                        arabic))
    (add-hook 'org-capture-mode-hook
              (lambda ()
                (when (bound-and-true-p org-capture-mode)
                  (setq-local header-line-format
                              (list keys
                                    (mobile-org-header-button
                                     " Finish " (lambda (_) (org-capture-finalize)))
                                    (mobile-org-header-button
                                     " Abort " (lambda (_) (org-capture-kill)))
                                    arabic))))))
  (add-to-list 'display-buffer-alist
               '("\\`CAPTURE-" (display-buffer-same-window))))
;;; mobile.el ends here
