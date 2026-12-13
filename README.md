# vim-caddyfile

Vim support for [Caddy's](https://caddyserver.com/) [Caddyfile](https://caddyserver.com/docs/caddyfile).

This is a fork of [isobit/vim-caddyfile](https://github.com/isobit/vim-caddyfile)
by Josh Glendenning and its contributors, with a rewritten syntax file,
indentation, formatting and checking.

- **Highlighting** that works with any directive, including ones from plugins.
  A token's meaning comes from where it is: site addresses, global options,
  directives, subdirectives, snippets, named routes, named matchers and
  imports. Placeholders, `{$ENV}` variables, quoted and backtick strings,
  heredocs, paths, numbers and comments are highlighted too, and so is a
  single site written without braces.
- **Indentation** that ignores braces inside strings and comments, and leaves
  the contents of multi-line strings and heredocs alone.
- **Formatting** with `caddy fmt`: `:CaddyFormat` for the buffer, `gq` for a
  range, and optional formatting on save.
- **Checking** with `:make`, which runs `caddy validate` and puts errors in the
  quickfix list.
- **Folding** of every block with `foldmethod=syntax`.
- Comment support for `commentary`-style plugins and NERDCommenter.

See [`:help caddyfile`](doc/caddyfile.txt) for details and options.

## Installation

With [vim-plug](https://github.com/junegunn/vim-plug):

```vim
Plug 'tinynja/vim-caddyfile'
```

With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{ 'tinynja/vim-caddyfile' }
```

With Vim's built-in packages:

```sh
git clone https://github.com/tinynja/vim-caddyfile ~/.vim/pack/plugins/start/vim-caddyfile
vim -u NONE -c 'helptags ~/.vim/pack/plugins/start/vim-caddyfile/doc' -c q
```

Formatting and checking need `caddy` in `$PATH`, or `g:caddyfile_caddy` set to
its location.

## Options

```vim
let g:caddyfile_caddy = 'caddy'           " Caddy executable
let g:caddyfile_formatprg = 1             " set 'formatprg' to caddy fmt
let g:caddyfile_format_on_save = 0        " run :CaddyFormat before writing
let g:caddyfile_make_command = 'validate' " or 'adapt', for :make
```

## Development

Run the tests with `test/run.sh`. With `caddy` installed, it also checks that
the fixtures are valid, formatted Caddyfiles and runs `:make` for real. Highlighting is checked against the expected
syntax groups in `test/expected/`. After an intended change, regenerate them
with `test/run.sh --update` and review the diff.
