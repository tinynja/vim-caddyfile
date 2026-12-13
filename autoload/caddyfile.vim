" Autoload functions for the Caddyfile filetype plugin.

let s:cpo_save = &cpo
set cpo&vim

function! s:Caddy() abort
	return get(g:, 'caddyfile_caddy', 'caddy')
endfunction

" Format the current buffer with `caddy fmt`, keeping the cursor and view.
" On a parse error the buffer is left untouched and the error is reported.
function! caddyfile#Format() abort
	if !executable(s:Caddy())
		echohl ErrorMsg
		echomsg 'caddyfile: ' . s:Caddy() . ' is not executable; set g:caddyfile_caddy'
		echohl None
		return
	endif

	let input = getline(1, '$')
	let output = systemlist(shellescape(s:Caddy()) . ' fmt -', input)
	if v:shell_error && (empty(output) || output[0] =~# '^Error')
		echohl ErrorMsg
		echomsg 'caddyfile: ' . (empty(output) ? 'caddy fmt failed' : join(output, ' '))
		echohl None
		return
	endif
	if output ==# input
		return
	endif

	let view = winsaveview()
	" Replace only the lines that changed, so undo and marks stay useful.
	let n = min([len(input), len(output)])
	let first = 0
	while first < n && input[first] ==# output[first]
		let first += 1
	endwhile
	silent execute 'keepjumps ' . (first + 1) . ',$delete _'
	call append(first, output[first :])
	if first == 0
		silent keepjumps $delete _
	endif
	call winrestview(view)
endfunction

let &cpo = s:cpo_save
unlet s:cpo_save
