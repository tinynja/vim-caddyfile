" Vim indent file
" Language:			Caddyfile
" Maintainer:		0az <0az@afzhou.com>
" Original Author:	Josh Glendenning <josh@isobit.io>

if exists('b:did_indent')
	finish
endif
let b:did_indent = 1

setlocal nolisp
setlocal autoindent
" Leave the whitespace of lines whose indent does not change, such as the
" contents of heredocs, which caddy compares character by character.
setlocal preserveindent
setlocal indentexpr=GetCaddyfileIndent(v:lnum)
setlocal indentkeys=0},!^F,o,O

let b:undo_indent = 'setlocal autoindent< indentexpr< indentkeys< lisp< preserveindent<'

if exists('*GetCaddyfileIndent')
	finish
endif

let s:cpo_save = &cpo
set cpo&vim

" Syntax groups whose text is taken literally, braces included.
let s:literal = '^caddy\%(String\|RawString\|Heredoc\|HeredocDelim\|Comment\|Todo\|Escape\|Placeholder\|EnvVar\)$'

function! s:InLiteral(lnum, col) abort
	for id in synstack(a:lnum, a:col)
		if synIDattr(id, 'name') =~# s:literal
			return 1
		endif
	endfor
	return 0
endfunction

function! s:HasSyntax() abort
	return exists('b:current_syntax') && b:current_syntax ==# 'caddyfile'
endfunction

" Does the line open a block? Its last token, ignoring a comment, is `{`.
function! s:OpensBlock(lnum) abort
	let line = getline(a:lnum)
	let col = match(line, '\%(^\|\s\){\s*\%(#.*\)\=$')
	if col < 0
		return 0
	endif
	let col = stridx(line, '{', col) + 1
	return !s:HasSyntax() || !s:InLiteral(a:lnum, col)
endfunction

" Does the line close a block? It starts with `}`.
function! s:ClosesBlock(lnum) abort
	let col = match(getline(a:lnum), '^\s*\zs}')
	return col >= 0 && (!s:HasSyntax() || !s:InLiteral(a:lnum, col + 1))
endfunction

" Does the line start inside a string or heredoc that began on a line above?
function! s:Continues(lnum) abort
	if !s:HasSyntax()
		return 0
	endif
	for id in synstack(a:lnum, 1)
		if synIDattr(id, 'name') =~# '^caddy\%(String\|RawString\|Heredoc\|HeredocDelim\)$'
			return 1
		endif
	endfor
	return 0
endfunction

function! GetCaddyfileIndent(lnum) abort
	" Leave the contents of multi-line strings and heredocs alone: their
	" whitespace is part of the value.
	if s:Continues(a:lnum)
		return -1
	endif

	let prev = prevnonblank(a:lnum - 1)
	if prev == 0
		return 0
	endif

	" Does the previous line open a block? Check it before moving to the line
	" its token started on, because the `{` is at its end.
	let opens = s:OpensBlock(prev)

	" A line that ends a multi-line token takes the indent of the line where
	" the token began.
	while prev > 1 && s:Continues(prev)
		let prev = prevnonblank(prev - 1)
	endwhile

	let ind = indent(prev)
	if opens
		let ind += shiftwidth()
	endif
	if s:ClosesBlock(a:lnum)
		let ind -= shiftwidth()
	endif
	return max([ind, 0])
endfunction

let &cpo = s:cpo_save
unlet s:cpo_save
