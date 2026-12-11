-- See available LSPs from nvim-lspconfig: `:help lspconfig-all`
local servers = {
	bashls = {},
	vtsls = {},
	tinymist = {
		settings = {
			formatterMode = "typstyle",
			-- Export even unsaved edits; Zathura automatically reloads the PDF.
			exportPdf = "onType",
			semanticTokens = "disable",
		},
	},
	lua_ls = {
		-- For Neovim config files
		on_init = function(client)
			if client.workspace_folders then
				local path = client.workspace_folders[1].name

				if
					path ~= vim.fn.stdpath("config")
					and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
				then
					return
				end
			end

			client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
				runtime = { version = "LuaJIT", path = { "lua/?.lua", "lua/?/init.lua" } },
				workspace = {
					checkThirdParty = false,
					library = vim.tbl_extend(
						"force",
						vim.api.nvim_get_runtime_file("", true),
						{ "${3rd}/luv/library" }
					),
				},
			})
		end,
		settings = { Lua = {} },
	},
}

for name, server in pairs(servers) do
	vim.lsp.config(name, server)
	vim.lsp.enable(name)
end

-- Tinymist writes the PDF next to the .typ source file.
vim.api.nvim_create_user_command("OpenPdf", function()
	local filepath = vim.api.nvim_buf_get_name(0)
	if not filepath:match("%.typ$") then
		vim.notify("OpenPdf requires a Typst (.typ) buffer", vim.log.levels.WARN)
		return
	end
	if vim.fn.executable("zathura") ~= 1 then
		vim.notify("zathura is not installed", vim.log.levels.ERROR)
		return
	end
	local pdf_path = filepath:gsub("%.typ$", ".pdf")
	local function open_pdf()
		if vim.fn.filereadable(pdf_path) ~= 1 then
			vim.notify("PDF not generated; check Tinymist diagnostics", vim.log.levels.WARN)
			return
		end
		-- Argument list keeps paths with spaces safe; leave the viewer open on exit.
		if vim.fn.jobstart({ "zathura", pdf_path }, { detach = true }) <= 0 then
			vim.notify("Failed to start Zathura", vim.log.levels.ERROR)
		end
	end
	if vim.fn.filereadable(pdf_path) == 1 then
		open_pdf()
		return
	end
	local bufnr = vim.api.nvim_get_current_buf()
	local client = vim.lsp.get_clients({ name = "tinymist", bufnr = bufnr })[1]
	if not client then
		vim.notify("Tinymist is not attached yet; try again after it starts", vim.log.levels.WARN)
		return
	end
	-- onType exports after edits, so explicitly export a newly opened file once.
	client:exec_cmd({
		title = "Export PDF",
		command = "tinymist.exportPdf",
		arguments = { filepath },
	}, { bufnr = bufnr }, function(err)
		if err then
			vim.notify(err.message, vim.log.levels.ERROR)
			return
		end
		open_pdf()
	end)
end, { desc = "Open the current Typst PDF in Zathura" })

vim.api.nvim_create_autocmd("FileType", {
	pattern = "typst",
	group = vim.api.nvim_create_augroup("typst-preview", { clear = true }),
	callback = function(event)
		vim.keymap.set("n", "<leader>tv", "<cmd>OpenPdf<CR>", { buffer = event.buf, desc = "Typst: View PDF" })
	end,
})

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
	callback = function(event)
		local client = vim.lsp.get_client_by_id(event.data.client_id)
		local map = function(keys, func, desc, mode)
			mode = mode or "n"
			vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
		end

		-- Find references for the word under your cursor
		map("grr", function() Snacks.picker.lsp_references() end, "[G]oto [R]eferences")

		-- Jump to the implementation of the word under your cursor
		map("gri", function() Snacks.picker.lsp_implementations() end, "[G]oto [I]mplementation")

		-- Fuzzy find all the symbols in your current document
		map("gO", function() Snacks.picker.lsp_symbols() end, "Open LSP document symbols")

		-- Fuzzy find all the symbols in your current workspace
		map("gW", function() Snacks.picker.lsp_workspace_symbols() end, "Open LSP Workspace Symbols")

		-- Jump to the type of word under your cursor
		map("grt", function() Snacks.picker.lsp_type_definitions() end, "[G]oto [T]ype Definitions")

		-- Rename the variable under your cursor
		map("grn", vim.lsp.buf.rename, "[R]e[n]ame")

		-- Execute a code action
		map("gra", vim.lsp.buf.code_action, "[G]oto Code [A]ction", { "n", "x" })

		-- Go to Declaration
		map("grD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")

		-- Toggle inlay hints if the language server supports them
		if client and client:supports_method("textDocument/inlayHint", event.buf) then
			map(
				"<leader>th",
				function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf })) end,
				"[T]oggle Inlay [H]ints"
			)
		end
	end,
})
