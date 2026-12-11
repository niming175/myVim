" Neovim 动态启动页：milli.nvim + Startify
if !has('nvim-0.10')
  finish
endif

lua << EOF
local ok, milli = pcall(require, "milli")
if not ok then
  return
end

local opts = { splash = "coffee", loop = true }
local loaded, splash = pcall(milli.load, opts)
if not loaded then
  return
end

local header = { "" }
vim.list_extend(header, vim.deepcopy(splash.frames[1]))
vim.list_extend(header, {
  "",
  "███╗   ██╗ ██╗ ███╗   ███╗ ██╗ ███╗   ██╗  ██████╗   ██╗ ███████╗ ███████╗",
  "████╗  ██║ ██║ ████╗ ████║ ██║ ████╗  ██║ ██╔════╝  ███║ ╚════██║ ██╔════╝",
  "██╔██╗ ██║ ██║ ██╔████╔██║ ██║ ██╔██╗ ██║ ██║  ███╗ ╚██║     ██╔╝ ███████╗",
  "██║╚██╗██║ ██║ ██║╚██╔╝██║ ██║ ██║╚██╗██║ ██║   ██║  ██║    ██╔╝  ╚════██║",
  "██║ ╚████║ ██║ ██║ ╚═╝ ██║ ██║ ██║ ╚████║ ╚██████╔╝  ██║    ██║   ███████║",
  "╚═╝  ╚═══╝ ╚═╝ ╚═╝     ╚═╝ ╚═╝ ╚═╝  ╚═══╝  ╚═════╝   ╚═╝    ╚═╝   ╚══════╝",
  "",
  "来杯咖啡，休息下",
})
local width = 0
for _, line in ipairs(header) do
  width = math.max(width, vim.fn.strdisplaywidth(line))
end

local function padding(text_width)
  return string.rep(" ", math.max(0, math.floor((width - text_width) / 2)))
end

local frame_padding = padding(splash.cols)
for i = 2, #splash.frames[1] + 1 do
  header[i] = frame_padding .. header[i]
end
local footer = header[#header]
header[#header] = padding(vim.fn.strdisplaywidth(footer)) .. footer

vim.g.milli_startify_header = header
vim.g.startify_custom_header = "startify#center(g:milli_startify_header)"

vim.api.nvim_create_autocmd("User", {
  group = vim.api.nvim_create_augroup("MilliStartify", { clear = true }),
  pattern = "Startified",
  callback = function()
    milli.play(vim.api.nvim_get_current_buf(), opts)
  end,
})
EOF
