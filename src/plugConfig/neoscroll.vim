lua << EOF
local ok, neoscroll = pcall(require, 'neoscroll')
if not ok then
  return
end

neoscroll.setup({
  mappings = {},               -- 清空所有默认键盘映射，不绑定任何额外快捷键，杜绝误触
  hide_cursor = true,          -- 滚动时暂时隐藏光标
  stop_eof = true,             -- 停在文件开头和末尾
  respect_scrolloff = false,
  cursor_scrolls_alone = true,
  duration_multiplier = 1.0,
  easing = 'linear',           -- 线性匀速，干脆利落
  performance_mode = true,     -- 开启性能模式，减少滚动期间重绘
  ignored_events = {
    'WinScrolled', 'CursorMoved',
  },
})

-- 极速插值：单次仅 20ms，每次 1 行，杜绝事件排队滞后
vim.keymap.set({ 'n', 'v', 'i' }, '<ScrollWheelUp>', function()
  neoscroll.scroll(-1, { move_cursor = false, duration = 20 })
end, { silent = true })
vim.keymap.set({ 'n', 'v', 'i' }, '<ScrollWheelDown>', function()
  neoscroll.scroll(1, { move_cursor = false, duration = 20 })
end, { silent = true })
EOF
