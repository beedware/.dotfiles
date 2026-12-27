;;; mobile.el --- Org on native Android Emacs -*- lexical-binding: t; -*-

;; Install as ~/.emacs.d/init.el inside Android Emacs's private home.
;;
;; Tap Keys at the top to open the on-screen keyboard.

;;; Storage

;; Direct: M-x android-request-storage-access.
;;
;; SAF: M-x android-request-directory-access; select Compendium/Journal. It
;; will be in /content/storage/.
(defvar mobile-storage-directory
  (expand-file-name "Compendium/Journal/" "/sdcard/")
  "Absolute path to the existing Compendium/Journal directory on the phone.")

(defconst mobile-org-directory
  (file-name-as-directory
   (if (and (string-prefix-p "/" mobile-storage-directory)
            (not (file-remote-p mobile-storage-directory)))
       (expand-file-name mobile-storage-directory)
     (error "Set mobile-storage-directory to an absolute Android storage path"))))

(defun mobile-org-file (name)
  "Return the path of NAME relative to the mobile journal."
  (expand-file-name name mobile-org-directory))

(defun mobile-org-check-file (file &optional writable)
  "Return FILE if readable and, when WRITABLE is non-nil, writable.
Require an existing file so captures do not create an empty journal copy."
  (unless (and (file-regular-p file) (file-readable-p file)
               (or (not writable) (file-writable-p file)))
    (user-error "%s: need an existing %s Org file; check sync and storage access"
                file (if writable "readable, writable" "readable")))
  file)

(defun mobile-org-capture-file (name)
  "Return the existing, writable capture target NAME."
  (mobile-org-check-file (mobile-org-file name) t))

(defun mobile-org-open-journal ()
  "Browse the journal directory without creating it."
  (interactive)
  (unless (and (file-directory-p mobile-org-directory)
               (file-readable-p mobile-org-directory))
    (user-error "Cannot read %s; check mobile-storage-directory and storage access"
                mobile-org-directory))
  (dired mobile-org-directory))

(require 'org)

(setq org-directory mobile-org-directory
      org-default-notes-file (mobile-org-file "folio.org")
      org-ellipsis "..."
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
      org-tags-column 0
      org-todo-keywords '((sequence "TODO(t)" "PROG(p)" "WAIT(w)" "|"
                                    "DONE(d)" "KILL(k)"))
      org-reverse-note-order t)

