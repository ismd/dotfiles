;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;; X11
;; (setq doom-font                "MesloLGM Nerd Font Mono:size=25"
;;       doom-variable-pitch-font (font-spec :family "IBM Plex Sans" :size 25)
;;       doom-big-font            "MesloLGM Nerd Font Mono:size=36"
;;       doom-symbol-font         (font-spec :family "Symbols Nerd Font Mono")
;;       doom-serif-font          (font-spec :family "IBM Plex Serif"))
(setq doom-font                (font-spec :family "CaskaydiaCove Nerd Font" :size 26 :weight 'light)
      doom-variable-pitch-font (font-spec :family "IBM Plex Sans" :size 26 :weight 'light)
      doom-big-font            (font-spec :family "CaskaydiaCove Nerd Font" :size 40 :weight 'light)
      doom-symbol-font         (font-spec :family "Symbols Nerd Font Mono")
      doom-serif-font          (font-spec :family "IBM Plex Serif" :weight 'light))
;; Wayland
;; (setq doom-font                "MesloLGM Nerd Font Mono:size=17"
;;       doom-variable-pitch-font (font-spec :family "IBM Plex Sans" :size 17)
;;       doom-big-font            "MesloLGM Nerd Font Mono:size=24"
;;       doom-symbol-font         (font-spec :family "Symbols Nerd Font Mono")
;;       doom-serif-font          (font-spec :family "IBM Plex Serif"))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-one)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/Nextcloud/Notes/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

(defun ismd/delete-line ()
  "Delete text from current position to end of line char.
If at end of line, delete the following newline char."
  (interactive)
  (let ((end (line-end-position)))
    (when (eolp)
      (delete-char 1))
    (delete-region (point) end)))

(defun ismd/delete-word (arg)
  "Delete characters forward until encountering the end of a word.
With argument ARG, do this that many times."
  (interactive "p")
  (delete-region (point) (progn (forward-word arg) (point))))

(defun ismd/delete-word-backward (arg)
  "Delete characters backward until encountering the end of a word.
With argument ARG, do this that many times."
  (interactive "p")
  (ismd/delete-word (- arg)))

;; Claude Code (and vim/less/htop) run as fullscreen alt-screen apps: they own
;; the screen and keep no scrollback, so PageUp/PageDown on the Emacs side just
;; hit an empty buffer. Forward them to the app when it's on the alternate
;; screen; otherwise scroll ghostel's own scrollback as usual.
(defun ismd/ghostel-alt-screen-p ()
  "Non-nil when the current ghostel terminal is on the alternate screen."
  (and (derived-mode-p 'ghostel-mode)
       (bound-and-true-p ghostel--term)
       (or (ghostel--mode-enabled ghostel--term 1049)
           (ghostel--mode-enabled ghostel--term 1047)
           (ghostel--mode-enabled ghostel--term 47))))

(defun ismd/ghostel-page-down ()
  "Send PageDown to a fullscreen ghostel app, else scroll scrollback down."
  (interactive)
  (if (ismd/ghostel-alt-screen-p)
      (ghostel-send-key "next")
    (pixel-scroll-interpolate-down)))

(defun ismd/ghostel-page-up ()
  "Send PageUp to a fullscreen ghostel app, else scroll scrollback up."
  (interactive)
  (if (ismd/ghostel-alt-screen-p)
      (ghostel-send-key "prior")
    (pixel-scroll-interpolate-up)))

(defun ismd/scroll-down-lines ()
  "Scroll down 7 lines, interpolated like page scrolling."
  (interactive)
  (if (bound-and-true-p pixel-scroll-precision-mode)
      (pixel-scroll-precision-interpolate (- (* 7 (line-pixel-height))) nil 1)
    (scroll-up-command 7)))

(defun ismd/scroll-up-lines ()
  "Scroll up 7 lines, interpolated like page scrolling."
  (interactive)
  (if (bound-and-true-p pixel-scroll-precision-mode)
      (pixel-scroll-precision-interpolate (* 7 (line-pixel-height)) nil 1)
    (scroll-down-command 7)))

(defun ismd/dirvish-setup-pane ()
  "Make a dirvish pane behave like a file listing.
Doom turns on `dired-omit-mode' in dirvish, which hides dotfiles, and
`global-visual-line-mode' wraps long file names; neither is wanted here.
Disabling `dired-omit-mode' reverts the buffer, so only touch it when it
is actually on."
  (when (bound-and-true-p dired-omit-mode)
    (dired-omit-mode -1))
  (visual-line-mode -1))

(defun ismd/dirvish-dual-pane ()
  "Open two dired/dirvish panes side by side.
Left pane shows current directory, right pane shows home directory.
The previous window layout is restored by `ismd/dirvish-quit'."
  (interactive)
  (let ((dir default-directory))
    (set-frame-parameter nil 'ismd/dirvish-dual-pane-winconf
                         (current-window-configuration))
    (delete-other-windows)
    (dired dir)
    (split-window-right)
    (other-window 1)
    (dired "~")
    (other-window 1)))

(defun ismd/dirvish-open-in-other-window ()
  "Open file at point in the other window, keeping current dired buffer."
  (interactive)
  (let ((file (dired-get-file-for-visit)))
    (if (file-directory-p file)
        (progn
          (other-window 1)
          (dired file))
      (other-window 1)
      (find-file file))))

(defun ismd/dirvish-sync-other-pane ()
  "Show the current directory in the other pane, like M-i in Midnight Commander.
Both panes then display the same Dired buffer, which is safe: Dired does
not kill a buffer on navigation while another window still shows it."
  (interactive)
  (unless (ismd/dirvish-dual-pane-p)
    (user-error "Not in a dual-pane layout"))
  (let ((dir (dired-current-directory)))
    (other-window 1)
    (dired dir)
    (other-window 1)))

(defun ismd/dirvish-quick-access-visit (path)
  "Visit PATH for `dirvish-quick-access', like the default `dirvish-dwim'.
With `dired-kill-when-opening-new-dired-buffer', `dirvish-dwim' kills
the current Dired buffer even if the other pane shows it too.  Keep it
in that case, the same way Dired's own navigation does."
  (let ((dired-kill-when-opening-new-dired-buffer
         (and dired-kill-when-opening-new-dired-buffer
              (not (cdr (get-buffer-window-list))))))
    (dirvish-dwim path)))

(defun ismd/dirvish-dual-pane-p ()
  "Return non-nil if we are in a dual-pane dirvish layout.
That is, there are exactly two windows and both show dired buffers."
  (and (= (length (window-list)) 2)
       (cl-every (lambda (w)
                   (with-current-buffer (window-buffer w)
                     (derived-mode-p 'dired-mode)))
                 (window-list))))

(defun ismd/dirvish-find-file ()
  "Smart find-file for dirvish.
In dual-pane layout, use `find-file' directly to bypass dirvish
session cleanup, keeping the dired buffer in window history.
Otherwise, use standard `dired-find-file'."
  (interactive)
  (if (and (ismd/dirvish-dual-pane-p)
           (not (file-directory-p (dired-get-file-for-visit))))
      (find-file (dired-get-file-for-visit))
    (dired-find-file)))

(defun ismd/dirvish-quit ()
  "Quit dirvish, closing both panes of `ismd/dirvish-dual-pane'.
Both panes share one dirvish session (the second `dired' call runs in
the first pane's buffer and joins its session), so `dirvish-quit' only
closes the current pane.  Instead, kill every Dired buffer of the
session, which also clears the session itself, and restore the window
layout saved by `ismd/dirvish-dual-pane'.  Outside of it, just call
`dirvish-quit'."
  (interactive)
  (let ((conf (frame-parameter nil 'ismd/dirvish-dual-pane-winconf)))
    (if (not (and conf (ismd/dirvish-dual-pane-p)))
        (dirvish-quit)
      (let ((bufs (cl-loop for w in (window-list)
                           for buf = (window-buffer w)
                           for dv = (with-current-buffer buf (dirvish-curr))
                           append (if dv (mapcar #'cdr (dv-roots dv)) (list buf)))))
        (set-frame-parameter nil 'ismd/dirvish-dual-pane-winconf nil)
        (mapc #'kill-buffer (delete-dups bufs))
        (set-window-configuration conf)))))

(defun ismd/dired-do-copy (&optional arg)
  "Like `dired-do-copy', but with prefix ARG use current directory as default."
  (interactive "P")
  (let ((dired-dwim-target (unless arg dired-dwim-target)))
    (dired-do-copy)))

(defun ismd/dired-do-rename (&optional arg)
  "Like `dired-do-rename', but with prefix ARG use current directory as default."
  (interactive "P")
  (let ((dired-dwim-target (unless arg dired-dwim-target)))
    (dired-do-rename)))

(defun ismd/dired-do-delete (&optional permanently)
  "Delete marked files. With prefix argument PERMANENTLY, bypass trash."
  (interactive "P")
  (let ((delete-by-moving-to-trash (not permanently)))
    (dired-do-delete)))

(defun ismd/dired-do-flagged-delete (&optional permanently)
  "Delete flagged files. With prefix argument PERMANENTLY, bypass trash."
  (interactive "P")
  (let ((delete-by-moving-to-trash (not permanently)))
    (dired-do-flagged-delete)))

(map! "C-="                #'doom/increase-font-size
      "C--"                #'doom/decrease-font-size
      "C-<"                #'previous-buffer
      "C->"                #'next-buffer
      "C-0"                #'doom/reset-font-size
      "C-k"                #'ismd/delete-line
      "C-s"                #'+default/search-buffer
      "C-v"                #'pixel-scroll-interpolate-down
      "M-<backspace>"      #'ismd/delete-word-backward
      "M-0"                #'treemacs-select-window
      "M-1"                #'winum-select-window-1
      "M-2"                #'winum-select-window-2
      "M-3"                #'winum-select-window-3
      "M-4"                #'winum-select-window-4
      "M-5"                #'winum-select-window-5
      "M-6"                #'winum-select-window-6
      "M-7"                #'winum-select-window-7
      "M-8"                #'winum-select-window-8
      "M-9"                #'winum-select-window-9
      "M-B"                #'backward-to-word
      "M-F"                #'forward-to-word
      "M-d"                #'ismd/delete-word
      "M-n"                #'ismd/scroll-down-lines
      "M-p"                #'ismd/scroll-up-lines
      "M-v"                #'pixel-scroll-interpolate-up)

(map! :leader
      "C-=" #'er/expand-region
      "C--" #'er/contract-region
      :desc "Find file (preview)" "f t" #'preview-tab-find-file
      :desc "Dual-pane dirvish" "o 2" #'ismd/dirvish-dual-pane
      :desc "Isearch" "s s" #'isearch-forward
      :desc "Keep preview buffer" "t p" #'preview-tab-keep)

(map! :prefix "C-x"
      "K" #'kill-buffer-and-window
      "k" #'kill-current-buffer)

(map! :map key-translation-map
      "C-а" (kbd "C-f")
      "C-и" (kbd "C-b")
      "C-т" (kbd "C-n")
      "C-з" (kbd "C-p")
      "M-а" (kbd "M-f")
      "M-и" (kbd "M-b")
      "M-т" (kbd "M-n")
      "M-з" (kbd "M-p")
      "C-ф" (kbd "C-a")
      "C-у" (kbd "C-e")
      "C-в" (kbd "C-d")
      "M-в" (kbd "M-d")
      "C-." (kbd "C-/")
      "M-Ю" (kbd "M->")
      "M-Б" (kbd "M-<"))

(map! :map makefile-mode-map
      "M-n" nil
      "M-p" nil
      "M-N" #'makefile-next-dependency
      "M-P" #'makefile-previous-dependency)

(setq-default explicit-shell-file-name "/bin/fish"
              vterm-shell "/bin/fish")

(setq org-roam-directory "~/Nextcloud/Notes/Roam"
      pixel-scroll-precision-interpolate-page t
      recenter-positions '(0.1 top bottom)
      shell-file-name (executable-find "bash")
      tab-always-indent 'complete)

(global-visual-line-mode +1)

;; X11 Emacs under XWayland: Hyprland doesn't hand the X clipboard over to
;; native Wayland apps, so also push every kill to the Wayland clipboard.
(when (and (eq window-system 'x)
           (getenv "WAYLAND_DISPLAY")
           (executable-find "wl-copy"))
  (defun my/wl-copy (text)
    (gui-select-text text)
    (let ((proc (make-process :name "wl-copy"
                              :command '("wl-copy")
                              :connection-type 'pipe
                              :noquery t)))
      (process-send-string proc text)
      (process-send-eof proc)))
  (setq interprogram-cut-function #'my/wl-copy))

(after! calendar
  (setq calendar-week-start-day 1))

(after! consult
  (consult-customize
   consult-ripgrep consult-git-grep consult-grep
   consult-recent-file
   consult-source-recent-file consult-source-project-recent-file
   +default/search-project +default/search-other-project
   +default/search-project-for-symbol-at-point
   +default/search-cwd +default/search-other-cwd
   :preview-key '(:debounce 0.2 any)))

(after! corfu
  (setq corfu-auto nil
        corfu-cycle nil
        corfu-on-exact-match 'insert
        corfu-preselect 'valid
        corfu-preview-current nil)

  (map! :map corfu-map
        "C-v" #'corfu-scroll-up
        "M-v" #'corfu-scroll-down))

;; (after! dape
;;   (add-to-list 'dape-configs
;;                '(dlv-test
;;                  modes (go-mode go-ts-mode)
;;                  ensure dape-ensure-command
;;                  command "dlv"
;;                  command-args ("dap" "--listen" "127.0.0.1::autoport")
;;                  command-cwd (file-name-directory (buffer-file-name))
;;                  command-insert-stderr t
;;                  port :autoport
;;                  :request "launch"
;;                  :type "go"
;;                  :mode "test"
;;                  :cwd "."
;;                  :program ".")))

(after! dart-mode
  (map! :map dart-mode-map
        "C-M-x" #'flutter-run-or-hot-reload))

(after! dart-ts-mode
  (map! :map dart-ts-mode-map
        "C-M-x" #'flutter-run-or-hot-reload))

(after! dired
  (setq dired-kill-when-opening-new-dired-buffer t
        dired-listing-switches "-l --almost-all --human-readable --group-directories-first --no-group"))

(after! doom-modeline
  (setq doom-modeline-percent-position nil
        doom-modeline-persp-icon nil
        doom-modeline-persp-name t
        doom-modeline-position-column-line-format '("%l")
        doom-modeline-total-line-number t))

(after! eglot
  (setq eglot-code-action-indications nil))

(after! eldoc
  (setq eldoc-echo-area-prefer-doc-buffer t
        eldoc-echo-area-use-multiline-p 1))

(after! ghostel
  (map! :map (ghostel-char-mode-map ghostel-semi-char-mode-map)
        "M-1" nil
        "M-2" nil
        "M-3" nil
        "M-4" nil
        "M-5" nil
        "M-6" nil
        "M-7" nil
        "M-8" nil
        "M-9" nil
        "M-0" nil))

(after! git-commit
  (setq git-commit-style-convention-checks
        (delq 'overlong-summary-line git-commit-style-convention-checks)))

(after! markdown-mode
  (map! :map markdown-mode-map
        "M-n" nil
        "M-p" nil))

(after! magit
  (setq git-commit-summary-max-length 72
        ;; magit-diff-fontify-hunk t
        magit-ediff-dwim-show-on-hunks t)

  (map! :map magit-mode-map
        "M-1" nil
        "M-2" nil
        "M-3" nil
        "M-4" nil
        "M-5" nil
        "M-6" nil
        "M-7" nil
        "M-8" nil
        "M-9" nil
        "M-0" nil))

(after! org
  (setq org-agenda-show-all-dates nil
        org-agenda-skip-deadline-if-done t
        org-agenda-skip-scheduled-if-done t
        org-agenda-skip-timestamp-if-done t
        org-agenda-span 'week
        org-agenda-start-day nil
        org-agenda-start-on-weekday nil
        org-agenda-tags-column 0
        org-deadline-warning-days 3
        org-todo-keywords '((sequence "IN-PROGRESS(i)" "TODO(t)" "WAIT(w)" "HOLD(h)" "|" "DONE(d)" "CANCELLED(c)"))))

(after! org-modern
  (setq org-modern-timestamp '(" %d.%m.%Y %a " . " %H:%M ")))

(after! org-roam-graph
  (setq org-roam-graph-executable "fdp"
        org-roam-graph-extra-config '(("overlap" . "false"))
        org-roam-graph-link-hidden-types '("file" "fuzzy" "http" "https")))

(after! pixel-scroll
  (map! :map pixel-scroll-precision-mode-map
        "<prior>" #'ismd/ghostel-page-up
        "<next>"  #'ismd/ghostel-page-down))

(after! projectile
  (setq projectile-project-search-path
        '("~/coding")))

(after! python
  (set-eglot-client! '(python-mode python-ts-mode) '("basedpyright-langserver" "--stdio"))
  (setq-default eglot-workspace-configuration
                '(:basedpyright (:analysis (:typeCheckingMode "standard")))))

(after! treemacs
  (setq treemacs-indentation '(22 px)
        treemacs-width 30)
  (treemacs-follow-mode +1)

  (add-hook! 'treemacs-mode-hook
    (face-remap-add-relative 'default :height 0.95)))

;; Slim down treemacs-nerd-icons icons:
;; - Drop the expand/collapse chevrons: the open/closed folder icon already
;;   shows the state.  They're baked into the dir icons as
;;   "<chevron>\t<folder>\t", and file icons are padded with " \t" to line up
;;   with them, so strip both prefixes to keep folders and files aligned.
;; - Every icon ends with a tab, which with `tab-width' 1 snaps the label to the
;;   next column: a 1-2 char gap that varies per row.  Icons all have the same
;;   width, so a fixed narrow space keeps labels aligned.  GUI only, as a
;;   fractional-width space can't render on a tty.
(after! treemacs-nerd-icons
  (let ((theme (treemacs--find-theme "nerd-icons"))
        (gap (propertize " " 'display '(space :width 1.2)))
        (prefixes (list ?\s
                        (string-to-char (nerd-icons-octicon "nf-oct-chevron_down"))
                        (string-to-char (nerd-icons-octicon "nf-oct-chevron_right")))))
    (dolist (gui '(t nil))
      (let ((icons (if gui
                       (treemacs-theme->gui-icons theme)
                     (treemacs-theme->tui-icons theme))))
        (maphash
         (lambda (ext icon)
           ;; Some GUI icons are a " " carrying the real icon in its `display'
           ;; property.  Keep the gap outside it: no nested display specs.
           (let* ((display (get-text-property 0 'display icon))
                  (wrapped (stringp display))
                  (str (if wrapped display icon))
                  (tail ""))
             (when (and (> (length str) 2)
                        (memq (aref str 0) prefixes)
                        (eq (aref str 1) ?\t))
               (setq str (substring str 2)))
             (when (and gui (string-suffix-p "\t" str))
               (setq str (substring str 0 -1)
                     tail gap))
             (puthash ext
                      (concat (if wrapped (propertize icon 'display str) str)
                              tail)
                      icons)))
         icons))))
  (treemacs-load-theme "nerd-icons"))

(after! vertico
  (setq vertico-cycle nil)

  (map! :map vertico-map
        "C-SPC" #'+vertico/embark-preview
        "C-v" #'vertico-scroll-up
        "M-v" #'vertico-scroll-down))

(after! vterm
  (map! :map vterm-mode-map
        "M-1" nil
        "M-2" nil
        "M-3" nil
        "M-4" nil
        "M-5" nil
        "M-6" nil
        "M-7" nil
        "M-8" nil
        "M-9" nil
        "M-0" nil))

(use-package! atomic-chrome
  :config
  (setq atomic-chrome-buffer-open-style 'frame
        atomic-chrome-create-file-strategy '(("/tmp/atomic-chrome/")
                                             (buffer :extension (nil)))
        atomic-chrome-url-major-mode-alist '(("github\\.com" . gfm-mode)
                                             ("gitlab\\.com" . gfm-mode)
                                             ("reddit\\.com" . markdown-mode)))
  (atomic-chrome-start-server))

(use-package! avy
  :bind ("M-s s" . avy-goto-char-timer))

(use-package! claude-code-ide
  :bind ("C-c RET" . claude-code-ide-menu)
  :custom
  (claude-code-ide-cli-path "~/.local/bin/claude")
  ;; (claude-code-ide-no-flicker t)
  (claude-code-ide-show-claude-window-in-ediff nil)
  (claude-code-ide-terminal-backend 'ghostel)
  ;; (claude-code-ide-vterm-render-delay 0.01)
  :config
  (claude-code-ide-emacs-tools-setup))

(use-package! copilot
  ;; :hook
  ;; (conf-mode . copilot-mode)
  ;; (prog-mode . copilot-mode)
  ;; (text-mode . copilot-mode)
  ;; (copilot-mode . (lambda ()
  ;;                   (setq-local copilot--indent-warning-printed-p t)))
  :custom
  (copilot-idle-delay 0.2)
  (copilot-indent-offset-warning-disable t)
  :bind
  ("C-c t C" . copilot-mode)
  (:map copilot-completion-map
        ("TAB"     . copilot-accept-completion)
        ("C-e"     . copilot-accept-completion-by-line)
        ("C-g"     . copilot-clear-overlay)
        ("C-c C-n" . copilot-next-completion)
        ("C-c C-p" . copilot-previous-completion)
        ("M-f"     . copilot-accept-completion-by-word)))

(use-package! difftastic-bindings
  :after magit
  :config (difftastic-bindings-mode))

(use-package! dirvish
  :hook
  (dirvish-directory-view-mode . ismd/dirvish-setup-pane)
  (dirvish-setup . ismd/dirvish-setup-pane)
  :bind
  (:map dirvish-mode-map
        ("RET" . ismd/dirvish-find-file)
        ("DEL" . dired-up-directory)
        ("TAB" . dirvish-subtree-toggle)
        ("C-c C-c" . dired-create-empty-file)
        ("M-i" . ismd/dirvish-sync-other-pane)

        ;; ("*" . '(dirvish-mark-menu :wk "Mark menu"))
        ;; ("." . '(dired-create-empty-file :wk "Create empty file"))
        ;; ("," . '(dirvish-setup-menu :wk "Setup menu"))
        ;; ("^" . '(dirvish-subtree-up :wk "Subtree up"))
        ;; ("?" . '(dirvish-dispatch :wk "Dispatch menu"))
        ("C" . ismd/dired-do-copy)
        ("D" . ismd/dired-do-delete)
        ;; ("e" . '(dirvish-emerge-menu :wk "Emerge menu"))
        ;; ("f" . '(dirvish-file-info-menu :wk "File info menu"))
        ;; ("h" . '(dirvish-history-menu :wk "History menu"))
        ("j" . dirvish-quick-access)
        ("l" . dirvish-layout-toggle)
        ;; ("N" . '(dirvish-narrow :wk "Narrow"))
        ("o" . ismd/dirvish-open-in-other-window)
        ("q" . ismd/dirvish-quit)
        ("R" . ismd/dired-do-rename)
        ;; ("r" . '(dirvish-history-jump :wk "Jump to history"))
        ;; ("s" . '(dirvish-quicksort :wk "Quicksort menu"))
        ("x" . ismd/dired-do-flagged-delete)
        ;; ("y" . '(dirvish-yank-menu :wk "Yank menu"))
        )
  :custom
  ;; Custom option: its setter rebuilds the `dirvish-quick-access' menu,
  ;; so `setq' won't work.
  (dirvish-quick-access-entries
   '(("~" "~/" "Home")
     ("c" "~/coding/" "Coding")
     ("d" "~/Downloads/" "Downloads")
     ("n" "~/Nextcloud/" "Nextcloud")
     ("s" "~/src/" "Src")
     ("t" "~/tmp/" "Tmp")))
  (dirvish-quick-access-function #'ismd/dirvish-quick-access-visit)
  :config
  ;; (setq dirvish-attributes           ; The order *MATTERS* for some attributes
  ;;       ;; '(vc-state subtree-state nerd-icons collapse git-msg file-time file-size)
  ;;       '(vc-state subtree-state nerd-icons collapse git-msg file-size)
  ;;       dirvish-side-attributes
  ;;       '(vc-state nerd-icons collapse))
  ;; (setq dirvish-large-directory-threshold 20000)
  ;; (setq dirvish-mode-line-format
  ;;       '(:left (sort symlink) :right (omit yank index)))
  ;; (setq dirvish-reuse-session t)
  ;; (setq dirvish-side-width 28)
  ;; (setq dirvish-subtree-prefix "  ")

  (dirvish-peek-mode)
  (dirvish-side-follow-mode)

  ;; (dirvish-define-preview eza (file)
  ;;   "Use `eza' to generate directory preview."
  ;;   :require ("eza") ; tell Dirvish to check if we have the executable
  ;;   (when (file-directory-p file) ; we only interest in directories here
  ;;     `(shell . ("eza" "-al" "--color=always" "--icons=always"
  ;;                "--group-directories-first" ,file))))
  ;;
  ;; (push 'eza dirvish-preview-dispatchers)
  ;;
  ;; ;; Use project.el instead of vc-root-dir for project detection
  ;; ;; This allows dirvish to recognize projects marked with .project.el
  ;; (define-advice dirvish--vc-root-dir (:override () use-project-root)
  ;;   "Use project.el instead of vc-root-dir."
  ;;   (when-let* ((proj (project-current)))
  ;;     (expand-file-name (project-root proj))))
  )

(use-package! ef-themes
  :init
  ;; This makes the Modus commands listed below consider only the Ef
  ;; themes.  For an alternative that includes Modus and all
  ;; derivative themes (like Ef), enable the
  ;; `modus-themes-include-derivatives-mode' instead.  The manual of
  ;; the Ef themes has a section that explains all the possibilities:
  ;;
  ;; - Evaluate `(info "(ef-themes) Working with other Modus themes or taking over Modus")'
  ;; - Visit <https://protesilaos.com/emacs/ef-themes#h:6585235a-5219-4f78-9dd5-6a64d87d1b6e>
  (ef-themes-take-over-modus-themes-mode 1)
  :bind
  (("<f5>" . modus-themes-rotate)
   ("C-<f5>" . modus-themes-select)
   ("M-<f5>" . modus-themes-load-random))
  :config
  ;; All customisations here.
  (setq modus-themes-mixed-fonts t)
  (setq modus-themes-italic-constructs t)

  ;; Finally, load your theme of choice (or a random one with
  ;; `modus-themes-load-random', `modus-themes-load-random-dark',
  ;; `modus-themes-load-random-light').
  (modus-themes-load-theme 'ef-maris-light))

(use-package! eldoc-box
  :bind ("C-c c h" . eldoc-box-help-at-point)
  :custom
  ;; (eldoc-box-max-pixel-width 900)
  ;; (eldoc-box-max-pixel-height 600)
  (eldoc-box-clear-with-C-g t))

(use-package! gh-copilot-chat
  :hook (git-commit-setup . gh-copilot-chat-insert-commit-message-no-clobber)
  :custom
  ;; (gh-copilot-chat-commit-model "claude-sonnet-5")
  (gh-copilot-chat-frontend 'shell-maker))

(use-package! org-roam-ui
  :after org-roam
  :config
  (setq org-roam-ui-follow t
        org-roam-ui-open-on-start t
        org-roam-ui-sync-theme t
        org-roam-ui-update-on-save t))

(use-package! preview-tab
  :custom
  (preview-tab-include-named-files t)
  :config
  (preview-tab-mode 1))

(use-package! super-save
  :custom
  (auto-save-default nil)
  (super-save-auto-save-when-idle t)
  (super-save-silent t)
  :config
  (super-save-mode +1))

(use-package! systemd
  :defer t
  :hook (systemd-mode . eglot-ensure)
  :config
  (set-eglot-client! 'systemd-mode '("systemd-lsp")))

(use-package! websocket
  :after org-roam)

(add-hook! '(magit-diff-mode-hook
             magit-mode-hook
             magit-status-mode-hook
             with-editor-mode-hook)
  (display-line-numbers-mode -1))

(remove-hook! '(text-mode-hook conf-mode-hook) #'display-line-numbers-mode)
(remove-hook 'undo-fu-mode-hook #'global-undo-fu-session-mode)
