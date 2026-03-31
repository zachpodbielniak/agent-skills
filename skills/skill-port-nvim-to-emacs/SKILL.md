---
name: skill-port-nvim-to-emacs
description: >
  Port a Neovim plugin (Lua) to an Emacs Lisp package for Doom Emacs with Evil
  mode. Trigger when asked to port, convert, rewrite, or translate a Neovim
  plugin to Emacs, when the user mentions "port to emacs", "emacs version",
  or "doom emacs plugin", or when porting a plugin that uses vim.fn.jobstart,
  buftype=acwrite, vim.api.nvim_create_user_command, or vim keymap.set.
---

# Skill: Port Neovim Plugin to Emacs (Doom + Evil)

Port Lua-based Neovim plugins to self-contained Emacs Lisp packages for Doom
Emacs with Evil mode. The goal is idiomatic Emacs Lisp that preserves Vim
muscle memory: `:w` to commit buffer actions, Evil Ex commands (`:PluginCmd`)
mirroring Neovim user commands, and Evil normal-state keybindings matching the
original plugin's keymaps. Derived from porting email-nvim to email-emacs.

## When to Use

- Asked to port, convert, rewrite, or translate a Neovim Lua plugin to Emacs
- User mentions "port to Doom Emacs", "emacs version of", or "emacs equivalent"
- Plugin uses `buftype=acwrite` + `BufWriteCmd` (`:w` does something custom)
- Plugin uses `vim.api.nvim_create_user_command` for Ex-style commands
- Plugin wraps a CLI backend via `vim.fn.jobstart` (async subprocesses)

## Prerequisites

- Emacs 29+ (for `json-parse-string`, `make-process` with `:noquery`)
- Doom Emacs with `evil` module enabled (`:editor evil +everywhere`)
- The target user's Doom config directory (typically `~/.config/doom/`)
- Read access to the source Neovim plugin
- Any CLI backend the plugin wraps (e.g. `email.c`, `fzf`, external binaries)

## Instructions

1. **Read the entire Neovim plugin source.** Identify:
   - All Lua modules and their responsibilities
   - How the CLI backend is invoked (sync vs async, stdin, JSON output)
   - Buffer types (`buftype`, autocmds like `BufWriteCmd`, `BufWipeout`)
   - User commands (`vim.api.nvim_create_user_command`)
   - Keymaps (`vim.keymap.set`, buffer-local keymaps)
   - Highlight groups (`vim.api.nvim_set_hl`)
   - State management (per-buffer tables, module-level variables)

2. **Decide on the output structure.** For Doom Emacs the standard is a
   single `.el` file (not a multi-file package), matching the pattern used
   by custom modules like `vimban.el` and `shell-runner.el`:
   - One file: `<package-name>.el`
   - Hosted in a git repo, installed via `packages.el` with `:type git`
   - User configures via `use-package!` in `config.el`

3. **Map Neovim concepts to Emacs equivalents** using the table in the
   Reference section below. Build the file in this order:
   - File header (`;;; lexical-binding: t`)
   - Configuration variables (`defvar`)
   - Faces (`defface`)
   - Backend / subprocess functions
   - Buffer modes (one `define-derived-mode` per view)
   - Public interactive commands (`;;;###autoload defun`)
   - Evil Ex command registration (`with-eval-after-load 'evil`)
   - `(provide 'package-name)`

4. **Implement the async backend.** Replace `vim.fn.jobstart` with
   `make-process`. Key pattern:
   ```elisp
   (defun pkg--run-async (args callback)
     (let* ((cmd (append (list pkg-cmd) args))
            (out-buf (generate-new-buffer " *pkg-async*")))
       (make-process
        :name "pkg-backend"
        :buffer out-buf
        :command cmd
        :noquery t
        :sentinel
        (lambda (proc _event)
          (unless (process-live-p proc)
            (let* ((exit (process-exit-status proc))
                   (out  (with-current-buffer (process-buffer proc)
                           (buffer-string))))
              (kill-buffer (process-buffer proc))
              (funcall callback (= exit 0) (string-trim out))))))))
   ```
   Parse JSON output with `(json-parse-string raw :object-type 'alist :array-type 'list)`.

