local ok, treesitter = pcall(require, "nvim-treesitter")
if not ok then
    return
end

treesitter.setup {
    ensure_installed = "all",
    sync_install = false,
    ignore_install = { "" }, -- List of parsers to ignore installing
    autopairs = {
        enable = true,
    },
    highlight = {
        enable = true,    -- false will disable the whole extension
        disable = { "" }, -- list of language that will be disabled
        additional_vim_regex_highlighting = true,

    },
    indent = { enable = true, disable = { "yaml" } },
    ts_context_commentstring = {
        enable = false,
        enable_autocmd = false,
    },
}
