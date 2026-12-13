" Vim filetype plugin
" Language:			Caddyfile
" Maintainer:		0az <0az@afzhou.com>
" Original Author:	Josh Glendenning <josh@isobit.io>

if exists('b:did_ftplugin')
	finish
endif
let b:did_ftplugin = 1

let s:cpo_save = &cpo
set cpo&vim

setlocal commentstring=#\ %s
setlocal comments=:#
setlocal formatoptions-=t formatoptions+=croql
" Caddy's own formatter indents with tabs.
setlocal noexpandtab

let b:undo_ftplugin = 'setlocal commentstring< comments< formatoptions< expandtab<'
	\ . ' | silent! delcommand -buffer CaddyFormat'

if get(g:, 'caddyfile_formatprg', 1) && executable(get(g:, 'caddyfile_caddy', 'caddy'))
	let &l:formatprg = shellescape(get(g:, 'caddyfile_caddy', 'caddy')) . ' fmt -'
	let b:undo_ftplugin .= ' | setlocal formatprg<'
endif

command! -buffer -bar CaddyFormat call caddyfile#Format()

if get(g:, 'caddyfile_format_on_save', 0)
	augroup caddyfile_format
		autocmd! * <buffer>
		autocmd BufWritePre <buffer> call caddyfile#Format()
	augroup END
	let b:undo_ftplugin .= ' | execute "autocmd! caddyfile_format * <buffer>"'
endif

if !exists('b:current_compiler')
	compiler caddy
	let b:undo_ftplugin .= ' | unlet! b:current_compiler | setlocal makeprg< errorformat<'
endif

" NERDCommenter knows nothing about Caddyfiles.
let s:delimiters = {'left': '#'}
if exists('g:NERDDelimiterMap')
	if !has_key(g:NERDDelimiterMap, 'caddyfile')
		let g:NERDDelimiterMap.caddyfile = s:delimiters
	endif
elseif exists('g:NERDCustomDelimiters')
	if !has_key(g:NERDCustomDelimiters, 'caddyfile')
		let g:NERDCustomDelimiters.caddyfile = s:delimiters
	endif
else
	let g:NERDCustomDelimiters = {'caddyfile': s:delimiters}
endif
unlet s:delimiters

let &cpo = s:cpo_save
unlet s:cpo_save
