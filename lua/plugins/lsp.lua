-- lua_ls
vim.lsp.config['lua_ls'] = {
    cmd = {'lua-language-server'},
    filetypes = {'lua'},
    root_markers = {
	'.luarc.json',
	'.luarc.jsonc',
	'.luacheckrc',
	'.stylua.toml',
	'stylua.toml',
	'selene.toml',
	'selene.yml',
    },
    settings = {
	Lua = {
	    runtime = {
		version = "LuaJIT",
	    },
	    diagnostics = {
		globals = {"vim"},
		disable = {
		    "missing-fields",
		    "missing-parameter",
		    "undefined-field",
		},
	    },
	    hint = {
		enable = true,
		paramType = true,
		paramName = "All",
	    },
	    workspace = {
		library = {
		    vim.env.VIMRUNTIME,
		},
		checkThirdParty = false
	    },
	},
    },
}

-- rust
vim.lsp.config['rust-analyzer'] = {
    cmd = {'rust-analyzer'},
    filetypes = {"rust"},
    root_markers = {
	"Cargo.toml",
	"Cargo.lock"
    },
    settings = {
	cargo = {
	    buildScripts = {enable = true}
	},
	proMacro = {
	    enable = true
	}
    }
}

vim.lsp.enable({'lua_ls', 'rust-analyzer'})
