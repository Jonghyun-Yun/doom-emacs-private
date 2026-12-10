;;; private/gtd/autoload.el -*- lexical-binding: t; -*-

;; Detect Internet Connection
;;;###autoload
(defun internet-up-p (&optional host)
  (= 0 (call-process "ping" nil nil nil "-c" "1" "-W" "1"
                     (if host host "www.google.com"))))

;;;###autoload
(defun fetch-calendar ()
  (when (internet-up-p) (org-gcal-fetch)))

;;;###autoload
(defun org-make-habit ()
  (interactive)
  (org-set-property "STYLE" "habit"))

;;;###autoload
(defun my-new-daily-review ()
  (interactive)
  (let ((org-capture-templates '(("rd" "Review: Daily Review" entry (file+olp+datetree "~/org/reviews.org")
                                  (file "~/org/templates/dailyreviewtemplate.org")))))
    (progn
      (org-capture nil "rd")
      (org-capture-finalize t)
      (org-speed-move-safe 'outline-up-heading)
      (org-narrow-to-subtree)
      (fetch-calendar)
      (org-clock-in))))

;;;###autoload
(defun my-new-weekly-review ()
  (interactive)
  (let ((org-capture-templates '(("rw" "Review: Weekly Review" entry (file+olp+datetree "~/org/reviews.org")
                                  (file "~/org/templates/weeklyreviewtemplate.org")))))
    (progn
      (org-capture nil "rw")
      (org-capture-finalize t)
      (org-speed-move-safe 'outline-up-heading)
      (org-narrow-to-subtree)
      (fetch-calendar)
      (org-clock-in))))

;;;###autoload
(defun my-new-monthly-review ()
  (interactive)
  (let ((org-capture-templates '(("rm" "Review: Monthly Review" entry (file+olp+datetree "~/org/reviews.org")
                                  (file "~/org/templates/monthlyreviewtemplate.org")))))
    (progn
      (org-capture nil "rm")
      (org-capture-finalize t)
      (org-speed-move-safe 'outline-up-heading)
      (org-narrow-to-subtree)
      (fetch-calendar)
      (org-clock-in))))

;;;###autoload
(defun my-org-super-agenda-view ()
  (interactive)
  (let (
        ;; (org-agenda-time-grid '((daily today require-timed) "----------------------" nil))
        (org-agenda-skip-scheduled-if-done t)
        (org-agenda-skip-deadline-if-done t)
        (org-agenda-include-deadlines t)
        (org-agenda-include-diary nil)
        (org-agenda-block-separator nil)
        (org-agenda-compact-blocks t)
        (org-agenda-start-with-log-mode t)
        (org-agenda-span 'day)
        (org-agenda-start-day nil)
        )
    (org-agenda nil "gs")))

;;;###autoload
(defun my-org-agenda-inbox ()
  (interactive)
  (org-agenda nil "gi"))

;;;###autoload
(defun my-org-agenda-routine ()
  (interactive)
  (org-agenda nil "gr"))

;;;###autoload
(defun my-org-agenda-roam-todo-summary ()
  "Replace the current TODO agenda with a summary per roam file."
  (let ((files (make-hash-table :test #'equal)))
    (save-excursion
      (goto-char (point-min))
      (while (< (point) (point-max))
        (let ((marker (get-text-property (point) 'org-hd-marker)))
          (when (and (markerp marker) (marker-buffer marker))
            (with-current-buffer (marker-buffer marker)
              (org-with-wide-buffer
                (goto-char marker)
                (let* ((file (buffer-file-name))
                       (summary (gethash file files))
                       (priority (org-entry-get nil "PRIORITY")))
                  (unless summary
                    (setq summary
                          (list marker
                                (or (cadar (org-collect-keywords '("TITLE")))
                                    (file-name-base file))
                                (make-hash-table :test #'equal)
                                0))
                    (puthash file summary files))
                  (puthash priority (1+ (gethash priority (nth 2 summary) 0))
                           (nth 2 summary))
                  (setcar (nthcdr 3 summary) (1+ (nth 3 summary))))))))
        (forward-line 1)))
    (let ((inhibit-read-only t)
          rows)
      (maphash
       (lambda (file summary)
         (let (priorities)
           (maphash (lambda (priority count)
                      (push (cons priority count) priorities))
                    (nth 2 summary))
           (push (list file summary
                       (mapconcat (lambda (entry)
                                    (propertize
                                     (format "%s:%d" (car entry) (cdr entry))
                                     'face (org-get-priority-face
                                            (string-to-char (car entry)))))
                                  (sort priorities
                                        (lambda (a b) (string< (car a) (car b))))
                                  " "))
                 rows)))
       files)
      (erase-buffer)
      (insert (propertize "Roam notes with open TODOs" 'face 'org-agenda-structure)
              "\n\n")
      (dolist (row (sort rows (lambda (a b) (string< (car a) (car b)))))
        (let* ((file (nth 0 row))
               (summary (nth 1 row))
               (marker (car summary))
               (start (point)))
          (insert "  "
                  (propertize (file-relative-name file org-roam-directory)
                              'face 'org-agenda-dimmed-todo-face)
                  ":  " (nth 1 summary) "  "
                  (propertize (format "%d open" (nth 3 summary)) 'face 'org-todo)
                  " [" (nth 2 row) "]\n")
          (add-text-properties start (point)
                               (list 'org-marker marker 'org-hd-marker marker))))
      (unless rows
        (insert "No roam notes with open TODOs.\n")))))

;;;###autoload
(defun my-calendar-forward-month (arg)
  "forward ARG months from today.
Movement is backward if ARG is negative."
  (-let* (((sec minute hour day month year dow dst utcoff) (decode-time))
          (last (progn
                  (calendar-increment-month month year arg)
                  (calendar-last-day-of-month month year)))
          (day (min last day))
          (target-date
           (format "%d-%02d-%02d" year month day)))
    target-date
    ))
