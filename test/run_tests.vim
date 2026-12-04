" test/run_tests.vim - Test suite for vim-forcewrite
" Run with: vim -u NONE -N -S test/run_tests.vim

set nomore
let s:repo_root = fnamemodify(expand('<sfile>:p'), ':h:h')
let &runtimepath = s:repo_root . ',' . &runtimepath

runtime plugin/forcewrite.vim

let s:temp_dir = tempname() . '_vim_forcewrite_test'
call mkdir(s:temp_dir, 'p')
let s:test_count = 0

function! s:Assert(cond, msg) abort
  if !a:cond
    echohl ErrorMsg
    echomsg 'FAIL: ' . a:msg
    echohl None
    call delete(s:temp_dir, 'rf')
    cq!
  endif
endfunction

function! s:Pass(name) abort
  let s:test_count += 1
  echomsg printf('[PASS %d] %s', s:test_count, a:name)
endfunction

" =============================================================================
" Test 1: External content modification overwritten
" =============================================================================
let s:t1 = s:temp_dir . '/test1.txt'
call writefile(['original line 1', 'original line 2'], s:t1)
execute 'edit ' . s:t1
call setline(1, ['vim updated 1', 'vim updated 2'])
call system('echo "external content modification" > ' . shellescape(s:t1))
ForceWrite
call s:Assert(readfile(s:t1) == ['vim updated 1', 'vim updated 2'], 'Test 1: Content did not overwrite external modification')
call s:Assert(&modified == 0, 'Test 1: Buffer still marked as modified')
call s:Pass('External content modification overwritten cleanly')
bdelete!

" =============================================================================
" Test 2: External timestamp modification in future
" =============================================================================
let s:t2 = s:temp_dir . '/test2.txt'
call writefile(['initial line'], s:t2)
execute 'edit ' . s:t2
call setline(1, ['future timestamp content'])
call system('touch -d "tomorrow" ' . shellescape(s:t2))
ForceWrite
call s:Assert(readfile(s:t2) == ['future timestamp content'], 'Test 2: Failed to overwrite file with future timestamp')
call s:Assert(&modified == 0, 'Test 2: Buffer still marked as modified')
call s:Pass('External future timestamp ignored')
bdelete!

" =============================================================================
" Test 3: DOS CRLF line endings preserved
" =============================================================================
let s:t3 = s:temp_dir . '/test3.txt'
execute 'edit ' . s:t3
setlocal fileformat=dos
call setline(1, ['dos line 1', 'dos line 2'])
ForceWrite
let s:raw_lines = readfile(s:t3, 'b')
call s:Assert(s:raw_lines == ["dos line 1\r", "dos line 2\r", ""], 'Test 3: DOS CRLF line endings not preserved')
call s:Pass('DOS fileformat line endings preserved')
bdelete!

" =============================================================================
" Test 4: Mac (CR-only) line endings preserved
" =============================================================================
let s:t4 = s:temp_dir . '/test4.txt'
execute 'edit ' . s:t4
setlocal fileformat=mac
call setline(1, ['mac line 1', 'mac line 2'])
ForceWrite
let s:raw_mac = readfile(s:t4, 'b')
call s:Assert(s:raw_mac == ["mac line 1\rmac line 2\r"], 'Test 4: Mac CR line endings not preserved')
call s:Pass('Mac fileformat line endings preserved')
bdelete!

" =============================================================================
" Test 5: Partial line range saved to custom destination
" =============================================================================
let s:t5_src = s:temp_dir . '/test5_src.txt'
let s:t5_dst = s:temp_dir . '/test5_dst.txt'
execute 'edit ' . s:t5_src
call setline(1, ['line A', 'line B', 'line C', 'line D'])
execute '2,3ForceWrite ' . s:t5_dst
call s:Assert(readfile(s:t5_dst) == ['line B', 'line C'], 'Test 5: Partial line range write failed')
call s:Pass('Partial line range saved to target')
bdelete!

" =============================================================================
" Test 6: Auto-creation of parent directories
" =============================================================================
let s:t6 = s:temp_dir . '/nested/sub/folder/file.txt'
new
call setline(1, ['deeply nested file'])
execute 'ForceWrite ' . s:t6
call s:Assert(readfile(s:t6) == ['deeply nested file'], 'Test 6: Parent directory creation failed')
call s:Pass('Automatic parent directory creation')
bdelete!

" =============================================================================
" Test 7: Autocommands execution and bang (!) suppression
" =============================================================================
let s:t7 = s:temp_dir . '/test7.txt'
let g:pre_count = 0
let g:post_count = 0
augroup TestForceWriteHooks
  autocmd!
  autocmd BufWritePre * let g:pre_count += 1
  autocmd BufWritePost * let g:post_count += 1
augroup END

execute 'edit ' . s:t7
call setline(1, ['hook testing'])
ForceWrite
call s:Assert(g:pre_count == 1 && g:post_count == 1, 'Test 7: Autocommands did not run on normal ForceWrite')

ForceWrite!
call s:Assert(g:pre_count == 1 && g:post_count == 1, 'Test 7: Bang (!) failed to suppress autocommands')
call s:Pass('Autocommands fired and bang suppression verified')
bdelete!

" =============================================================================
" Test 8: Short command aliases :FW and :W
" =============================================================================
let s:t8 = s:temp_dir . '/test8.txt'
execute 'edit ' . s:t8
call setline(1, ['alias test'])
FW
call s:Assert(readfile(s:t8) == ['alias test'], 'Test 8: :FW alias failed')
call setline(1, ['W alias test'])
W
call s:Assert(readfile(s:t8) == ['W alias test'], 'Test 8: :W alias failed')
call s:Pass('Command aliases :FW and :W verified')
bdelete!

" =============================================================================
" Cleanup and report
" =============================================================================
call delete(s:temp_dir, 'rf')
echomsg printf('ALL %d TESTS PASSED SUCCESSFULLY!', s:test_count)
qall!
