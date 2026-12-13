" Print each run of characters with its syntax group: line: [Group]text ...
set nocompatible
let &rtp = expand('<sfile>:p:h:h') . ',' . &rtp
filetype plugin indent on
syntax on
edit `=argv(0)`
let out = []
for l in range(1, line('$'))
  let s = getline(l) | let cur = '' | let acc = '' | let parts = []
  for c in range(1, len(s))
    let n = synIDattr(synID(l, c, 0), 'name')
    if n !=# cur
      if acc !=# '' | call add(parts, '[' . cur . ']' . acc) | endif
      let cur = n | let acc = ''
    endif
    let acc .= s[c-1]
  endfor
  if acc !=# '' | call add(parts, '[' . cur . ']' . acc) | endif
  call add(out, printf('%3d: %s', l, join(parts, '')))
endfor
call writefile(out, '/dev/stdout', 'a')
qa!
