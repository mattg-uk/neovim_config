
local is_windows = vim.fn.has("win32") == 1

local cmd

if is_windows then
    cmd = {
        "C:\\msys64\\ucrt64\\bin\\clangd.exe",
        "--query-driver=C:\\msys64\\ucrt64\\bin\\*.exe,C:\\msys64\\mingw32\\bin\\*.exe"
    }
else
    cmd = {
        "clangd",
        "--query-driver=/usr/bin/*,/bin/*"
    }
end

return {
    cmd = cmd
}
