" Vim compiler file
" Compiler:	caddy validate
" Checks the Caddyfile being edited: run :make and see the errors in the
" quickfix list.

if exists('current_compiler')
	finish
endif
let current_compiler = 'caddy'

let s:cpo_save = &cpo
set cpo&vim

if exists(':CompilerSet') != 2
	command -nargs=* CompilerSet setlocal <args>
endif

" `caddy validate` loads and provisions every module, so it catches more than
" adapting the Caddyfile does. Use `adapt` instead with
"	let g:caddyfile_make_command = 'adapt'
execute 'CompilerSet makeprg=' . escape(shellescape(get(g:, 'caddyfile_caddy', 'caddy'))
	\ . ' ' . get(g:, 'caddyfile_make_command', 'validate')
	\ . ' --adapter caddyfile --config', ' \|"') . '\ %:S'

" Errors look like
"	Error: adapting config using caddyfile: Caddyfile:3: unrecognized directive: foo
"	Error: adapting config using caddyfile: parsing caddyfile tokens for 'tls': Caddyfile:7 - Error during parsing: ...
" and warnings like
"	2024/01/01 00:00:00.000	WARN	Caddyfile input is not formatted; run 'caddy fmt --overwrite' to fix inconsistencies	{"adapter": "caddyfile", "file": "Caddyfile", "line": 2}
CompilerSet errorformat=
	\%trror:\ %.%#:\ %f:%l\ -\ Error\ during\ parsing:\ %m,
	\%trror:\ %.%#:\ %f:%l:\ %m,
	\%.%#%tARN%\\s%\\+%m%\\s{\"adapter\":\ \"caddyfile\"\\,\ \"file\":\ \"%f\"\\,\ \"line\":\ %l},
	\%trror:\ %m,
	\%-G%.%#

let &cpo = s:cpo_save
unlet s:cpo_save
