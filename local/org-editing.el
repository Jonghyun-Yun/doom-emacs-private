;;; org-editing.el --- Org editing, display and export -*- lexical-binding: t; -*-

;;; org-mode
(when (modulep! :lang org +pretty)
  (after! org-superstar
    ;; (remove-hook 'org-mode-hook 'org-superstar-mode) ; manually turn it on!
    (setq ;; org-superstar-headline-bullets-list '("♠" "♡" "♦" "♧")
          org-superstar-remove-leading-stars nil)))

(setq ;; org-src-window-setup 'current-window
 org-src-window-setup 'other-window
 org-return-follows-link t
 org-startup-with-inline-images t
 ;; org-use-speed-commands
 ;; (lambda () (and (looking-at org-outline-regexp) (looking-back "^\\**")))
 ;; nil
 org-log-into-drawer t)
;; (setq org-ellipsis
;; ;;       ;; " ▾ " ; FiraGo
;; ;;       ;; " ▼ " ; Alegreya Sans
;; ;;       ;; " ⬎ " ; IBM Plex Mono
;; ;;       ;; " ↩ " ; firacode
;;             " ⤶ " ; juliamono
;; ;;       ;; " ⤵ "
;; ;;       ;; "… "
;; ;;       ;; " ↴ "
;; ;;       ;; " ⤷ "
;; ;;       org-cycle-separator-lines 2     ; -1 or 1 to use unicode org-ellipsis
;;       )
(setq
 ;; org-export-in-background t                  ; async export by default
 org-fontify-quote-and-verse-blocks nil
 org-fontify-whole-heading-line nil
 ;; org-hide-leading-stars nil
 org-startup-indented t
 org-habit-show-habits-only-for-today t
 org-journal-encrypt-journal t
 org-indent-indentation-per-level 2
 org-adapt-indentation t
 ;; tag indent
 ;; org-tags-column -77
 org-log-done 'time
 ;; don't ask to follow elisp link
 org-link-elisp-confirm-function nil
 ;; org export global setting
 org-export-with-toc nil
 org-export-with-tags nil)
  ;; org-insert-heading-respect-content nil
  ;; default attach folder
  ;;    org-attach-id-dir "data/"

;;; org-modern
(use-package! org-modern
  :if IS-GUI
  ;; :after org
  :hook (
         (org-mode . org-modern-mode)
         (org-agenda-finalize . org-modern-agenda)
         )
  ;; :init
  ;; (global-org-modern-mode)
  :config
  (setq
   ;; Edit settings
   org-auto-align-tags nil
   org-tags-column 0
   org-catch-invisible-edits 'show-and-error
   org-special-ctrl-a/e t
   org-insert-heading-respect-content t

   ;; Org styling, hide markup etc.
   ;; org-modern-star ["♠""♡""♦""♧"]
   org-modern-replace-stars "♠♡♦♧◉○◈◇⁕"
   org-hide-emphasis-markers nil
   org-pretty-entities t

   ;; Agenda styling
   org-agenda-tags-column 0
   org-agenda-block-separator ?─
   org-agenda-time-grid
   '((daily today require-timed)
     (800 1000 1200 1400 1600 1800 2000)
     " ┄┄┄┄┄ " "┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄")
   org-agenda-current-time-string
   "⭠ now ─────────────────────────────────────────────────")

  ;; Ellipsis styling
  (setq org-ellipsis "…")
  (set-face-attribute 'org-ellipsis nil :inherit 'default :box nil)

  ;; table styling
  (setq org-modern-table nil)
  )