5. **Port each buffer type as a `define-derived-mode`.**
   - Read-only views (reader, folder list): derive from `special-mode`
   - Editable views (inbox with `dd`, compose): derive from `text-mode`
   - Set `truncate-lines t` for inbox-style list buffers
   - Name buffers with `generate-new-buffer` using a `*pkg-view: label*` pattern

6. **Implement `:w` interception** for buffers where `:w` does something
   custom (delete messages, send email, etc.). This replaces `buftype=acwrite`
   + `BufWriteCmd`:
   - Register a handler on `write-contents-functions` (buffer-local, via `nil t`)
   - The handler **must return `t`** to prevent actual file write
   - Set a dummy `buffer-file-name` so Evil's `:w` calls `save-buffer` rather
     than prompting for a file path:
     ```elisp
     (setq buffer-file-name
           (expand-file-name (format "pkg-buffer--%d" (emacs-pid))
                             temporary-file-directory))
     (set-buffer-modified-p nil)
     ```
   - Call `(set-buffer-modified-p nil)` after renders to keep `:w` quiet
     until there are actual changes to commit

7. **Set up Evil keybindings in each mode.** Do this inside the
   `define-derived-mode` body, guarded by `(bound-and-true-p evil-mode)`:
   ```elisp
   (when (bound-and-true-p evil-mode)
     (evil-local-set-key 'normal (kbd "RET") #'pkg-open-item)
     (evil-local-set-key 'normal (kbd "q")   #'kill-current-buffer)
     (evil-local-set-key 'motion (kbd "q")   #'kill-current-buffer))
   ```
   Mirror the original Neovim keymaps as closely as possible. Add both
   `'normal` and `'motion` bindings for navigation keys (`q`, `RET`, `DEL`)
   so they work regardless of Evil state.

8. **Register Evil Ex commands.** Wrap in `(with-eval-after-load 'evil ...)`,
   **never** in `(when (fboundp 'map!) ...)` which fails at runtime:
   ```elisp
   (with-eval-after-load 'evil
     (evil-ex-define-cmd "PluginCmd"       #'pkg-open)
     (evil-ex-define-cmd "PluginCmdOther"  #'pkg-compose))
   ```
   Do **not** put `map!` inside the package file — it is a Doom macro only
   valid during config load time and will fail with "invalid function: map!"
   when the package is loaded at runtime.

9. **Add Doom keybindings in `config.el`**, not in the package file:
   ```elisp
   (use-package! my-package
     :config
     (setq my-package-cmd "binary-name")
     (map! :leader
           :desc "Open thing"  "x x" #'pkg-open
           :desc "Compose"     "x c" #'pkg-compose))
   ```

10. **Apply syntax highlighting** using `put-text-property` with
    `'font-lock-face` after each render. For static content (reader, compose
    headers), apply once at render time. For frequently-redrawn buffers
    (inbox), apply inside the render function with `with-silent-modifications`:
    ```elisp
    (save-excursion
      (goto-char (point-min))
      (put-text-property (line-beginning-position) (line-end-position)
                         'font-lock-face 'pkg-header-face)
      (forward-line 1)
      ...)
    ```

11. **Wire up package installation.** In `packages.el`, use `:type git` for
    non-GitHub/GitLab hosts (`:fetcher` is a quelpa keyword, not straight.el):
    ```elisp
    (package! my-package
      :recipe (:type git
               :host nil
               :repo "https://git.example.com/user/my-package"))
    ```
    For GitHub: `(:host github :repo "user/repo")`. Run `doom sync` after
    adding to `packages.el`. If the package was already cloned at an old
    commit before a fix was pushed, run `doom sync -u` to pull updates.

12. **Test the port.** Byte-compile to catch errors:
    ```bash
    emacs --batch --eval "(byte-compile-file \"my-package.el\")" 2>&1 | grep -i warning
    ```
    Expected benign warnings: `evil-local-set-key` / `evil-ex-define-cmd` not
    known (evil not loaded in batch mode). Any other warnings are real bugs.

## Reference

### Neovim → Emacs Concept Mapping

