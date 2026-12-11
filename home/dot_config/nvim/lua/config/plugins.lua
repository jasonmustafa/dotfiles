vim.pack.add {
  -- Theme & UI
  { src = 'https://github.com/catppuccin/nvim' },
  { src = 'https://github.com/echasnovski/mini.nvim' },
  { src = 'https://github.com/sh1Nome/mini-pick-preview.nvim' },
  { src = 'https://github.com/nvim-lualine/lualine.nvim' },
  { src = 'https://github.com/folke/todo-comments.nvim' },

  -- Editing & navigation
  { src = 'https://github.com/dmtrKovalenko/fff.nvim' },
  -- { src = 'https://github.com/stevearc/oil.nvim' },
  -- { src = 'https://github.com/malewicz1337/oil-git.nvim' },
  { src = 'https://github.com/akinsho/toggleterm.nvim' },
  { src = 'https://github.com/NMAC427/guess-indent.nvim' },
  { src = 'https://github.com/mfussenegger/nvim-lint' },
  { src = 'https://github.com/windwp/nvim-autopairs' },

  -- LSP & completion
  { src = 'https://github.com/neovim/nvim-lspconfig' },
  { src = 'https://github.com/rafamadriz/friendly-snippets' },
  { src = 'https://github.com/nvim-mini/mini.completion' },
  { src = 'https://github.com/aznhe21/actions-preview.nvim' },

  -- Tooling & misc
  { src = 'https://github.com/lewis6991/gitsigns.nvim' },
  -- { src = 'https://github.com/folke/snacks.nvim' },
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
  { src = 'https://github.com/stevearc/conform.nvim' },
  { src = 'https://github.com/MeanderingProgrammer/render-markdown.nvim' },
  { src = 'https://github.com/nvim-lua/plenary.nvim' },
  { src = 'https://github.com/xvzc/chezmoi.nvim' },
  { src = 'https://github.com/alker0/chezmoi.vim' },
  { src = 'https://github.com/dlyongemallo/diffview-plus.nvim' },
}

-- Theme & UI
require('catppuccin').setup {
  transparent_background = true,
  float = { transparent = true },
}
require('mini.icons').setup()
MiniIcons.mock_nvim_web_devicons()
require('mini.notify').setup()

require 'config.lualine'

require('mini.cursorword').setup()
require('todo-comments').setup { signs = false }
require('mini.indentscope').setup()

-- Editing & navigation
require('nvim-autopairs').setup() -- supports triple backtick closing in markdown files

-- Add/delete/replace surroundings (brackets, quotes, etc.)
-- Examples:
-- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
-- - sd'   - [S]urround [D]elete [']quotes
-- - sr)'  - [S]urround [R]eplace [)] [']
require('mini.surround').setup()

-- require('mini.files').setup { windows = { preview = true }, options = { permanent_delete = false } }
require('mini.files').setup {
  options = {
    -- Let Neovim's built-in DiffTool handle directory arguments from `nvim -d`.
    use_as_default_explorer = not vim.o.diff,
    permanent_delete = false,
  },
}
-- require('oil').setup { view_options = { show_hidden = true }, delete_to_trash = true }

-- require('oil-git').setup()

require('toggleterm').setup { open_mapping = [[<c-\>]], direction = 'float', float_opts = { border = 'rounded' } }

require('guess-indent').setup()

-- Better Around/Inside textobjects
-- Examples:
-- - va)  - [V]isually select [A]round [)]paren
-- - yinq - [Y]ank [I]nside [Next] [Q]uote
-- - ci'  - [C]hange [I]nside [']quote
require('mini.ai').setup { n_lines = 500 }

vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
  callback = function()
    local lint = require 'lint'
    lint.linters_by_ft = {
      bash = { 'shellcheck' },
      dockerfile = { 'hadolint' },
      sh = { 'shellcheck' },
      typescript = { 'eslint' },
      zsh = { 'zsh' },
    }

    -- Only run the linter in buffers that can be modified
    if vim.bo.modifiable then lint.try_lint() end
  end,
})

-- local Snacks = require 'snacks'
-- Snacks.setup {
--   explorer = {
--     enabled = false,
--     replace_netrw = false,
--   },
-- }

-- require('mini.pick').setup {
--   window = {
--     config = function() return { width = math.floor((vim.o.columns - 8) / 2) } end,
--   },
-- }
-- require('mini-pick-preview').setup()

vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == 'fff.nvim' and (kind == 'install' or kind == 'update') then
      if not ev.data.active then vim.cmd.packadd 'fff.nvim' end
      require('fff.download').download_or_build_binary()
    end
  end,
})

vim.g.fff = {
  lazy_sync = true,
  debug = { enabled = true, show_scores = true },
}

-- LSP & completion
require('mini.completion').setup()

local user_mini_group = vim.api.nvim_create_augroup('UserMiniCompletionDisable', { clear = true })

vim.api.nvim_create_autocmd('FileType', {
  -- Targets both native fff.nvim and snacks-backed fff input boxes
  pattern = { 'fff_input', 'snacks_picker_input' },
  desc = 'Disable mini.completion inside fff file pickers',
  group = user_mini_group,
  callback = function() vim.b.minicompletion_disable = true end,
})

require('mini.extra').setup()

-- vim.api.nvim_create_autocmd('FileType', {
--   pattern = 'snacks_picker_input',
--   desc = 'Disable mini.completion for snacks picker',
--   group = vim.api.nvim_create_augroup('user_mini', {}),
--   command = 'lua vim.b.minicompletion_disable=true',
-- })

-- Tooling & misc

