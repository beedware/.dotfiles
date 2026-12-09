;;; snippets.el --- Snippet configuration -*- lexical-binding: t; -*-

(use-package yasnippet
  :commands yas-minor-mode
  :init
  (dolist (hook '(prog-mode-hook text-mode-hook))
    (add-hook hook (lambda ()
                     (conf/when-editing (lambda () (yas-minor-mode 1))))))
  (setq yas-snippet-dirs
        (list (expand-file-name "snippets" conf/emacs-config-directory))))

(use-package yasnippet-snippets
  :after yasnippet
  :demand t)

(provide 'feat/snippets)
;;; snippets.el ends here
