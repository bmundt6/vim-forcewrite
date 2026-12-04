" vim-forcewrite - Autoload implementation
" Author: Benjamin Mundt <bmundt6@gmail.com>
" License: MIT

if exists('g:autoloaded_forcewrite')
  finish
endif
let g:autoloaded_forcewrite = 1

""
" Save the buffer or a specified range to disk, completely bypassing Vim's
" external modification checks and prompts.
"
" @param bang      Integer: 1 if invoked with '!', 0 otherwise (suppresses autocommands)
" @param line1     Integer: Starting line of the range (1-based)
" @param line2     Integer: Ending line of the range (1-based)
" @param file_arg  String:  Optional explicit target filename or path
""
function! forcewrite#write(bang, line1, line2, file_arg) abort
  let l:target = empty(a:file_arg) ? expand('%:p') : fnamemodify(a:file_arg, ':p')
  if empty(l:target)
    echoerr 'E32: No file name'
    return
  endif

  let l:is_current_file = (empty(a:file_arg) || fnamemodify(a:file_arg, ':p') ==# expand('%:p'))
  let l:is_whole_buffer = (a:line1 == 1 && a:line2 == line('$'))

  " Pre-write autocommands (unless bang is specified)
  if !a:bang
    if l:is_whole_buffer && l:is_current_file
      silent! doautocmd BufWritePre
    else
      silent! doautocmd FileWritePre
    endif
  endif

  " Extract lines in the specified range
  let l:lines = getline(a:line1, a:line2)

  " Handle file encoding conversion
  let l:fenc = empty(&fileencoding) ? &encoding : &fileencoding
  if l:fenc !=# '' && l:fenc !=# &encoding
    let l:converted = []
    for l:line in l:lines
      call add(l:converted, iconv(l:line, &encoding, l:fenc))
    endfor
    let l:lines = l:converted
  endif

  " Handle Byte Order Mark (BOM)
  if &bomb
    let l:bom = ''
    if l:fenc ==# 'utf-8' || (empty(l:fenc) && &encoding ==# 'utf-8')
      let l:bom = "\xef\xbb\xbf"
    elseif l:fenc ==# 'ucs-2' || l:fenc ==# 'utf-16'
      let l:bom = "\xff\xfe"
    endif
    if !empty(l:bom) && !empty(l:lines)
      let l:lines[0] = l:bom . l:lines[0]
    endif
  endif

  " Handle line endings and file formats
  let l:flags = 's' " 's' calls fsync() to ensure data is written to disk
  if &fileformat ==# 'dos'
    let l:dos_lines = []
    for l:line in l:lines
      call add(l:dos_lines, l:line . "\r")
    endfor
    let l:lines = l:dos_lines
  elseif &fileformat ==# 'mac'
    let l:blob = join(l:lines, "\r") . (&endofline ? "\r" : '')
    let l:lines = [l:blob]
    let l:flags .= 'b'
  elseif &binary && !&endofline
    let l:flags .= 'b'
  endif

  " Ensure parent directory exists
  let l:dir = fnamemodify(l:target, ':h')
  if !isdirectory(l:dir)
    call mkdir(l:dir, 'p')
  endif

  " Write buffer lines directly to the filesystem
  let l:res = writefile(l:lines, l:target, l:flags)
  if l:res == -1
    echoerr 'Failed to write file: ' . l:target
    return
  endif

  " Clear modified state if writing the whole buffer to the current file
  if l:is_current_file && l:is_whole_buffer
    setlocal nomodified
  endif

  " Post-write autocommands (unless bang is specified)
  if !a:bang
    if l:is_whole_buffer && l:is_current_file
      silent! doautocmd BufWritePost
    else
      silent! doautocmd FileWritePost
    endif
  endif

  " Provide write confirmation message
  let l:line_count = a:line2 - a:line1 + 1
  let l:byte_count = getfsize(l:target)
  echomsg printf('"%s" %dL, %dB written (forced)', fnamemodify(l:target, ':~:.'), l:line_count, l:byte_count)
endfunction
