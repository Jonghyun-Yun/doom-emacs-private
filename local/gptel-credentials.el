;;; gptel-credentials.el --- Async credential cache -*- lexical-binding: t; -*-

(require 'cl-lib)
(require 'subr-x)

(defvar jyun/github-token nil
  "Cached GitHub token once fetched, to avoid repeated `pass'/gpg calls.")

(defvar jyun/ado-token nil
  "Cached Azure DevOps token once fetched, to avoid repeated `az' calls.")

(defun jyun/get-github-token ()
  "Return the cached GitHub token, or nil if not fetched yet.
NON-BLOCKING: this never shells out. The token is fetched asynchronously at
startup (see `jyun/--prefetch-tokens-then-start-mcp'); until it lands this
returns nil so it can never freeze Emacs on pass/gpg/pinentry."
  jyun/github-token)

(defun jyun/get-ado-token ()
  "Return the cached Azure DevOps token, or nil if not fetched yet.
NON-BLOCKING: see `jyun/get-github-token'."
  jyun/ado-token)

(defun jyun/--cache-helper-result (proc cache-sym envvar)
  "Cache the first output line on success; otherwise return a safe failure reason."
  (if (not (and (eq (process-status proc) 'exit)
                (zerop (process-exit-status proc))))
      (format "%s %d" (process-status proc) (process-exit-status proc))
    (with-current-buffer (process-buffer proc)
      (goto-char (point-min))
      (let ((token (string-trim (buffer-substring-no-properties (point) (line-end-position)))))
        (if (string-empty-p token)
            "empty output"
          (set cache-sym token)
          (when envvar (setenv envvar token))
          nil)))))

(defun jyun/--fetch-token-async (cache-sym envvar command &optional then)
  "Cache the first stdout line of successful COMMAND (an argv list).
Also export to ENVVAR if non-nil. Call THEN on cache hit, success or failure."
  (if (symbol-value cache-sym)
      (when then (funcall then))
    (let ((out (generate-new-buffer " *jyun-token*"))
          (err (generate-new-buffer " *jyun-token-stderr*")))
      (cl-labels
          ((finish (reason)
             (kill-buffer out)
             (kill-buffer err)
             (when reason
               (display-warning 'gptel-plus (format "%s credential unavailable (%s)"
                                                    (car command) reason)))
             (when then (funcall then))))
        (condition-case nil
            (make-process
             :name "jyun-token" :buffer out :stderr err :noquery t
             :connection-type 'pipe :command command
             :sentinel
             (lambda (proc _event)
               (when (memq (process-status proc) '(exit signal))
                 (finish (jyun/--cache-helper-result proc cache-sym envvar)))))
          (file-error (finish "could not start")))))))
