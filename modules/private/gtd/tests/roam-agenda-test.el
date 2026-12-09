;;; roam-agenda-test.el -*- lexical-binding: t; -*-

(require 'ert)
(require 'org-agenda)
(defvar org-roam-directory)
(defvar org-super-agenda-groups)

(load-file "modules/private/gtd/autoload.el")
(load-file "modules/private/gtd/super-agenda-custom-commands.el")

(ert-deftest my-org-agenda-roam-summary ()
  (let* ((dir (make-temp-file "roam-agenda-" t))
         (subdir (expand-file-name "nested" dir))
         (first (expand-file-name "first.org" dir))
         (second (expand-file-name "second.org" subdir))
         (empty (expand-file-name "done.org" dir))
         (org-roam-directory dir)
         (org-agenda-start-with-log-mode t)
         (org-agenda-window-setup 'current-window))
    (unwind-protect
        (progn
          (make-directory subdir)
          (with-temp-file first
            (insert "#+title: First note\n* TODO [#A] First task\n"
                    "* TODO Second task\n* DONE Completed task\n"))
          (with-temp-file second
            (insert "#+title: Nested note\n* TODO [#C] Nested task\n"))
          (with-temp-file empty (insert "* DONE Nothing open\n"))
          (with-current-buffer (find-file-noselect first)
            (goto-char (point-min))
            (search-forward "First task")
            (org-narrow-to-subtree))
          (org-agenda nil "gR")
          (with-current-buffer org-agenda-buffer-name
            (should (derived-mode-p 'org-agenda-mode))
            (should (string-match-p "First note  2 open \\[A:1 B:1\\]" (buffer-string)))
            (should (string-match-p "Nested note  1 open \\[C:1\\]" (buffer-string)))
            (should-not (string-match-p "First task\\|Second task\\|Completed task\\|Nested task"
                                        (buffer-string)))
            (should (with-current-buffer (find-buffer-visiting first) (buffer-narrowed-p)))
            (goto-char (point-min))
            (should (eq (get-text-property (point) 'face) 'org-agenda-structure))
            (search-forward "First note")
            (search-forward "A:1")
            (should (equal (get-text-property (match-beginning 0) 'face)
                           (org-get-priority-face ?A)))
            (beginning-of-line)
            (should (equal (buffer-file-name (marker-buffer
                                              (get-text-property (point) 'org-hd-marker)))
                           first))
            (org-agenda-redo)
            (should (string-match-p "First note  2 open" (buffer-string)))
            (goto-char (point-min))
            (search-forward "First note")
            (beginning-of-line)
            (org-agenda-switch-to)
            (should (equal buffer-file-name first))))
      (dolist (file (list first second empty))
        (when-let ((buffer (get-file-buffer file)))
          (kill-buffer buffer))
        (when (file-exists-p file) (delete-file file)))
      (when (file-directory-p subdir) (delete-directory subdir))
      (delete-directory dir))))

(ert-deftest my-org-agenda-roam-summary-empty ()
  (let* ((dir (make-temp-file "roam-agenda-" t))
         (file (expand-file-name "done.org" dir))
         (org-roam-directory dir)
         (org-agenda-start-with-log-mode nil)
         (org-agenda-window-setup 'current-window))
    (unwind-protect
        (progn
          (with-temp-file file (insert "* DONE Completed\n"))
          (org-agenda nil "gR")
          (with-current-buffer org-agenda-buffer-name
            (should (string-match-p "No roam notes with open TODOs" (buffer-string)))))
      (when-let ((buffer (get-file-buffer file)))
        (kill-buffer buffer))
      (when (file-exists-p file) (delete-file file))
      (delete-directory dir))))
