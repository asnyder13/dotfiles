local map = require 'util'.map_keys_table

-- snippets to create keymaps, for your convenience
map('n', '<leader>ri', function() require('rulebook').ignoreRule() end, { desc = '[i]gnore rule', })
map('n', '<leader>rl', function() require('rulebook').lookupRule() end, { desc = '[l]ookup Rule', })
map('n', '<leader>ry', function() require('rulebook').yankDiagnosticCode() end, { desc = '[y]ank Diagnostic Code', })
map(
	{ 'n', 'x' },
	'<leader>rf',
	function() require('rulebook').suppressFormatter() end,
	{ desc = 'Suppress [f]ormatter', }
)

vim.api.nvim_create_autocmd('FileType', {
	pattern = { 'typescript', 'javascript' },
	group = vim.api.nvim_create_augroup('rulebook.prettify-ts-error', { clear = true }),
	callback = function(ctx)
		map(
			'n',
			'<leader>rp',
			function() require('rulebook').prettifyError() end,
			{ buffer = ctx.buf, desc = '[p]rettify Error', }
		)
	end,
})

vim.diagnostic.config {
	virtual_text = {
		suffix = function(diag) return require('rulebook').hasDocs(diag) and '  ' or '' end,
	},
}
