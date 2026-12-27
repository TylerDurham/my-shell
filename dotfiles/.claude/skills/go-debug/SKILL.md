---
name: go-debug
description: Set up debugging for a local Go project in Neovim (nvim-dap with Delve) by writing .vscode/launch.json entries for its programs. Use when the user wants to debug a Go project, or to add, fix or update its debug configuration.
argument-hint: "[program] [arguments to run it with]"
allowed-tools: Read, Bash(go list:*), Bash(go build -o /dev/null:*), Bash(git check-ignore:*), Bash(nvim --headless "+lua for _, c in ipairs(require('dap.ext.vscode').getconfigs()) do print(c.name) end" +qa)
---

Write debug configurations for the Go project in the current directory. Do not ask for confirmation.

Arguments: $ARGUMENTS

- With a program name, set up only that one, using any arguments given.
- Otherwise set up every program in the project.

nvim-dap reads `.vscode/launch.json` from the directory Neovim was started in. No Neovim config is needed.

## Steps

1. Find the programs. Work from the directory that holds `go.mod`; if there is none, say so and stop.

   ```bash
   go list -f '{{if eq .Name "main"}}{{.ImportPath}} {{.Dir}}{{end}}' ./...
   ```

   If this prints nothing, the project is a library: skip to step 6 and explain how to debug its tests.

2. Learn how each program is run. Check whichever exist: `.vscode/launch.json`, `justfile`, `Makefile`, `.air.toml`, `README*`, `.env.example`, and the `main` package itself. Look for arguments, build tags, the working directory and required environment variables. Do not read `.env`; it may hold secrets.

3. Write `.vscode/launch.json`. Add one entry per program, plus one per subcommand only if the project clearly documents it as the usual way to run.

   ```json
   {
     "version": "0.2.0",
     "configurations": [
       {
         "name": "<program>",
         "type": "go",
         "request": "launch",
         "mode": "debug",
         "program": "${workspaceFolder}/<path to main package>",
         "cwd": "${workspaceFolder}",
         "args": [],
         "outputMode": "remote"
       }
     ]
   }
   ```

   If the file exists, edit it in place: keep its other entries, inputs and comments, and update an entry only if it covers the same program and arguments.

   These rules differ from VS Code, because nvim-dap passes the entry straight to Delve:

   - `args` must be a list with one item per argument.
   - To prompt for arguments, when the user asks for it or the program has many subcommands, set `"args": "${input:cmdArgs}"` and add this next to `configurations`. The user's `dap.lua` splits the answer into a list. The `id` may only contain letters, digits and underscores.

     ```json
     "inputs": [
       { "id": "cmdArgs", "type": "promptString", "description": "Arguments", "default": "<usual arguments>" }
     ]
     ```

   - Always set `outputMode` to `remote`, or the program's output is not shown.
   - `envFile` is silently ignored. Do not use it.
   - `${selectedText}` is not supported.
   - Build tags go in `"buildFlags": "-tags=<tags>"`.
   - Harmless settings can go in `"env": { "NAME": "value" }`. Never write a secret there.
   - No trailing commas.
   - If the usual arguments would change or delete real data, such as a database migration, point them at a scratch path instead and mention it in the report.

   Do not add entries for tests or for attaching to a process. nvim-dap-go already provides them.

4. Check that each program builds, adding `-tags` if it uses them, and that Neovim can read the file. Do not run the programs.

   ```bash
   go build -o /dev/null ./<path to main package>
   nvim --headless "+lua for _, c in ipairs(require('dap.ext.vscode').getconfigs()) do print(c.name) end" +qa
   ```

   The second command must list every entry. Fix the file if it does not. If a build fails, report the error but do not change the project's code.

5. If a program needs variables from `.env`, check whether it loads that file itself. If not, tell the user to start Neovim with them loaded, since the program inherits Neovim's environment:

   ```bash
   (set -a; . ./.env; set +a; nvim)
   ```

6. Report briefly: the entries added or changed, anything that could not be worked out, and whether `git check-ignore .vscode/launch.json` shows the file is ignored. Then how to use it:

   - Start Neovim in the project root and open a Go file. `<F9>` sets a breakpoint, `<F5>` starts and picks an entry.
   - `<F10>` steps over, `<F11>` steps into, `<S-F5>` stops.
   - `<leader>Dt` debugs the test under the cursor. To attach, press `<F5>` and pick `Attach`.
