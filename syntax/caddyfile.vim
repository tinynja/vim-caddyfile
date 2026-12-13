" Vim syntax file
" Language:			Caddyfile
" Maintainer:		0az <0az@afzhou.com>
" Original Author:	Josh Glendenning <josh@isobit.io>
"
" The Caddyfile has no fixed set of keywords: any plugin can add directives.
" Highlighting is therefore positional. The first token of a line is a site
" address, global option, directive or subdirective depending on how deeply
" it is nested; everything after it on the line is an argument.

if exists('b:current_syntax')
	finish
endif

let s:cpo_save = &cpo
set cpo&vim

syn case match
" Strings, heredocs and blocks can span many lines.
syn sync fromstart

" A block opener is a `{` that ends its line, optionally followed by a comment.
" Any other `{` starts a placeholder.
let s:open = '{\ze\s*\%(#.*\)\=$'
let s:close = '^\s*\zs}'

" Tokens {{{1
syn keyword caddyTodo contained TODO FIXME XXX NOTE
" `#` only starts a comment at the beginning of a token.
syn match caddyComment "\%(^\|\s\)\zs#.*$" contains=caddyTodo,@Spell

" {$VAR} and {$VAR:default} are substituted when the Caddyfile is parsed.
syn match caddyEnvVar "{\$[A-Za-z_][A-Za-z0-9_]*\%(:[^}]*\)\=}"
" Runtime placeholders: {host}, {http.request.header.X-Foo}, {args[0]}, ...
syn match caddyPlaceholder "{[^[:space:]{}\"'`$][^[:space:]{}\"'`]*}"

syn match caddyEscape contained "\\."
syn region caddyString start=+"+ skip=+\\\\\|\\"+ end=+"+ contains=caddyEscape,caddyPlaceholder,caddyEnvVar
syn region caddyRawString start=+`+ end=+`+ contains=caddyPlaceholder,caddyEnvVar
syn region caddyHeredoc matchgroup=caddyHeredocDelim start="<<\z([A-Za-z0-9_]\+\)\s*$" end="^\s*\z1\>" contains=caddyPlaceholder,caddyEnvVar

" Standalone numbers, durations (1m30s) and sizes (10MB, 512KiB).
syn match caddyNumber "\%(^\|\s\)\zs-\=\d\+\%(\.\d\+\)\=\%(\%(ns\|us\|ms\|s\|m\|h\|d\)\+\|[kKMGTPE]i\=[bB]\=\|[bB]\)\=\ze\%(\s\|$\)"
" Status code classes: 2xx, 5xx.
syn match caddyNumber "\%(^\|\s\)\zs[1-5]xx\ze\%(\s\|$\)"
" Matcher tokens: @name, path matchers and the `*` wildcard.
syn match caddyNamedMatcher "\%(^\|\s\)\zs@[^[:space:]{}#]\+"
syn match caddyPath "\%(^\|\s\)\zs/[^[:space:]]*" contains=caddyPlaceholder,caddyEnvVar
syn match caddyWildcard "\%(^\|\s\)\zs\*\ze\%(\s\|$\)"

syn cluster caddyArgs contains=caddyComment,caddyEnvVar,caddyPlaceholder,caddyString,caddyRawString,caddyHeredoc,caddyNumber,caddyNamedMatcher,caddyPath,caddyWildcard

" Line heads {{{1
" Everything at the top level that isn't otherwise matched is a site address
" (the group keeps its historical name, caddyHost).
syn match caddyHost "[^[:space:],#{}]\+" contains=caddyEnvVar,caddyPlaceholder
" Order matters: for items starting at the same position, the last one
" defined wins.
let s:head = '^\s*\zs[^[:space:]#{}"`]\S*'
exe 'syn match caddySubdirective contained "' . s:head . '"'
exe 'syn match caddyDirective contained "' . s:head . '"'
exe 'syn match caddyGlobalOption contained "' . s:head . '"'
syn match caddyNamedMatcherDef contained "^\s*\zs@[^[:space:]{}#]\+"
syn match caddyImport "^\s*\zsimport\>"
syn match caddyImportTarget "\%(^\s*import\s\+\)\@<=[^[:space:]#{}]\S*"

