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

" When its output is not a terminal, caddy logs JSON lines such as
"	{"level":"error","ts":1,"msg":"adapting config using caddyfile: Caddyfile:3: unrecognized directive: foo"}
"	{"level":"error","ts":1,"msg":"adapting config using caddyfile: parsing caddyfile tokens for 'tls': wrong argument count or unexpected line ending after 'd', at Caddyfile:2 import chain ['Caddyfile:5 (import s)']"}
"	{"level":"warn","ts":1,"msg":"Caddyfile input is not formatted; run 'caddy fmt --overwrite' to fix inconsistencies","adapter":"caddyfile","file":"Caddyfile","line":2}
" `caddy adapt` leaves out the "adapting config using caddyfile: " prefix. Other
" errors have no position, and may be followed by an "error" field.
" In these patterns, \, is a literal comma.
let s:efm = []
for s:prefix in ['adapting config using caddyfile: ', '']
	let s:error = '{"level":"%trror"%.%#"msg":"' . s:prefix
	call extend(s:efm, [
		\ s:error . '%m\, at %f:%l import chain%.%#',
		\ s:error . '%m\, at %f:%l"}',
		\ s:error . '%f:%l: %m"}',
		\ ])
endfor
call extend(s:efm, [
	\ '{"level":"%tarn"%.%#"msg":"%m"\,"adapter":"caddyfile"\,"file":"%f"\,"line":%l}',
	\ '{"level":"%trror"%.%#"msg":"%m"\,"error":%.%#',
	\ '{"level":"%trror"%.%#"msg":"%m"%.%#',
	\ '%-G%.%#',
	\ ])
execute 'CompilerSet errorformat=' . escape(join(s:efm, ','), ' "\|')

let &cpo = s:cpo_save
unlet s:cpo_save s:efm s:prefix s:error