| Neovim (Lua) | Emacs Lisp |
|---|---|
| `vim.fn.jobstart(args, opts)` | `make-process :command ... :sentinel ...` |
| `vim.fn.system(cmd, stdin)` | `shell-command-to-string` / `call-process` |
| `vim.fn.json_decode(str)` | `json-parse-string str :object-type 'alist` |
| `vim.api.nvim_create_buf(true, true)` | `generate-new-buffer "*name*"` |
| `vim.api.nvim_set_current_buf(bufnr)` | `switch-to-buffer buf` |
| `vim.api.nvim_buf_set_lines(...)` | `erase-buffer` + `insert` (inside `let ((inhibit-read-only t))`) |
| `vim.api.nvim_buf_get_lines(...)` | `split-string (buffer-string) "\n"` |
| `vim.api.nvim_win_get_width(0)` | `(window-width (get-buffer-window buf))` |
| `vim.api.nvim_win_set_cursor(0, {l,c})` | `goto-char (point-min)` + `forward-line (1- l)` |
| `vim.bo[bufnr].buftype = 'acwrite'` | `add-hook 'write-contents-functions #'handler nil t` + dummy `buffer-file-name` |
| `vim.bo[bufnr].buftype = 'nofile'` | `(define-derived-mode ... special-mode ...)` |
| `vim.bo[bufnr].modifiable = false` | `(setq buffer-read-only t)` or `special-mode` |
| `vim.bo[bufnr].modified = false` | `(set-buffer-modified-p nil)` |
| `vim.api.nvim_create_autocmd('BufWriteCmd', ...)` | `add-hook 'write-contents-functions #'handler nil t` |
| `vim.api.nvim_create_autocmd('BufWipeout', ...)` | `add-hook 'kill-buffer-hook #'handler nil t` |
| `vim.api.nvim_create_user_command('Cmd', ...)` | `evil-ex-define-cmd "Cmd" #'fn` (wrapped in `with-eval-after-load 'evil`) |
| `vim.keymap.set('n', key, fn, {buffer=bufnr})` | `evil-local-set-key 'normal (kbd key) #'fn` |
| `vim.api.nvim_set_hl(0, 'Group', {link='Other'})` | `(defface group-face '((t :inherit other-face)) "...")` |
| `vim.api.nvim_buf_add_highlight(...)` | `put-text-property start end 'font-lock-face 'face-name` |
| `vim.notify(msg, vim.log.levels.ERROR)` | `(message "pkg: %s" msg)` |
| `vim.ui.input({prompt=p}, cb)` | `(read-string p)` then call handler |
| `vim.fn.confirm(prompt, '&Yes\n&No', 2)` | `(y-or-n-p prompt)` |
| `pcall(vim.api.nvim_buf_set_name, bufnr, name)` | `(ignore-errors (rename-buffer name t))` |
| `vim.schedule(fn)` | Not needed — `make-process` sentinel runs in main thread |
| `states[bufnr] = {...}` (per-buffer state table) | `defvar-local` buffer-local variables |
| `string.rep('─', n)` | `(make-string n ?─)` |

### `:w` Interception Pattern (Full)

Replaces Neovim's `buftype=acwrite` + `BufWriteCmd` autocmd:

```elisp
;; In the mode setup (inside define-derived-mode body or open function):
(add-hook 'write-contents-functions #'pkg--handle-write nil t)

;; Dummy file-name prevents Evil from calling (write-file) interactively:
(setq buffer-file-name
      (expand-file-name (format "pkg-buf--%d" (emacs-pid))
                        temporary-file-directory))
(set-buffer-modified-p nil)

;; The handler:
(defun pkg--handle-write ()
  "Handle :w — do the custom action instead of writing a file.
Returns t to tell write-contents-functions the save was handled."
  ;; ... do the work ...
  (set-buffer-modified-p nil)
  t)  ;; <-- must return non-nil
```

### Buffer-Local State Pattern

Replaces Neovim's `states[bufnr] = {...}` table:

```elisp
;; Declare at top level:
(defvar-local pkg--folder nil   "Current folder for this buffer.")
(defvar-local pkg--messages nil "Message list for this buffer.")
(defvar-local pkg--loading nil  "Non-nil while async fetch is in progress.")

;; Access from another buffer:
(buffer-local-value 'pkg--folder other-buf)
```

