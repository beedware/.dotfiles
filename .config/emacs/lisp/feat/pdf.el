;;; pdf.el --- PDF viewing configuration -*- lexical-binding: t; -*-

(use-package pdf-tools
  :mode ("\\.pdf\\'" . pdf-view-mode)
  :magic ("%PDF" . pdf-view-mode)
  :hook ((pdf-view-mode . (lambda ()
                           (conf/disable-hl-line)
                           (display-line-numbers-mode 0)
                           (pdf-view-fit-page-to-window)))
         (pdf-view-mode . pdf-isearch-minor-mode))
  :custom
  (pdf-view-display-size 'fit-page)
  (pdf-view-midnight-colors '("#ffffff" . "#000000"))
  (pdf-view-resize-factor 1.1)
  :config
  (pdf-tools-install :no-query))

(provide 'feat/pdf)
;;; pdf.el ends here
