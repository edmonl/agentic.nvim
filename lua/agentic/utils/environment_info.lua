--- @class agentic.utils.EnvironmentInfo
local M = {}

--- @param servername string
--- @return string address The address, or a note when Neovim has no server
function M._server_address(servername)
    if servername == "" then
        return "no server is running"
    end
    return servername
end

--- @param shell string|nil
--- @return string shell The shell path, or "unknown" when `$SHELL` is unset
function M._shell(shell)
    if not shell or shell == "" then
        return "unknown"
    end
    return shell
end

--- @param cwd string
--- @return string description The path, flagged when inside a Git repository
function M._working_directory(cwd)
    if vim.fs.root(cwd, ".git") then
        return cwd .. " (in a Git repository)"
    end
    return cwd
end

function M.get_system_info()
    local os_name = vim.uv.os_uname().sysname
    local os_version = vim.uv.os_uname().release
    local os_machine = vim.uv.os_uname().machine
    local shell = M._shell(os.getenv("SHELL"))
    local neovim_version = tostring(vim.version())
    local today = os.date("%Y-%m-%d")

    local res = string.format(
        [[
- Platform: %s-%s-%s
- Shell: %s
- Neovim version: %s
- Neovim server address: %s
- Current date: %s]],
        os_name,
        os_version,
        os_machine,
        shell,
        neovim_version,
        M._server_address(vim.v.servername),
        today
    )

    local cwd = vim.uv.cwd()
    if cwd then
        res = res
            .. string.format(
                "\n- Initial working directory: %s",
                M._working_directory(cwd)
            )
    end

    res = "<environment_info>\n" .. res .. "\n</environment_info>"
    return res
end
return M
