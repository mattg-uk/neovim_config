local config_status_ok, neodev = pcall(require, "neodev")
if config_status_ok then
    neodev.setup({
        -- use defaults
    })
end


return {
    handlers = {
        ["textDocument/publishDiagnostics"] = function(err, result, ctx, config)
            if result and result.diagnostics then
                for _, diag in ipairs(result.diagnostics) do
                    if diag.code == "unused-function" then
                        -- 1. Strip the "Unnecessary" tag (no greying out)
                        if diag.tags then
                            diag.tags = vim.tbl_filter(function(tag)
                                return tag ~= 1
                            end, diag.tags)
                        end
                        -- 2. Collapse range to 0 width (no squiggly underline)
                        if diag.range and diag.range.start then
                            diag.range["end"] = {
                                line = diag.range.start.line,
                                character = diag.range.start.character,
                            }
                        end
                    end
                end
            end
            vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx, config)
        end,
    },
    -- This is nice and all, but it doesn't actually work for lua_ls
    capabilities = {
        textDocument = {
            publishDiagnostics = {
                tagSupport = {
                    valueSet = { 2 },
                },
            },
        },
    },
    settings = {
        Lua = {
            diagnostics = {
                globals = { "vim" },
            },
            workspace = {
                library = {
                    [vim.fn.expand("$VIMRUNTIME/lua")] = true,
                    [vim.fn.stdpath("config") .. "/lua"] = true,
                },
            },
        },
    },
}