-- Highlight, edit, and navigate code
-- :TSUpdate to update parsers
local ts_parsers = {
  'bash',
  'c',
  'diff',
  'dockerfile',
  'html',
  'json',
  'lua',
  'luadoc',
  'markdown',
  'markdown_inline',
  'python',
  'query',
  'typescript',
  'typst',
  'vim',
  'vimdoc',
  'zsh',
}
require('nvim-treesitter').install(ts_parsers)
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args)
    local buf, filetype = args.buf, args.match

    -- chezmoi.vim handles template syntax; treesitter can't parse them
    if filetype:find 'chezmoitmpl' then return end

    local language = vim.treesitter.language.get_lang(filetype)
    if not language then return end

    -- check if parser exists and load it
    if not vim.treesitter.language.add(language) then return end

    -- enables syntax highlighting and other treesitter features
    vim.treesitter.start(buf, language)

    -- enables treesitter based indentation
    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})

require('gitsigns').setup {
  signs = {
    add = { text = '+' },
    change = { text = '~' },
    delete = { text = '_' },
    topdelete = { text = '‾' },
    changedelete = { text = '~' },
  },
  on_attach = function(bufnr)
    local gs = require 'gitsigns'
    local function m(mode, l, r, opts)
      opts = opts or {}
      opts.buffer = bufnr
      vim.keymap.set(mode, l, r, opts)
    end

    m('n', ']c', function() gs.nav_hunk 'next' end, { desc = 'Next hunk' })
    m('n', '[c', function() gs.nav_hunk 'prev' end, { desc = 'Prev hunk' })
    m('n', '<leader>hs', gs.stage_hunk, { desc = 'Stage hunk' })
    m('n', '<leader>hr', gs.reset_hunk, { desc = 'Reset hunk' })
    m('v', '<leader>hs', function() gs.stage_hunk { vim.fn.line '.', vim.fn.line 'v' } end, { desc = 'Stage hunk' })
    m('v', '<leader>hr', function() gs.reset_hunk { vim.fn.line '.', vim.fn.line 'v' } end, { desc = 'Reset hunk' })
    m('n', '<leader>hS', gs.stage_buffer, { desc = 'Stage buffer' })
    m('n', '<leader>hu', gs.undo_stage_hunk, { desc = 'Undo stage hunk' })
    m('n', '<leader>hR', gs.reset_buffer, { desc = 'Reset buffer' })
    m('n', '<leader>hp', gs.preview_hunk, { desc = 'Preview hunk' })
    m('n', '<leader>hb', function() gs.blame_line { full = true } end, { desc = 'Blame line' })
    m('n', '<leader>hd', gs.diffthis, { desc = 'Diff against index' })
    m('n', '<leader>hD', function() gs.diffthis '@' end, { desc = 'Diff against last commit' })
    m('n', '<leader>tb', gs.toggle_current_line_blame, { desc = 'Toggle line blame' })
    m('n', '<leader>tD', gs.toggle_deleted, { desc = 'Toggle deleted' })
  end,
}

require('conform').setup {
  formatters_by_ft = {
    lua = { 'stylua' },
    python = { 'ruff_format' },
    markdown = { 'prettierd' },
    typst = { lsp_format = 'prefer' },
  },
  formatters = {
    prettierd = {
      env = {
        PRETTIERD_DEFAULT_CONFIG = vim.fn.expand '~/.config/nvim/utils/.prettierrc',
      },
    },
  },
}

local miniclue = require 'mini.clue'
miniclue.setup {
  triggers = {
    -- Leader triggers
    { mode = { 'n', 'x' }, keys = '<Leader>' },
    -- `[` and `]` keys
    { mode = 'n', keys = '[' },
    { mode = 'n', keys = ']' },
    -- Built-in completion
    { mode = 'i', keys = '<C-x>' },
    -- `g` key
    { mode = { 'n', 'x' }, keys = 'g' },
    -- Marks
    { mode = { 'n', 'x' }, keys = "'" },
    { mode = { 'n', 'x' }, keys = '`' },
    -- Registers
    { mode = { 'n', 'x' }, keys = '"' },
    { mode = { 'i', 'c' }, keys = '<C-r>' },
    -- Window commands
    { mode = 'n', keys = '<C-w>' },
    -- `z` key
    { mode = { 'n', 'x' }, keys = 'z' },
  },
  clues = {
    -- Enhance this by adding descriptions for <Leader> mapping groups
    miniclue.gen_clues.square_brackets(),
    miniclue.gen_clues.builtin_completion(),
    miniclue.gen_clues.g(),
    miniclue.gen_clues.marks(),
    miniclue.gen_clues.registers(),
    miniclue.gen_clues.windows(),
    miniclue.gen_clues.z(),
    { mode = { 'n', 'x' }, keys = '<Leader>g', desc = '+git' },
    { mode = { 'n', 'x' }, keys = '<Leader>h', desc = '+hunk' },
    { mode = { 'n', 'x' }, keys = '<Leader>p', desc = '+vim.pack' },
    { mode = { 'n', 'x' }, keys = '<Leader>t', desc = '+toggle' },
  },
  window = { delay = 0 },
}

require('mini.git').setup()

require('render-markdown').setup {
  -- Makes headings render with highlighted blocks rather than full width blocks
  heading = { width = 'block', left_pad = 2, right_pad = 4 },
  -- Keeps lines around rendered code blocks for opening and closing triple backticks
  code = { border = 'thick' },
  -- Renders tables with rounded corners
  pipe_table = { preset = 'round' },
}

require('diffview').setup()

require('chezmoi').setup {}