" Blocks {{{1
syn cluster caddyDirectives contains=caddyDirective,caddyNamedMatcherDef,caddyImport,caddyImportTarget,caddyMatcherBlock,caddyRouteBlock,caddyBlock,@caddyArgs
syn cluster caddySubdirectives contains=caddySubdirective,caddyNamedMatcherDef,caddyImport,caddyImportTarget,caddyMatcherBlock,caddyRouteBlock,caddyBlock,@caddyArgs

" A directive's block holds subdirectives, and can be nested to any depth.
exe 'syn region caddyBlock contained transparent fold matchgroup=caddyDelimiter start="' . s:open . '" end="' . s:close . '" contains=@caddySubdirectives'
" Blocks of directives that take other directives as their contents.
let s:routes = 'route\|handle\|handle_path\|handle_errors\|handle_response\|import'
exe 'syn region caddyRouteBlock contained transparent fold matchgroup=caddyDelimiter start="\%(^\s*\%(' . s:routes . '\)\>.*\)\@<=' . s:open . '" end="' . s:close . '" contains=@caddyDirectives'
" A named matcher definition holds matchers.
exe 'syn region caddyMatcherBlock contained transparent fold matchgroup=caddyDelimiter start="\%(^\s*@\S\+\s\+\)\@<=' . s:open . '" end="' . s:close . '" contains=@caddySubdirectives'

" Top level {{{1
" A Caddyfile with a single site may leave out its braces: the first line is
" then the site address and the rest of the file holds its directives. The
" preamble covers any comments before the first line of real content. It must
" consume the first line: an empty match would hide its first character.
syn region caddyPreamble matchgroup=caddyComment start="\%^\s*\%(#.*\)\=\n" end="^\ze\s*[^[:space:]#]" contains=caddyComment nextgroup=caddyBareSite
let s:bare = 'matchgroup=caddyHost start="^\s*\zs\%(import\>\)\@![^[:space:]#{}(&]\%(.\{-}[^[:space:]{,]\)\=\ze\s*\%(\s#.*\)\=$" end="\%$" contains=@caddyDirectives'
exe 'syn region caddyBareSite contained' s:bare

" Snippets `(name)` and named routes `&(name)`.
syn match caddySnippetDef "^\s*\zs&\=([^)[:space:]]\+)" contains=caddySnippet
syn match caddySnippet contained "[^()&]\+"

exe 'syn region caddySiteBlock transparent fold matchgroup=caddyDelimiter start="' . s:open . '" end="' . s:close . '" contains=@caddyDirectives'
exe 'syn region caddySnippetBlock transparent fold matchgroup=caddyDelimiter start="\%(^\s*&\=([^)]\+)\s*\)\@<=' . s:open . '" end="' . s:close . '" contains=@caddyDirectives'
" A block with no address before it holds the global options.
exe 'syn region caddyGlobalBlock transparent fold matchgroup=caddyDelimiter start="^\s*\zs' . s:open . '" end="' . s:close . '" contains=caddyGlobalOption,caddyImport,caddyImportTarget,caddyBlock,@caddyArgs'

" The address can also be the very first line of the file.
exe 'syn region caddyBareSite' substitute(s:bare, 'start="\^', 'start="\\%^', '')

" Highlighting {{{1
hi def link caddyHost Identifier
hi def link caddyGlobalOption Keyword
hi def link caddyDirective Keyword
hi def link caddySubdirective Structure
hi def link caddyImport PreProc
hi def link caddyImportTarget Identifier
hi def link caddySnippetDef PreProc
hi def link caddySnippet Identifier
hi def link caddyNamedMatcherDef Identifier
hi def link caddyNamedMatcher Identifier
hi def link caddyPath Directory
hi def link caddyWildcard Special
hi def link caddyPlaceholder Special
hi def link caddyEnvVar PreProc
hi def link caddyString String
hi def link caddyRawString String
hi def link caddyHeredoc String
hi def link caddyHeredocDelim Delimiter
hi def link caddyEscape SpecialChar
hi def link caddyNumber Number
hi def link caddyDelimiter Delimiter
hi def link caddyComment Comment
hi def link caddyTodo Todo

let b:current_syntax = 'caddyfile'

let &cpo = s:cpo_save
unlet s:cpo_save s:open s:close s:head s:routes s:bare

" vim: foldmethod=marker
