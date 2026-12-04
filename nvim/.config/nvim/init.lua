vim.loader.enable()

local Util = require 'util'
local map  = Util.map_keys_table


local g   = vim.g
local api = vim.api
local opt = vim.opt
local o   = vim.o


local build_configs = {
	['telescope-fzf-native.nvim'] = { build = 'make', },
	['nvim-treesitter'] = { cmd = 'TSUpdate', },
	['LuaSnip'] = { build = 'make install_jsregexp', },
	['guihua.lua'] = { build = 'make -C lua/fzy', },
}

-- Run build commands if required
vim.api.nvim_create_autocmd('PackChanged', {
	callback = function(ev)
		local name = ev.data.spec.name
		local build_config = build_configs[name] or {}

		local build, cmd = build_config.build, build_config.cmd
		if build ~= nil then
			local buildtbl = vim.iter(build:gmatch([[([^%s]+)]])):totable()
			vim.notify(string.format('Running build command for %s', name))
			local result = vim.system(buildtbl, { cwd = ev.data.path }):wait()
			if result.code ~= 0 then
				vim.notify(string.format('Build for %s failed with code %s: %s', name, result.code, result.stderr))
			end
		end

		if cmd ~= nil and cmd:len() > 0 then
			if not ev.data.active then
				vim.cmd.packadd(name)
			end
			vim.cmd(cmd)
		end
	end
})
vim.api.nvim_create_user_command('PackUpdate',
	function() vim.pack.update() end,
	{ desc = 'Run vim.pack.update' }
)
vim.api.nvim_create_user_command('PackPurge',
	function()
		vim.pack.del(
			vim.iter(vim.pack.get())
			---@diagnostic disable-next-line: undefined-field, missing-return-value
			:filter(function(x) return not x.active end)
			---@diagnostic disable-next-line: undefined-field, missing-return-value
			:map(function(x) return x.spec.name end)
			:totable()
		)
	end,
	{ desc = 'Delete packages that are not currently active' }
)