### Async Process + JSON Pattern

```elisp
(defun pkg--fetch (folder callback)
  (email--run-async (list "read" "--json" "-f" folder)
    (lambda (ok output)
      (if ok
          (funcall callback
                   (or (json-parse-string output
                                          :object-type 'alist
                                          :array-type 'list)
                       '())
                   nil)
        (funcall callback nil output)))))
```

JSON object keys become symbols: `"content_type"` → symbol `content_type`.
Access with `(alist-get 'content_type msg)`.

### Common Gotchas

1. **`map!` belongs in `config.el`, not the package.** `map!` is a Doom macro
   expanded at config load time. Calling it from inside a package loaded at
   runtime causes "invalid function: map!". Always put `map!` in the
   `use-package!` `:config` block in the user's `config.el`.

2. **`:fetcher` vs `:type`.** straight.el uses `:type git :host nil :repo url`
   for arbitrary git URLs. `:fetcher` is a quelpa keyword and causes
   "Keyword argument :fetcher not one of ..." errors in Doom.

3. **`doom sync` does not auto-update.** If a bug fix is pushed after the
   initial clone, `doom sync` says "No packages need attention" and does NOT
   pull. Run `doom sync -u` to update all packages to latest.

4. **`write-contents-functions` handler must return `t`.** Returning `nil`
   falls through to actual file I/O (which will fail or create a junk file).

5. **`let` vs `let*` in closures.** If a lambda defined inside `let` captures
   another variable from the same `let`, it won't see it (parallel binding).
   Use `let*` when a lambda needs to close over sibling bindings:
   ```elisp
   ;; WRONG — `do-send` can't see `body` (parallel let binding)
   (let ((body ...) (do-send (lambda () ... body ...))) ...)
   ;; CORRECT
   (let* ((body ...) (do-send (lambda () ... body ...))) ...)
   ```

6. **Evil state coverage.** `'normal` alone is not enough for read-only
   buffers derived from `special-mode` — Evil often enters `'motion` state.
   Bind `q`, `RET`, `DEL` on both `'normal` and `'motion`.

7. **`buffer-file-name` must be non-nil for `:w` to work.** If `buffer-file-name`
   is nil, Evil's `:w` calls `(write-file)` interactively, prompting for a
   path before `write-contents-functions` ever fires. Set a dummy path in
   `temporary-file-directory` — the file is never created.

8. **`inhibit-read-only t` for rendering into special-mode buffers.**
   `special-mode` sets `buffer-read-only t`. Wrap all render writes:
   ```elisp
   (let ((inhibit-read-only t))
     (erase-buffer)
     (insert ...))
   ```

9. **`with-silent-modifications` for text properties on read-only buffers.**
   `put-text-property` will signal an error on a read-only buffer without this:
   ```elisp
   (with-silent-modifications
     (put-text-property start end 'font-lock-face 'my-face))
   ```

10. **`forward-line` is relative, not absolute.** To reach line N (1-based)
    from `(point-min)`, use `(forward-line (1- N))`. To skip N lines and land
    at line N+1, use `(forward-line N)` from `(point-min)`.

11. **Byte-compile warnings from Evil are benign in batch mode.** Running
    `emacs --batch` without Doom/Evil loaded produces warnings for
    `evil-local-set-key` and `evil-ex-define-cmd`. These functions exist at
    runtime inside Doom. All other warnings are real bugs.

12. **`with-eval-after-load 'evil` fires immediately if evil is already loaded.**
    This is fine — at Doom startup, evil loads before user config, so the
    `with-eval-after-load` form runs synchronously when the package loads.

## Output Format

- One file: `<package-name>.el` in the package repo root
- `README.md` documenting installation, configuration variables, and all keybindings
- `LICENSE` (AGPLv3 to match email-nvim and other tools in this ecosystem)
- Two lines added to the user's Doom config:
  - `packages.el`: one `package!` declaration with `:type git` recipe
  - `config.el`: one `use-package!` block with `setq` config and `map!` bindings

## Examples

### Example: Porting a plugin with async CLI backend and `:w` send

