" vim-forcewrite - Plugin entrypoint
" Author: Benjamin Mundt <bmundt6@gmail.com>
" License: MIT

if exists('g:loaded_forcewrite')
  finish
endif
let g:loaded_forcewrite = 1

" Define primary user commands
command! -bang -range=% -nargs=? -complete=file ForceWrite call forcewrite#write(<bang>0, <line1>, <line2>, <q-args>)
command! -bang -range=% -nargs=? -complete=file FW         call forcewrite#write(<bang>0, <line1>, <line2>, <q-args>)

" Optional alias for :W (enabled by default if :W is not already defined)
if get(g:, 'forcewrite_define_w_command', 1) && !exists(':W')
  command! -bang -range=% -nargs=? -complete=file W call forcewrite#write(<bang>0, <line1>, <line2>, <q-args>)
endif
