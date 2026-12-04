# vim-forcewrite

Unconditional forced file saving for Vim and Neovim.

`vim-forcewrite` provides commands to immediately save your current buffer to disk, completely bypassing Vim's external modification checks and warning prompts (`WARNING: The file has been changed since reading it!!!`).

---

## The Problem

When a file is modified externally (e.g. by another process, Git checkout, build tool, or file synchronizer), Vim detects that the disk timestamp no longer matches the buffer's initial read timestamp (`b_mtime`).

Even when running `:w!`, Vim halts and asks for interactive confirmation:

```text
WARNING: The file has been changed since reading it!!!
Do you really want to write to it (y/n)?
```

In automated workflows, scripts, or fast-paced development where you know your in-memory buffer has the desired state, this prompt can be disruptive.

---

## The Solution

`vim-forcewrite` uses Vim's built-in `writefile()` function to write buffer contents directly to disk, bypassing the internal `buf_write` timestamp comparison while:

- Clearing the buffer's modified flag (`setlocal nomodified`)
- Preserving file formats and line endings (`unix` LF, `dos` CRLF, `mac` CR)
- Respecting buffer character encodings (`&fileencoding` / `iconv`)
- Handling Byte Order Marks (`&bomb`)
- Automatically creating missing parent directories (`mkdir -p`)
- Executing standard `BufWritePre` / `BufWritePost` autocommands (suppressible with `!`)
- Supporting line ranges and custom target paths

---

## Installation

### Using [vim-plug](https://github.com/junegunn/vim-plug)

```vim
Plug 'bmundt6/vim-forcewrite'
```

### Using [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use 'bmundt6/vim-forcewrite'
```

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{ 'bmundt6/vim-forcewrite' }
```

### Using Vim 8+ / Neovim Native Packages

```bash
git clone https://github.com/bmundt6/vim-forcewrite.git ~/.vim/pack/plugins/start/vim-forcewrite
```

---

## Usage

### Commands

| Command | Description |
| :--- | :--- |
| `:ForceWrite` | Save the current buffer to disk, ignoring external modifications |
| `:ForceWrite!` | Save current buffer, suppressing `BufWritePre` / `BufWritePost` hooks |
| `:ForceWrite [path]` | Save current buffer to `[path]`, creating directories if needed |
| `:[range]ForceWrite` | Save only the specified line range (e.g. `:'<,'>ForceWrite`) |
| `:FW` | Short alias for `:ForceWrite` |
| `:W` | Convenient alias for `:ForceWrite` (can be disabled) |

### Recommended Key Mappings

```vim
" In ~/.vimrc or init.vim:
nnoremap <silent> <leader>w :ForceWrite<CR>
nnoremap <silent> <leader>W :ForceWrite!<CR>
```

---

## Configuration

### Disable `:W` alias

If you already have `:W` defined or prefer not to override it:

```vim
let g:forcewrite_define_w_command = 0
```

---

## Running Tests

Run the test suite using `make` or directly in Vim:

```bash
make test
# Or:
vim -u NONE -N -e -s -S test/run_tests.vim
```

---

## License

MIT © [Benjamin Mundt](mailto:bmundt6@gmail.com)
