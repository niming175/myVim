" minuet-ai.nvim 实时 AI 幽灵代码补全配置 (Neovim 0.10+)
lua << EOF
local ok, minuet = pcall(require, 'minuet')
if not ok then
  return
end

minuet.setup({
  provider = 'gemini',
  notify = false,    -- 静默容错（避免偶发 503/超时弹出 Press ENTER 打断编码；排障可改为 'warn'）
  request_timeout = 5,
  throttle = 1000,   -- 请求节流间隔（ms），避免频繁触发
  debounce = 400,    -- 停止输入防抖延迟（ms）
  n_completions = 2, -- 每次生成候选条数
  provider_options = {
    gemini = {
      model = 'gemini-3.5-flash-lite',
      api_key = 'GEMINI_API_KEY', -- 读取环境变量 GEMINI_API_KEY
      end_point = 'https://generativelanguage.googleapis.com/v1beta/models',
      stream = true,
      optional = {
        generationConfig = {
          maxOutputTokens = 256,
          thinkingConfig = {
            thinkingLevel = 'low',
          },
        },
        safetySettings = {
          {
            category = 'HARM_CATEGORY_DANGEROUS_CONTENT',
            threshold = 'BLOCK_ONLY_HIGH',
          },
        },
      },
    },
  },
  virtualtext = {
    auto_trigger_ft = { '*' },
    auto_trigger_ignore_ft = {
      'help',
      'gitcommit',
      'gitrebase',
      'nerdtree',
      'coctree',
      'fzf',
      'dap-repl',
      'dapui_scopes',
      'dapui_hover',
      'startify',
    },
    keymap = {
      accept = '<C-j>',      -- 接受整段补全
      accept_line = '<C-l>', -- 接受一行补全
      accept_word = '<M-w>', -- 接受一个单词
      prev = '<C-p>',        -- 上一条建议 / 手动触发
      next = '<C-n>',        -- 下一条建议 / 手动触发
      dismiss = '<C-k>',     -- 取消当前建议
    },
    show_on_completion_menu = false,
  },
})
EOF