local gh = function(path) return 'https://github.com/' .. path end
local cb = function(path) return 'https://codeberg.org/' .. path end
vim.pack.add {
	-- Colorscheme, Neovim specific
	gh 'judaew/ronny.nvim',

	-- Regular vim
	gh 'jlcrochet/vim-razor',
	gh 'tpope/vim-abolish',
	gh 'mattn/emmet-vim',

	-- Neovim specific
	gh 'nvim-tree/nvim-web-devicons',
	gh 'NvChad/nvim-colorizer.lua',
	gh 'smoka7/hop.nvim',
	gh 'lukas-reineke/indent-blankline.nvim',
	gh 'nvim-lua/plenary.nvim',
	gh 'nvim-lua/popup.nvim',
	gh 'romgrk/barbar.nvim',
	gh 'Everduin94/nvim-quick-switcher',
	gh 'kylechui/nvim-surround',
	gh 'nvim-neo-tree/neo-tree.nvim',
	gh 'MunifTanjim/nui.nvim',
	gh 's1n7ax/nvim-window-picker',
	gh 'bluz71/nvim-linefly',
	gh 'windwp/nvim-autopairs',
	gh 'LunarVim/bigfile.nvim',
	gh 'rasulomaroff/reactive.nvim',
	gh 'folke/which-key.nvim',
	gh 'BranimirE/fix-auto-scroll.nvim',
	gh 'chentoast/marks.nvim',
	gh 'mei28/qfc.nvim',
	gh 'chrisgrieser/nvim-spider',
	gh 'mcauley-penney/visual-whitespace.nvim',
	cb 'andyg/leap.nvim',
	gh 'kwkarlwang/bufresize.nvim',
	gh 'hat0uma/csvview.nvim',
	gh 'monaqa/dial.nvim',
	gh 'm4xshen/hardtime.nvim',
	gh 'rcarriga/nvim-notify',
	gh 'tiagovla/scope.nvim',

	-- git
	gh 'tpope/vim-fugitive',
	gh 'dlyongemallo/diffview-plus.nvim',
	gh 'rickhowe/diffchar.vim',
	gh 'isakbm/gitgraph.nvim',
	gh 'asnyder13/mini.diff',

	-- mini.nvim
	gh 'nvim-mini/mini.ai',
	gh 'nvim-mini/mini.align',
	gh 'nvim-mini/mini.bracketed',
	gh 'nvim-mini/mini.bufremove',
	gh 'nvim-mini/mini.cmdline',
	gh 'nvim-mini/mini.cursorword',
	gh 'nvim-mini/mini.indentscope',
	gh 'nvim-mini/mini.jump',
	gh 'nvim-mini/mini.move',
	gh 'nvim-mini/mini.operators',
	gh 'nvim-mini/mini.sessions',
	gh 'nvim-mini/mini.starter',
	gh 'nvim-mini/mini.trailspace',

	-- telescope
	gh 'nvim-telescope/telescope.nvim',
	{ src = gh 'nvim-telescope/telescope-fzf-native.nvim' },
	gh 'benfowler/telescope-luasnip.nvim',

	-- Treesitter
	{ src = gh 'nvim-treesitter/nvim-treesitter',         version = 'main', },
	gh 'atusy/treemonkey.nvim',
	gh 'windwp/nvim-ts-autotag',
	gh 'RRethy/nvim-treesitter-endwise',
	gh 'aaronik/treewalker.nvim',
	gh 'Wansmer/treesj',
	gh 'Goose97/timber.nvim',
	gh 'MeanderingProgrammer/render-markdown.nvim',

	-- LSP
	gh 'neovim/nvim-lspconfig',
	gh 'mason-org/mason.nvim',
	gh 'mason-org/mason-lspconfig.nvim',
	gh 'mhartington/formatter.nvim',
	gh 'j-hui/fidget.nvim',
	gh 'rachartier/tiny-inline-diagnostic.nvim',
	gh 'seblyng/roslyn.nvim',
	gh 'ray-x/guihua.lua',
	gh 'ray-x/navigator.lua',
	gh 'chrisgrieser/nvim-rulebook',

	-- cmp for LSP
	gh 'hrsh7th/nvim-cmp',
	gh 'hrsh7th/cmp-nvim-lsp',
	gh 'hrsh7th/cmp-nvim-lua',
	gh 'hrsh7th/cmp-buffer',
	gh 'hrsh7th/cmp-cmdline',
	cb 'FelipeLema/cmp-async-path',
	gh 'ray-x/cmp-treesitter',

	-- Snippets
	gh 'L3MON4D3/LuaSnip',
	-- gh 'rafamadriz/friendly-snippets',
	gh 'honza/vim-snippets',
	gh 'saadparwaiz1/cmp_luasnip',

	-- DAP
	gh 'mfussenegger/nvim-dap',
	gh 'jay-babu/mason-nvim-dap.nvim',
	gh 'theHamsta/nvim-dap-virtual-text',
	gh 'suketa/nvim-dap-ruby',

	-- misc
	gh 'Sckab/rainbow-delimiters.nvim',
	gh 'b0o/schemastore.nvim',
	gh 'bngarren/checkmate.nvim',
}

local notify = require 'notify'
notify.setup {
	merge_duplicates = true,
	render = 'wrapped-compact',
	stages = 'static',
}
vim.notify = notify

vim.cmd.packadd 'nvim.undotree'
vim.cmd.packadd 'nohlsearch'

require 'vim._core.ui2'.enable {}

---- General Settings ----
-- Auto commands
vim.cmd([[
	" https://github.com/jeffkreeftmeijer/vim-numbertoggle
	augroup NumberToggle
		autocmd!
		autocmd BufEnter,FocusGained,InsertLeave,WinEnter * if &nu && mode() != "i" | set rnu   | endif
		autocmd BufLeave,FocusLost,InsertEnter,WinLeave   * if &nu                  | set nornu | endif
		" Keep 'relativenumber' synced, but only when 'number' is changed.
		autocmd OptionSet                                 * if !&nu && expand('<amatch>') == 'number' | set nornu | endif
		autocmd OptionSet                                 * if &nu  && expand('<amatch>') == 'number' | set rnu   | endif
	augroup END

	" https://stackoverflow.com/questions/63906439/how-to-disable-line-numbers-in-neovim-terminal
	augroup neovim_terminal
		autocmd!
		" Enter Terminal-mode (insert) automatically
		autocmd TermOpen * startinsert
		" Disables number lines on terminal buffers
		autocmd TermOpen * :set nonumber norelativenumber
		" allows you to use Ctrl-c on terminal window
		autocmd TermOpen * nnoremap <buffer> <C-c> i<C-c>
	augroup END
]])