(set (if (boundp 'org-src-content-indentation)
         'org-src-content-indentation
       'org-edit-src-content-indentation)
     0)

(global-set-key (kbd "C-c a") #'org-agenda)
(global-set-key (kbd "C-c c") #'org-capture)
(global-set-key (kbd "C-c l") #'org-store-link)

(setq-default indent-tabs-mode nil
              tab-width 4)
(setq require-final-newline t
      default-input-method "arabic"
      backup-by-copying t)

(defun mobile-org-editing-setup ()
  "Wrap text and avoid symlink-based locking for SAF files."
  (visual-line-mode 1)
  (hl-line-mode 1)
  (when (and (eq system-type 'android)
             buffer-file-name
             (string-prefix-p "/content/storage/" buffer-file-name))
    (setq-local create-lockfiles nil)))

(add-hook 'org-mode-hook #'mobile-org-editing-setup)

(defconst mobile-org-agenda-files
  (mapcar #'mobile-org-file '("inbox.org" "kings.org" "hijri.org" "sched.org")))

(setq org-agenda-files mobile-org-agenda-files
      org-agenda-inhibit-startup t
      org-deadline-warning-days 0)

(defun mobile-org-check-agenda-file (file)
  "Report missing or inaccessible journal agenda FILEs before Org visits them."
  (when (member file mobile-org-agenda-files)
    (mobile-org-check-file file)))

(defvar org-agenda-buffer)
(defvar org-agenda-current-span)

(defun mobile-org-skip-hijri-outside-day-view ()
  "Hide Hijri entries unless the agenda is showing a single day."
  (when (and buffer-file-name
             (equal (file-name-nondirectory buffer-file-name) "hijri.org")
             (let ((hijri-file (mobile-org-file "hijri.org")))
               (or (equal buffer-file-name hijri-file)
                   (file-equal-p buffer-file-name hijri-file)))
             (not (and (buffer-live-p org-agenda-buffer)
                       (eq (buffer-local-value 'org-agenda-current-span
                                               org-agenda-buffer)
                           'day))))
    (point-max)))

(with-eval-after-load 'org-agenda
  (advice-add 'org-check-agenda-file :before #'mobile-org-check-agenda-file)
  (add-hook 'org-agenda-mode-hook #'visual-line-mode)
  (setopt org-agenda-window-setup 'current-window
          org-agenda-span 'day
          org-agenda-skip-function-global #'mobile-org-skip-hijri-outside-day-view
          org-agenda-use-time-grid nil
          org-agenda-scheduled-leaders '("" "")
          org-agenda-deadline-leaders '("" "" "")
          org-agenda-start-with-log-mode nil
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

(defun mobile-org-refile-files ()
  "Return the existing files used as refile targets."
  (mapcar (lambda (name) (mobile-org-check-file (mobile-org-file name)))
          '("inbox.org" "sched.org" "trail.org")))

(with-eval-after-load 'org-refile
  (setopt org-refile-targets '((mobile-org-refile-files :maxlevel . 2))
          org-refile-use-outline-path 'file
          org-outline-path-complete-in-steps nil))

(declare-function org-capture-get "org-capture" (property &optional local))
(defvar org-capture-templates)

(defun mobile-org-sort-marks ()
  "Sort top-level marks by title after a successful capture.
Use Org's subtree sort in place of the desktop Python formatter."
  (unless org-note-abort
    (with-current-buffer (org-capture-get :buffer)
      (save-mark-and-excursion
        (save-restriction
          (widen)
          (goto-char (point-max))
          (when (re-search-backward "^\\* " nil t)
            (let ((last-heading (point))
                  (transient-mark-mode t))
              (goto-char (point-min))
              (when (re-search-forward "^\\* " last-heading t)
                (beginning-of-line)
                (push-mark last-heading t t)
                (atomic-change-group
                  (org-sort-entries nil ?f
                                    (lambda () (downcase (org-get-heading t)))
                                    #'string-lessp))
                (save-buffer)))))))))

(with-eval-after-load 'org-capture
  (setopt org-capture-templates
          '(("f" "Folio" entry
             (file (lambda () (mobile-org-capture-file "folio.org")))
             "* %<%Y%m%d/%H%M%S> - %?"
             :prepend t
             :empty-lines-before 0)
            ("i" "Inbox" entry
             (file (lambda () (mobile-org-capture-file "inbox.org")))
             "* %?"
             :prepend t
             :empty-lines-before 0)
            ("m" "Mark" entry
             (file (lambda () (mobile-org-capture-file "marks.org")))
             "* %^{Title} %^g\n:PROPERTIES:\n:REPLACE: %^{REPLACE}\n:END:\n\n%?"
             :after-finalize mobile-org-sort-marks)
            ("n" "Name" entry
             (file (lambda () (mobile-org-capture-file "names.org")))
             "* %^{Name}\n:PROPERTIES:\n:PHONE: %^{Phone}\n:EMAIL: %^{Email}\n:ADDRESS: %^{Address}\n:END:\n\n%?\n\n** %\\1's birthday\n%^{Birthday}t")
            ("d" "Device" item
             (file+headline (lambda () (mobile-org-capture-file "names.org")) "Devices")
             "- %^{Name} : %^{Description}"
             :empty-lines-before 0)
            ("t" "Task" entry
             (file (lambda () (mobile-org-capture-file "sched.org")))
             "* TODO %^{Title} %^g\n%?"
             :prepend t
             :empty-lines-before 0)
            ("e" "Event" entry
             (file (lambda () (mobile-org-capture-file "sched.org")))
             "* %^{Title} %^g\n%?"
             :prepend t
             :empty-lines-before 0))))

(defvar mobile-org-theme nil
  "Theme override, or nil to follow Android and fall back to Modus Vivendi.")
(defvar mobile-org-font-height 150
  "Text size in tenths of a point.")

(defvar modus-themes-bold-constructs)
(defvar modus-themes-italic-constructs)
(setq modus-themes-bold-constructs t
      modus-themes-italic-constructs nil
      inhibit-startup-screen t
      initial-scratch-message nil
      split-width-threshold nil
      ring-bell-function #'ignore)

(defun mobile-org-apply-theme (mode)
  "Apply the Modus theme for Android's light or dark MODE."
  (let ((theme (or mobile-org-theme
                   (if (eq mode 'light) 'modus-operandi 'modus-vivendi))))
    (when (or (memq theme custom-enabled-themes)
              (memq theme (custom-available-themes)))
      (unless (memq theme custom-enabled-themes)
        (load-theme theme t))
      (dolist (other '(modus-operandi modus-vivendi))
        (when (and (not (eq other theme)) (memq other custom-enabled-themes))
          (disable-theme other))))))

(mobile-org-apply-theme
 (when (eq window-system 'android) (bound-and-true-p toolkit-theme)))
(when (and (eq window-system 'android) (boundp 'toolkit-theme))
  (add-hook 'toolkit-theme-set-functions #'mobile-org-apply-theme))

(set-face-attribute 'default nil :height mobile-org-font-height)
(when (display-graphic-p)
  (let ((families (font-family-list)))
    (when (member "CommitMono Nerd Font" families)
      (dolist (face '(default variable-pitch))
        (set-face-attribute face nil :family "CommitMono Nerd Font"))))
  (blink-cursor-mode -1))

(declare-function android-request-directory-access "androidfns.c" ())
(declare-function org-capture-finalize "org-capture" (&optional stay-with-capture))
(declare-function org-capture-kill "org-capture" ())
(defvar org-capture-mode)

(defun mobile-org-show-keyboard ()
  "Show the Android on-screen keyboard."
  (interactive)
  (frame-toggle-on-screen-keyboard nil nil))

(defun mobile-org-request-storage ()
  "Ask Android for access to a journal directory through SAF."
  (interactive)
  (unless (and (eq system-type 'android)
               (fboundp 'android-request-directory-access))
    (user-error "This build does not provide Android directory access"))
  (android-request-directory-access))

(defun mobile-org-actions (event)
  "Show Org actions at touchscreen or mouse EVENT."
  (interactive "e")
  (select-window (posn-window (event-start event)))
  (let* ((actions
          (append
           '(("Agenda dispatcher" . org-agenda)
             ("Backlog" . mobile-org-backlog)
             ("Journal files" . mobile-org-open-journal)
             ("Store link" . org-store-link)
             ("Grant directory access (SAF)" . mobile-org-request-storage))
           (when (derived-mode-p 'org-mode)
             '(("Save" . save-buffer)
               ("Cycle visibility" . org-cycle)
               ("TODO state" . org-todo)
               ("Schedule" . org-schedule)
               ("Deadline" . org-deadline)
               ("Set tags" . org-set-tags-command)
               ("Refile" . org-refile)
               ("Insert link" . org-insert-link)
               ("Open link" . org-open-at-point)))
           (when (derived-mode-p 'org-agenda-mode)
             '(("Go to entry" . org-agenda-goto)
               ("TODO state" . org-agenda-todo)
               ("Schedule" . org-agenda-schedule)
               ("Deadline" . org-agenda-deadline)))))
         (command (x-popup-menu event (list "Org" (cons "Org" actions)))))
    (when command (call-interactively command))))

(defun mobile-org-touch-capture (event)
  "Select an existing Org capture template by tapping in a menu at EVENT."
  (interactive "e")
  (select-window (posn-window (event-start event)))
  (require 'org-capture)
  (let* ((items (mapcar (lambda (template)
                         (cons (nth 1 template) (car template)))
                       org-capture-templates))
         (key (x-popup-menu event (list "Capture" (cons "Capture" items)))))
    (when key (org-capture nil key))))

(defun mobile-org-backlog ()
  "Open the desktop Backlog agenda command."
  (interactive)
  (org-agenda nil "b"))

(defun mobile-org-header-button (label command &optional mouse-command)
  "Make a tap target labeled LABEL that runs COMMAND.
When MOUSE-COMMAND is non-nil, COMMAND handles the event itself."
  (let ((map (make-sparse-keymap)))
    (define-key map [header-line mouse-1]
                (if mouse-command
                    command
                  (lambda (event)
                    (interactive "e")
                    (select-window (posn-window (event-start event)))
                    (call-interactively command))))
    (propertize label 'keymap map 'mouse-face 'highlight)))

(when (eq window-system 'android)
  (menu-bar-mode -1)
  (tool-bar-mode -1)
  (when (fboundp 'modifier-bar-mode)
    (modifier-bar-mode 1))
  (let ((keys-button (mobile-org-header-button " Keys " #'mobile-org-show-keyboard)))
    (setq-default header-line-format
                  (list keys-button
                        (mobile-org-header-button " Agenda " #'org-agenda-list)
                        (mobile-org-header-button " Capture " #'mobile-org-touch-capture t)
                        (mobile-org-header-button " Org… " #'mobile-org-actions t)))
    (add-hook 'org-capture-mode-hook
              (lambda ()
                (when org-capture-mode
                  (setq-local header-line-format
                              (list keys-button
                                    (mobile-org-header-button " Finish " #'org-capture-finalize)
                                    (mobile-org-header-button " Abort " #'org-capture-kill)))))))
  (add-to-list 'display-buffer-alist
               '("\\`CAPTURE-" (display-buffer-same-window))))
;;; mobile.el ends here
