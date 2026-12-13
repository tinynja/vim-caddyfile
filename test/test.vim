" Behaviour tests, run by test/run.sh. Formatting runs against a stub caddy
" (test/bin/caddy); :make runs against the real one when it is installed.
set nocompatible
let s:root = expand('<sfile>:p:h:h')
let &rtp = s:root . ',' . &rtp
filetype plugin indent on
syntax on
set shortmess+=F
let s:stub = s:root . '/test/bin/caddy'
let g:caddyfile_caddy = s:stub

let s:failed = 0
let s:out = []

function! s:Run(name) abort
	let v:errors = []
	%bwipeout!
	try
		call call('s:Test_' . a:name, [])
	catch /^skip: /
		call add(s:out, 'skip   ' . a:name . ': ' . v:exception[6:])
		return
	catch
		call add(v:errors, v:exception . ' @ ' . v:throwpoint)
	endtry
	if empty(v:errors)
		call add(s:out, 'ok     ' . a:name)
	else
		let s:failed = 1
		call add(s:out, 'FAIL   ' . a:name)
		call extend(s:out, map(copy(v:errors), '"         " . v:val'))
	endif
endfunction

function! s:Buffer(lines) abort
	enew!
	call setline(1, a:lines)
	setfiletype caddyfile
endfunction

" Re-indent a fixture after stripping all indentation outside multi-line
" strings and heredocs, and expect it back unchanged.
function! s:Reindent(fixture) abort
	execute 'edit! ' . fnameescape(s:root . '/test/fixtures/' . a:fixture)
	setlocal shiftwidth=0 tabstop=4
	let expected = getline(1, '$')
	for l in range(1, line('$'))
		if synstack(l, 1)->map({_, v -> synIDattr(v, 'name')})->join(',') !~# 'String\|Heredoc'
			call setline(l, substitute(getline(l), '^\s*', '', ''))
		endif
	endfor
	normal! gg=G
	call assert_equal(expected, getline(1, '$'), a:fixture)
endfunction

function! s:Test_filetype_detection() abort
	for name in ['Caddyfile', 'site.Caddyfile', 'site.caddyfile', 'Caddyfile.prod']
		execute 'edit ' . tempname() . '/' . name
		call assert_equal('caddyfile', &filetype, name)
	endfor
endfunction

function! s:Test_indent_fixtures() abort
	call s:Reindent('full.Caddyfile')
	call s:Reindent('bare.Caddyfile')
	call s:Reindent('heredoc.Caddyfile')
endfunction

function! s:Test_indent_ignores_braces_in_strings() abort
	call s:Buffer(['a {', 'respond "{"', 'respond `', '}`', 'b', '}'])
	setlocal shiftwidth=4 expandtab
	normal! gg=G
	call assert_equal(['a {', '    respond "{"', '    respond `', '}`', '    b', '}'], getline(1, '$'))
endfunction

function! s:Test_indent_typing() abort
	call s:Buffer([])
	setlocal shiftwidth=2 expandtab
	execute "normal! iexample.com {\<CR>reverse_proxy app {\<CR>to a\<CR>}\<CR>}"
	call assert_equal(['example.com {', '  reverse_proxy app {', '    to a', '  }', '}'], getline(1, '$'))
endfunction

function! s:Test_ftplugin_options() abort
	call s:Buffer(['x'])
	call assert_equal('# %s', &l:commentstring)
	call assert_equal(':#', &l:comments)
	call assert_match('fmt -$', &l:formatprg)
	call assert_match('validate --adapter caddyfile --config %:S$', &l:makeprg)
	call assert_equal(2, exists(':CaddyFormat'))
	setfiletype conf
	call assert_equal('', &l:formatprg)
	call assert_equal(0, exists(':CaddyFormat'))
endfunction

function! s:Test_format() abort
	call s:Buffer(['a {', '    b', '}'])
	call cursor(2, 5)
	CaddyFormat
	call assert_equal(['a {', "\tb", '}'], getline(1, '$'))
	call assert_equal(2, line('.'))
endfunction

function! s:Test_format_error_keeps_buffer() abort
	call s:Buffer(['a {', '    BROKEN', '}'])
	let output = execute('CaddyFormat')
	call assert_equal(['a {', '    BROKEN', '}'], getline(1, '$'))
	call assert_match('unexpected token', output)