vim.filetype.add {
	extension = {
		conf = 'confini',
		var = 'dosini',
		container = 'systemd',
	},
	filename = {
		syslog = 'messages',
	},
	pattern = {
		['appsettings[%.%a]*%.json'] = function(path)
			local dir = path:match('(.+)/.+')
			local csprojs = vim.fn.glob(dir .. '/*.csproj', false, true)
			local is_dotnet = #csprojs ~= 0
			return is_dotnet and 'jsonc' or 'json'
		end,
		['%.zsh_history.*'] = 'zsh',
	}
}
-- vim.filetype.add seems to just be broken for detecting certain file types.
Util.ftset('*syslog*', 'messages')
Util.ftset('*.zsh_history*', 'zsh')

-- Search for visual selection
-- https://vim.fandom.com/wiki/Search_for_visually_selected_text
vim.cmd([[
	" Search for selected text, forwards or backwards.
	vnoremap <silent> * :<C-U>
		\let old_reg=getreg('"')<Bar>let old_regtype=getregtype('"')<CR>
		\gvy/<C-R>=&ic?'\c':'\C'<CR><C-R><C-R>=substitute(
		\escape(@", '/\.*$^~['), '\_s\+', '\\_s\\+', 'g')<CR><CR>
		\gVzv:call setreg('"', old_reg, old_regtype)<CR>
	vnoremap <silent> # :<C-U>
		\let old_reg=getreg('"')<Bar>let old_regtype=getregtype('"')<CR>
		\gvy?<C-R>=&ic?'\c':'\C'<CR><C-R><C-R>=substitute(
		\escape(@", '?\.*$^~['), '\_s\+', '\\_s\\+', 'g')<CR><CR>
		\gVzv:call setreg('"', old_reg, old_regtype)<CR>
]])

---- General
local yank_hl = function() vim.hl.hl_op { timeout = 350 } end
api.nvim_create_autocmd('TextYankPost', { callback = yank_hl, })
api.nvim_create_autocmd('TextPutPost', { callback = yank_hl, })
-- Don't auto-comment on a new line
api.nvim_create_autocmd('FileType', { callback = function() opt.formatoptions:remove { 'r', 'o' } end, })

o.clipboard       = 'unnamedplus'
o.number          = true
o.cursorline      = true

local indent_size = 2
o.tabstop         = indent_size
o.shiftwidth      = indent_size
o.expandtab       = false


local mouse   = 'cnv'
o.mouse       = mouse
o.autoindent  = true
o.smartindent = true
o.showmatch   = true
o.visualbell  = true
o.showmode    = true
o.wildmode    = { 'list:longest', }
o.scrolloff   = 1
opt.wildignore:append { '*/node_modules/*', '*/.git/*', '*/tmp/*', '*.swp', '*/.angular/*', }
o.sidescrolloff = 5
o.splitright    = true
o.splitbelow    = true
o.listchars     = { tab = '»-', extends = '›', precedes = '‹', nbsp = '·', trail = '·', }
o.winblend      = 0
o.pumblend      = 5
opt.diffopt:append { 'iwhiteall', }
o.linebreak      = true

o.confirm        = true
o.backup         = false
o.hidden         = true
o.history        = 1000
o.termguicolors  = true
local signcolumn = 'auto:1-3'
o.signcolumn     = signcolumn
o.updatetime     = 1000
o.winborder      = 'rounded'
o.switchbuf      = 'usetab'

-- Searching
o.hlsearch       = true
o.ignorecase     = true
o.smartcase      = true

o.foldmethod     = 'indent'
o.foldlevelstart = 10
map('n', 'zM', function()
	local count = vim.v.count
	o.foldlevel = (count ~= 0 and count or 2)
end)


g.loaded_python3_provider    = false
g.loaded_ruby_provider       = false
g.loaded_node_provider       = false
g.loaded_perl_provider       = false

-- Syntax hl/colors
o.syntax                     = 'on'

local lsp_success, lsp_error = pcall(function()
	require 'lsp'
	require 'format'
end)
if not lsp_success then
	vim.print('Error setting up LSPs')
	vim.print(lsp_error)
end

g.user_emmet_install_global = 0
g.user_emmet_leader_key = '<C-t>'
api.nvim_create_autocmd('FileType', { pattern = { 'html*', 'css', 'cshtml', 'razor', }, command = 'EmmetInstall' })

-- Persistent Undo/Redo
if vim.fn.has 'persistent_undo' == 1 then
	local basepath = vim.fn.expand('$XDG_DATA_HOME')
	if basepath == '$XDG_DATA_HOME' then basepath = '~/.local/share' end

	local target_path = Util.create_expand_path(basepath .. '/nvim/nvim-persisted-undo/')
	o.undodir = target_path
	o.undofile = true
end

---- General Mappings ----
map('n', 'ZZ', '<NOP>')
map('n', '<C-t>c', ':tabclose<CR>', { desc = 'Close tab' })
map('n', '<C-t>n', ':tabnew<CR>', { desc = 'New tab' })

map('n', '<leader>zc', ':%foldc!<CR>', { desc = 'Close all folds' })
map('x', '<leader>zc', ":'<,'>foldc!<CR>", { desc = 'Close all folds' })
map('n', '<leader>zC', ':%foldo<CR>', { desc = 'Open all folds' })
map('n', '<BS>', '<C-^>', { desc = 'Last buffer' })
map('n', '<C-w>,', function() vim.api.nvim_win_resize(0, -1, vim.fn.line('$') + vim.o.scrolloff) end,
	{ desc = 'Size win to content+↲' })

vim.keymap.set('n', '<C-w><leader>p', function()
	local start_line = vim.fn.line("'{") + 1
	local end_line = vim.fn.line("'}")

	local scrolloff = vim.o.scrolloff
	local line_count = math.max(1, end_line - start_line + scrolloff * 2)

	vim.api.nvim_win_resize(0, -1, line_count)
	local top_line = start_line - scrolloff
	vim.fn.winrestview({ topline = math.max(1, top_line) })
end, { desc = 'Resize win to ¶+scrolloff; center on ¶' })

-- Insert a UUID at cursor
map('n', '<leader>gu', "a<C-r>=trim(system('uuidgen'))<CR><ESC>")
map('i', '<C-g>u', "<C-r>=trim(system('uuidgen'))<CR>")

-- Toggle mappings
map('n', '<leader>tw', ':set wrap!<CR>', { desc = 'Toggle wrap' })
map('n', '<leader>tm', function() vim.opt_local.mouse = vim.tbl_isempty(vim.opt_local.mouse:get()) and mouse or '' end,
	{ desc = 'Toggle mouse' })
map('n', '<leader>tn',
	function()
		vim.cmd 'set number!'
		vim.cmd 'IBLToggle'
		vim.diagnostic.enable(not vim.diagnostic.is_enabled())
		vim.o.signcolumn = vim.o.signcolumn == signcolumn and 'no' or signcolumn
	end,
	{ desc = 'Toggle line numbers' })

vim.api.nvim_create_user_command('Hitest',
	'execute "ReactiveStop" | so $VIMRUNTIME/syntax/hitest.vim',
	{ desc = 'Open up the pretty hilight display, disable Reactive to prevent slowdown.' }
)

map('n', '<M-i>', 'hi<Space>')
-- Stolen from primeagen
-- Keep cursor in same position after line join
map('n', 'J', function() return 'mz' .. vim.v.count1 .. 'J`zdmz' end, { expr = true })
-- Center window at cursor on search
map('n', 'n', 'nzzzv')
map('n', 'N', 'Nzzzv')

map('n', '<leader>p', 'p`[', { desc = 'paste keep cursor', })
map('n', '<leader>P', 'P`[', { desc = 'Paste keep curosr', })
map('n', { '<M-p>', '<leader><M-p>' }, 'A<CR><CR><Esc>kpa<Esc>', { desc = 'Paste paragraph', })

---@param value string
---@param key string|nil
local map_quick_postfix = function(value, key)
	if not key then
		key = value
	end

	map('n', '<C-' .. key .. '>', 'mz<ESC>A' .. value .. '<ESC>`z')
	map('i', '<C-' .. key .. '>', '<ESC>mz<ESC>A' .. value .. '<ESC>`za')
end
map_quick_postfix(',')
map_quick_postfix(';')

---@param value string
---@param key string|nil
local map_quick_prefix = function(value, key, mod)
	if not mod then mod = '<C-M-' end
	if not key then key = value end

	local move_str = vim.iter(vim.split(value, '')):map(function() return 'l' end):join('')
	map('n', mod .. key .. '>', 'mz<ESC>^i' .. value .. '<ESC>`z' .. move_str)
	map('i', mod .. key .. '>', '<ESC>mz<ESC>^i' .. value .. '<ESC>`za' .. move_str)
end
map_quick_prefix('await ', 'a')
map_quick_prefix('return ', 'r')
map_quick_prefix('export ', 'e')
map_quick_prefix('const ', 'c')
map_quick_prefix('let ', 'l')

-- Paste with prefix
-- map('n', '<M-p>', function()
-- 	local char = vim.fn.input('Separator: ')
-- 	if char:len() ~= 0 then
-- 		vim.cmd('norm a' .. char .. ' ')
-- 		vim.cmd('norm p')
-- 	end
-- end)

---- Plugin Settings ----
-- Highlighted yank
g.highlightedyank_highlight_duration = 500

-- Neovim plugins
local extra_parsing = {
	tailwind = true,
	sass = { enable = true, parsers = { "css" }, },
}
require 'colorizer'.setup {
	user_default_options = {
		RGB = true,
		RRGGBB = true,
		names = true,
		RRGGBBAA = true,
		AARRGGBB = true,
		rgb_fn = true,
		hsl_fn = true,
		css = true,
		css_fn = true,
		mode = 'background',
	},
	filetypes = {
		'*',
		cmp_docs = { always_update = true, },
		scss = extra_parsing,
		css = extra_parsing,
		typescript = extra_parsing,
		javascript = extra_parsing,
		html = extra_parsing,
		'!markdown',
	},
	buftypes = {
		'!nofile',
	},
}

require 'barbar'.setup {
	exclude_ft = { 'neo-tree' },
	focus_on_close = 'previous',
	icons = {
		buffer_number = true,
	},
	sidebar_filetypes = {
		['neo-tree'] = true,
	},
}
map('n', '<M-b>', ':BufferPick<CR>', { desc = 'Buffer pick' })
map('n', '<C-M-b>', ':BufferPickDelete<CR>', { desc = 'Buffer pick delete' })

require 'nvim-surround'.setup { move_cursor = false }

local autopairs = require 'nvim-autopairs'
autopairs.setup {
	disable_filetype = { 'TelescopePrompt', 'guihua', 'guihua_rust', 'clap_input', },
	check_ts = true,
	enable_check_bracket_line = true,
	fast_wrap = {
		map = '<M-w>'
	},
	enable_moveright = true,
}
local Rule = require 'nvim-autopairs.rule'
local cond = require 'nvim-autopairs.conds'
autopairs.add_rules {
	Rule('<', '>')
			:with_pair(cond.not_filetypes({ 'cs', }))
			:with_pair(cond.before_regex('%a+'))
			:with_move(cond.after_text('>')),
	Rule('|', '|', 'ruby')
			:with_move(cond.after_text('|')),
	Rule('#if', ' #endif', 'cs'),
}

require 'bigfile'.setup {
	pattern = { '*' },
	filesize = 1,
	features = {
		"indent_blankline",
		"lsp",
		"treesitter",
		"syntax",
		"matchparen",
		"vimopts",
		"filetype",
		{ name = 'reactive',
			opts = { defer = false },
			disable = function() vim.cmd 'ReactiveStop' end,
		},
		{ name = 'wrap',
			opts = { defer = false },
			disable = function() vim.opt_local.wrap = false end,
		},
		{ name = 'rainbow',
			opts = { defer = false },
			disable = function(bufnr) require 'rainbow-delimiters'.disable(bufnr) end,
		},
		{ name = 'mini.cursorword',
			opts = { defer = false },
			disable = function(bufnr) vim.b[bufnr].minicursorword_disable = true end,
		},
	}
}

require 'reactive'.setup { builtin = {
	cursorline = true,
	cursor = true,
	modemsg = true
} }

require 'which-key'.setup {
	delay = function(ctx) return ctx.plugin and 0 or 400 end,
}

require 'marks'.setup {
	default_mappings = true,
	builtin_marks = { '.', '<', '>', '^' },
	excluded_filetypes = {
		'fugitive',
		'neo-tree',
		'neo-tree-popup',
		'man',
		'guihua',
	},
	excluded_buftypes = {
		'nofile',
		'prompt',
		'terminal',
	},
}

require 'qfc'.setup { enabled = true, timeout = 1000, }

require 'visual-whitespace'.setup { highlight = { link = 'VisualNonText', default = true }, }

require 'csvview'.setup()

require 'bufresize'.setup()

vim.opt.sessionoptions = {
	'buffers',
	'folds',
	'tabpages',
	'globals',
}
require 'scope'.setup {}