**Input:** Neovim plugin `compose.lua` — compose buffer, headers parsed from
text, `:w` sends email via `email.c send -t addr -s subject --body ...`

**Result:** `email-emacs.el` excerpt:

```elisp
(defvar-local email-compose--in-reply-to nil)

(defun email--compose-handle-write ()
  (let* ((headers (email--compose-parse-headers))
         (to      (plist-get headers :to))
         (body    (save-excursion
                    (goto-char (point-min))
                    (forward-line (plist-get headers :sep-line))
                    (buffer-substring-no-properties (point) (point-max))))
         (do-send (lambda ()
                    (email--backend-send
                     (list :to to :body body
                           :in-reply-to email-compose--in-reply-to)
                     (lambda (ok _)
                       (when ok (kill-buffer (current-buffer))))))))
    (if (null to)
        (message "email-emacs: no recipients")
      (if email-confirm-send
          (when (y-or-n-p (format "Send to %s?" (string-join to ", ")))
            (funcall do-send))
        (funcall do-send))))
  t)  ;; prevent file write

(define-derived-mode email-compose-mode text-mode "Email:Compose"
  (add-hook 'write-contents-functions #'email--compose-handle-write nil t)
  (setq buffer-file-name
        (expand-file-name (format "email-compose--%d" (emacs-pid))
                          temporary-file-directory))
  (set-buffer-modified-p nil)
  (when (bound-and-true-p evil-mode)
    (evil-local-set-key 'normal (kbd "C-c C-c") #'save-buffer)
    (evil-local-set-key 'normal (kbd "C-c C-k") #'kill-current-buffer)))
```

### Example: Porting a read-only inbox with delete-by-line

**Input:** Neovim `inbox.lua` — `buftype=acwrite`, user deletes lines with
`dd`, `:w` diffs original UIDs against remaining lines and deletes removed ones.

**Result:** `email-emacs.el` excerpt:

```elisp
(defvar-local email-inbox--original-uids nil)
(defvar-local email-inbox--header-lines 2)

(defun email--inbox-handle-write ()
  (let ((current (make-hash-table :test #'equal)))
    (dolist (line (split-string (buffer-string) "\n"))
      (when-let ((uid (email--inbox-uid-from-line line)))
        (puthash uid t current)))
    (let ((deleted (seq-remove (lambda (u) (gethash u current))
                               email-inbox--original-uids)))
      (if (null deleted)
          (message "email-emacs: no changes")
        (when (or (not email-confirm-delete)
                  (y-or-n-p (format "Delete %d message(s)?" (length deleted))))
          (email--backend-delete email-inbox--folder deleted
            (lambda (ok _) (when ok (email--inbox-fetch (current-buffer)))))))))
  t)

(define-derived-mode email-inbox-mode text-mode "Email:Inbox"
  (setq truncate-lines t)
  (add-hook 'write-contents-functions #'email--inbox-handle-write nil t)
  (setq buffer-file-name
        (expand-file-name (format "email-inbox--%d" (emacs-pid))
                          temporary-file-directory))
  (set-buffer-modified-p nil)
  (when (bound-and-true-p evil-mode)
    (evil-local-set-key 'normal (kbd "RET") #'email-inbox-open-message)
    (evil-local-set-key 'normal (kbd "g r") #'email-inbox-refresh)
    (evil-local-set-key 'normal (kbd "q")   #'kill-current-buffer)))
```

## Constraints

- Never put `map!` inside the package `.el` file — it belongs in the user's `config.el`
- Always use `with-eval-after-load 'evil` (not `when (bound-and-true-p evil-mode)`) for
  `evil-ex-define-cmd` — the `bound-and-true-p` guard is for runtime mode setup in
  `define-derived-mode`, but Ex commands need `with-eval-after-load`
- Always use `:type git :host nil :repo url` in `packages.el` for non-GitHub hosts —
  never `:fetcher`
- The `write-contents-functions` handler must always return `t` — returning `nil` allows
  Emacs to fall through to real file I/O
- Never use `let` when a lambda in the binding list needs to close over a sibling binding —
  use `let*`
- Do not call `doom sync` and assume packages are up to date after a push — run
  `doom sync -u` to pull updated commits
