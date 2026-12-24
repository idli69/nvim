# nvim

my neovim 0.12+ config. uses `vim.pack`, `vim.lsp.config`, lazy mason, and maple mono nf.

## install

```sh
git clone https://github.com/idli69/nvim ~/.config/nvim
nvim
```

needs `git`, `ripgrep`, `gcc`/`g++`, `curl`, `tar`. optional: `gdb`, `go`, `python3`, `npm`.

## keys

leader is `<Space>` (hold it a bit for `mini.clue` hints).

- `<Space><Space>` smart find, `ff` files, `fg` grep, `fw` word, `fh` help, `fs` symbols, `fd` diagnostics, `f.` lines
- `<Space>t` toggle terminal (`q` hides it, `<Esc><Esc>` exits terminal mode)
- `-` oil, `s` / `S` flash, `J` diagnostic float, `<Space>U` update plugins
- `gd` / `grr` / `gri` lsp jumps, `grn` rename, `gra` action, `K` docs
- `<C-h/j/k/l>` windows, `<Tab>` / `<S-Tab>` / `<CR>` completion

## contest runner

- `<Space>cp` cpp template
- `<Space>i` open `input.txt` & `expected.txt`
- `<Space>cc` check answer (`-O2`, 5s limit)
- `<Space>s` check with sanitizers
- `<Space>b` debug with gdb
- `<Space>r` run in terminal (c, cpp, go, js, py, rs)
