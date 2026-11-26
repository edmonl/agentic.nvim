--- @diagnostic disable: invisible
local assert = require("tests.helpers.assert")
local EnvironmentInfo = require("agentic.utils.environment_info")

describe("agentic.utils.EnvironmentInfo", function()
    describe("_server_address", function()
        it("returns the address when a server is running", function()
            assert.equal(
                "/tmp/nvim.sock",
                EnvironmentInfo._server_address("/tmp/nvim.sock")
            )
        end)

        it("says so when there is no server", function()
            assert.equal(
                "no server is running",
                EnvironmentInfo._server_address("")
            )
        end)
    end)

    describe("_shell", function()
        it("returns the shell path", function()
            assert.equal("/bin/zsh", EnvironmentInfo._shell("/bin/zsh"))
        end)

        it("says so when the shell is unknown", function()
            assert.equal("unknown", EnvironmentInfo._shell(nil))
        end)

        it("treats an empty shell as unknown", function()
            assert.equal("unknown", EnvironmentInfo._shell(""))
        end)
    end)

    describe("_working_directory", function()
        local dir

        before_each(function()
            dir = vim.fn.tempname()
            vim.fn.mkdir(dir, "p")
        end)

        after_each(function()
            vim.fn.delete(dir, "rf")
        end)

        it("returns the path alone outside a Git repository", function()
            assert.equal(dir, EnvironmentInfo._working_directory(dir))
        end)

        it("flags a directory that holds .git", function()
            vim.fn.mkdir(dir .. "/.git")

            assert.equal(
                dir .. " (in a Git repository)",
                EnvironmentInfo._working_directory(dir)
            )
        end)

        it("flags a subdirectory of a Git repository", function()
            vim.fn.mkdir(dir .. "/.git")
            vim.fn.mkdir(dir .. "/sub")

            assert.equal(
                dir .. "/sub (in a Git repository)",
                EnvironmentInfo._working_directory(dir .. "/sub")
            )
        end)
    end)

    describe("get_system_info", function()
        it("returns the full environment block", function()
            local uname = vim.uv.os_uname()
            local expected = string.format(
                [[
<environment_info>
- Platform: %s-%s-%s
- Shell: %s
- Neovim version: %s
- Neovim server address: %s
- Current date: %s
- Initial working directory: %s
</environment_info>]],
                uname.sysname,
                uname.release,
                uname.machine,
                EnvironmentInfo._shell(os.getenv("SHELL")),
                tostring(vim.version()),
                EnvironmentInfo._server_address(vim.v.servername),
                os.date("%Y-%m-%d"),
                EnvironmentInfo._working_directory(vim.uv.cwd())
            )

            assert.equal(expected, EnvironmentInfo.get_system_info())
        end)
    end)
end)
