;;; debugging.el --- Debugging configuration -*- lexical-binding: t; -*-

(use-package dape
  :custom
  (dape-buffer-window-arrangement 'right)
  (dape-inlay-hints nil)
  :config
  (setq window-sides-vertical t)
  (add-hook 'dape-start-hook (lambda () (save-some-buffers t t))))

(defun conf/dape-load-for-file ()
  "Load Dape when a configured language mode visits a file."
  (when buffer-file-name
    (require 'dape)))

(provide 'feat/debugging)
;;; debugging.el ends here
