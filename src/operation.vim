" 操作配置

" 开启鼠标支持（用于滚轮平滑滚动）
set mouse=
set mousescroll=ver:1,hor:6

" 文本缩进
" nmap <tab> V>
" nmap <s-tab> V<
vmap <tab> >gv
vmap <s-tab> <gv

" 行移动
nnoremap <M-up> :m .-2<CR>==
nnoremap <M-down> :m .+1<CR>==
inoremap <M-up> <Esc>:m .-2<CR>==gi
inoremap <M-down> <Esc>:m .+1<CR>==gi
vnoremap <M-up> :m '<-2<CR>gv=gv
vnoremap <M-down> :m '>+1<CR>gv=gv

" 跳到单词前后
map <C-LEFT> b
map <C-RIGHT> w

" Shift + 方向键选中文本（Normal / Visual / Insert 模式）
nnoremap <S-Left> v<Left>
nnoremap <S-Right> v<Right>
nnoremap <S-Up> v<Up>
nnoremap <S-Down> v<Down>
vnoremap <S-Left> <Left>
vnoremap <S-Right> <Right>
vnoremap <S-Up> <Up>
vnoremap <S-Down> <Down>
inoremap <expr> <S-Left>  col('.') > 1 ? "\<Esc>v" : "\<Esc>"
inoremap <expr> <S-Right> col('.') >= col('$') ? "\<Esc>" : (col('.') == 1 ? "\<Esc>v" : "\<Esc>lv")
inoremap <expr> <S-Up>    (col('.') > 1 && col('.') < col('$')) ? "\<Esc>lv\<Up>" : "\<Esc>v\<Up>"
inoremap <expr> <S-Down>  (col('.') > 1 && col('.') < col('$')) ? "\<Esc>lv\<Down>" : "\<Esc>v\<Down>"

" 分屏
map sl :set splitright<CR>:vsplit<CR>
map sh :set nosplitright<CR>:vsplit<CR>
map sk :set nosplitbelow<CR>:split<CR>
map sj :set splitbelow<CR>:split<CR>

" 切换分屏
map <LEADER>l <C-w>l
map <LEADER>k <C-w>k
map <LEADER>h <C-w>h
map <LEADER>j <C-w>j

" 改变分屏大小
map <LEADER><up> :res +3<CR>
map <LEADER><down> :res -3<CR>
" map <LEADER><right> :vertical resize-3<CR>
" map <LEADER><left> :vertical resize+3<CR>

" 设置tab
map <LEADER>t :tabe<CR>
map <LEADER>- :-tabnext<CR>
map <LEADER>= :+tabnext<CR>
nnoremap <LEADER><Tab> <C-^>

" 复制到剪贴板
" nmap <c-v> "+gp
" vmap <c-c> "+y

" 保存快捷键
inoremap <C-S> <Esc>:w<CR>li
nnoremap <C-S> :w<CR>
" inoremap <C-Z> <Esc>uli

" 删除， d为删除，x为剪切
nnoremap d "_d
vnoremap d "_d

" 刷新配置
map R :source $MYVIMRC<CR>
" 大写S对应保存
map S :w<CR>
" 大写Q对应退出
map Q :q<CR>

" 中文全角冒号进入命令行
nnoremap ： :
nnoremap 、 /

" 切换右侧函数大纲（按 空格+o 打开/关闭大纲）
nnoremap <silent> <Leader>o :<C-u>CocOutline<CR>

" 缓冲区切换
map <leader><Right> :bnext<CR>
map <leader><Left> :bprevious<CR>

" 删除缓冲区（保留分屏窗口布局，仅关闭文件）
if has('nvim')
lua << EOF
_G.close_buffer_keep_window = function()
  local bufnr = vim.api.nvim_get_current_buf()
  if vim.bo[bufnr].modified then
    vim.notify("文件有未保存的修改，请先保存！", vim.log.levels.WARN)
    return
  end

  -- 寻找下一个可供显示的候选 buffer
  local target_buf = nil
  local alt_buf = vim.fn.bufnr('#')
  if alt_buf > 0 and alt_buf ~= bufnr and vim.fn.buflisted(alt_buf) == 1 then
    target_buf = alt_buf
  else
    local buffers = vim.fn.getbufinfo({ buflisted = 1 })
    for _, b in ipairs(buffers) do
      if b.bufnr ~= bufnr and vim.bo[b.bufnr].buftype == '' then
        target_buf = b.bufnr
        break
      end
    end
  end

  -- 将显示该 buffer 的所有窗口安全切换到候选 buffer 或新建空白 buffer
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_get_buf(win) == bufnr then
      if target_buf and vim.api.nvim_buf_is_valid(target_buf) then
        vim.api.nvim_win_set_buf(win, target_buf)
      else
        local new_buf = vim.api.nvim_create_buf(true, false)
        vim.api.nvim_win_set_buf(win, new_buf)
      end
    end
  end

  -- 安全销毁原 buffer，此时分屏窗口完好无损
  if vim.api.nvim_buf_is_valid(bufnr) then
    vim.cmd('silent! bdelete ' .. bufnr)
  end
end
EOF
nnoremap <silent> <Leader>w :lua _G.close_buffer_keep_window()<CR>
else
nnoremap <silent> <Leader>w :bp<bar>sp<bar>bn<bar>bd<CR>
endif

" 格式化选中区域
vmap <leader>f  <Plug>(coc-format-selected) 
xmap <leader>f  <Plug>(coc-format-selected)
" 格式化整个文件
nmap <leader>f  <Plug>(coc-format)

" Neovim 0.11+: 自动识别并使 coc.nvim 继承项目 .vscode/settings.json
if has('nvim')
lua << EOF
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    local root = vim.fs.root(0, { ".vscode", ".git" })
    if not root then return end
    local vscode_settings = root .. "/.vscode/settings.json"
    local vim_dir = root .. "/.vim"
    local coc_settings = vim_dir .. "/coc-settings.json"

    if vim.uv.fs_stat(vscode_settings) and not vim.uv.fs_stat(coc_settings) then
      vim.fn.mkdir(vim_dir, "p")
      vim.uv.fs_symlink("../.vscode/settings.json", coc_settings)
    end
  end
})
EOF
endif