endfunction

function! s:Test_format_on_save() abort
	let g:caddyfile_format_on_save = 1
	try
		let file = tempname() . '.Caddyfile'
		execute 'edit ' . file
		call setline(1, ['a {', '    b', '}'])
		write
		call assert_equal(['a {', "\tb", '}'], readfile(file))
	finally
		unlet g:caddyfile_format_on_save
	endtry
endfunction

function! s:Test_errorformat() abort
	call s:Buffer(['x'])
	" Lines as caddy 2.11 prints them when its output is not a terminal.
	let lines = [
		\ '{"level":"info","ts":1,"msg":"using config from file","file":"Caddyfile"}',
		\ '{"level":"error","ts":1,"msg":"adapting config using caddyfile: Caddyfile:3: unrecognized directive: foo"}',
		\ '{"level":"error","ts":1,"msg":"adapting config using caddyfile: parsing caddyfile tokens for ''tls'': wrong argument count or unexpected line ending after ''d'', at sites/a.caddy:7 import chain [''Caddyfile:5 (import s)'']"}',
		\ '{"level":"error","ts":1,"msg":"adapting config using caddyfile: syntax error: unexpected token ''hi'', expecting ''}'', at Caddyfile:2 import chain: ['''']"}',
		\ '{"level":"error","ts":1,"msg":"parsing caddyfile tokens for ''tls'': wrong argument count, at Caddyfile:4"}',
		\ '{"level":"warn","ts":1,"msg":"Caddyfile input is not formatted; run ''caddy fmt --overwrite'' to fix inconsistencies","adapter":"caddyfile","file":"Caddyfile","line":2}',
		\ '{"level":"error","ts":1,"msg":"loading config: boom","error":"x"}',
		\ 'Valid configuration',
		\ ]
	let qf = getqflist({'lines': lines, 'efm': &l:errorformat}).items
	call assert_equal([
		\ ['Caddyfile', 3, 'e', 'unrecognized directive: foo'],
		\ ['sites/a.caddy', 7, 'e', "parsing caddyfile tokens for 'tls': wrong argument count or unexpected line ending after 'd'"],
		\ ['Caddyfile', 2, 'e', "syntax error: unexpected token 'hi', expecting '}'"],
		\ ['Caddyfile', 4, 'e', "parsing caddyfile tokens for 'tls': wrong argument count"],
		\ ['Caddyfile', 2, 'w', "Caddyfile input is not formatted; run 'caddy fmt --overwrite' to fix inconsistencies"],
		\ ['', 0, 'e', 'loading config: boom'],
		\ ], map(filter(qf, 'v:val.valid'), {_, e -> [bufname(e.bufnr), e.lnum, e.type, e.text]}))
endfunction

function! s:Test_make_with_caddy() abort
	if !executable('caddy')
		throw 'skip: caddy not found'
	endif
	let dir = tempname()
	call mkdir(dir)
	let cwd = getcwd()
	let g:caddyfile_caddy = 'caddy'
	try
		execute 'cd ' . fnameescape(dir)
		call writefile(['a {', "\trespond \"hi\"", "\tfoo bar", '}'], 'Caddyfile')
		edit Caddyfile
		let &shellpipe = '>%s 2>&1'
		silent! make
		call assert_equal([['Caddyfile', 3, 'e', 'unrecognized directive: foo']],
			\ map(filter(getqflist(), 'v:val.valid'), {_, e -> [bufname(e.bufnr), e.lnum, e.type, e.text]}))
	finally
		execute 'cd ' . fnameescape(cwd)
		let g:caddyfile_caddy = s:stub
	endtry
endfunction

function! s:Test_folding() abort
	execute 'edit! ' . fnameescape(s:root . '/test/fixtures/full.Caddyfile')
	setlocal foldmethod=syntax
	call assert_equal(1, foldlevel(3))
	call assert_equal(3, foldlevel(9))
	call assert_equal(0, foldlevel(13))
endfunction

for s:name in map(split(execute('function /_Test_'), "\n"), 'matchstr(v:val, ''_Test_\zs\w\+'')')
	call s:Run(s:name)
endfor
call writefile(s:out, '/dev/stdout', 'a')
execute s:failed ? 'cquit!' : 'qall!'