;;;; org-latex + tab behavior
(after! org
  ;; if <s tab doesn't work
  (require 'org-tempo)
  (setq org-image-actual-width t)
  ;; visual-mode tab binds back to org-cycle
  (remove-hook 'org-tab-first-hook #'+org-yas-expand-maybe-h)
  ;; insert-mode tab binds back to org-cycle
  (remove-hook 'org-tab-first-hook #'+org-indent-maybe-h)
;; adjust background colors of org-latex fragments
;; call it manually!
;; (add-hook! 'org-mode-hook #'my/org-latex-set-directory-name-to-background)
;; (add-hook! 'doom-load-theme-hook #'my/org-latex-set-directory-name-to-background)

;; TODO: to resolve fontification error in copilot buffer
;; (setq org-highlight-latex-and-related '(native script entities))
(setq org-highlight-latex-and-related '(latex script entities))

(setq org-format-latex-options
      (plist-put org-format-latex-options :background
                 ;; "Transparent"
                 'default             ; work better with dvipng
                 ))
(add-to-list 'org-src-block-faces '("latex" (:inherit default :extend t)))
;; (setq org-src-block-faces '("latex" (:inherit default :extend t)))

;; cdlatex will ignore inline math $...$
;; (plist-put org-format-latex-options :matchers '("begin" "$1" "$" "$$" "\\(" "\\[")) ;; drop "$"

(setq org-preview-latex-image-directory "ltximg/"
      ;; org-archive-location ".archive/%s::"
      )

  (defvar jyun/org-latex-preview-scale 1.5
    "A scaling factor for the size of images created from LaTeX fragments.")
  (defun jyun/org-latex-set-options (&optional scale-input)
    "Set `org-latex-fragment' scale. `jyun/org-latex-preview-scale' is used as scale if none is provided as `scale-input' argument"
    (let ((scale (if scale-input scale-input jyun/org-latex-preview-scale)))
      (plist-put org-format-latex-options :scale scale)))

  ;; set default org-latex-preview size
  (jyun/org-latex-set-options 1.5))

;;;; org-latex-frag
;; TODO: move org-present scaling
;; BUG: error when (writeroom-mode 1)
;; (defadvice! +org-latex-preview-scale-a (img)
;;   "Make org latex preview respect `image-scaling-factor'."
;;   :filter-return #'org--make-preview-overlay
;;   (plist-put (cdr img) :scale (/ (image-compute-scaling-factor image-scaling-factor) 1.25)))
;; (setq-hook! 'text-scale-mode-hook
;;   image-scaling-factor (math-pow text-scale-mode-step text-scale-mode-amount))

;;;; org-pretty
;; align tables containing variable-pitch font, CJK characters and images
;; (add-hook 'org-mode-hook #'valign-mode)

;; (use-package! org-pretty-table
;;   :commands (org-pretty-table-mode global-org-pretty-table-mode))

;; (evil-set-initial-state 'org-agenda-mode 'emacs)

;;;; ox
(setq org-latex-tables-booktabs nil
      org-beamer-theme "[progressbar=foot]metropolis"
      org-beamer-frame-level 4)
;; ;; Github flavored markdown exporter
;; (use-package! ox-gfm :after ox)

;; (after! org
;;   (setq org-export-with-sub-superscripts nil ))

;;;; ox-hugo
(after! ox-hugo
  (setq org-hugo-auto-set-lastmod t)
  (add-to-list 'org-hugo-external-file-extensions-allowed-for-copying "csv"))

;;;; org-noter
(when (modulep! :lang org +noter)
  (after! org-noter
    ;; (org-noter-doc-split-fraction '(0.57 0.43))
    (setq org-noter-always-create-frame t
          org-noter-auto-save-last-location t)
    (defun org-noter-init-pdf-view ()
      (progn
        (pdf-view-fit-width-to-window)
        (pdf-view-auto-slice-minor-mode)))
    ;; (add-hook 'pdf-view-mode-hook 'org-noter-init-pdf-view)
    )
  )

;;;; org-gcal
;; (require 'password-store)
;; org-gcal credintial after init
;;(add-hook! 'after-init-hook #'jyun/get-org-gcal-credential)
(setopt org-gcal-cancelled-todo-keyword "KILL"
       org-gcal-auto-archive nil)

;; if something goes wrong, try delete the token and run `org-gcal-request-token'.
;; (progn
;; (delete-file org-gcal-token-file)
;; (org-gcal-request-token))
