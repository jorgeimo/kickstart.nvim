-- ~/.config/nvim/lua/config/maven.lua
local M = {}

local server = { job = nil, buf = nil } -- long-running wildfly:dev / wildfly:run

local function project_root()
  return vim.fs.root(0, "pom.xml") or vim.uv.cwd()
end

local function mvn_exe(dir)
  return vim.uv.fs_stat(dir .. "/mvnw") and "./mvnw" or "mvn"
end

-- Run a command in a terminal split at the bottom
local function term(cmd, dir)
  vim.cmd("botright 15split")
  vim.cmd("enew")
  local job = vim.fn.jobstart(cmd, { term = true, cwd = dir })
  vim.cmd("startinsert")
  return job, vim.api.nvim_get_current_buf()
end

local function mvn(args)
  local dir = project_root()
  if not vim.uv.fs_stat(dir .. "/pom.xml") then
    return vim.notify("No pom.xml found", vim.log.levels.ERROR)
  end
  term(mvn_exe(dir) .. " " .. args, dir)
end

-- Long-running server: reuse the same terminal if it is still alive
local function start_server(args)
  local dir = project_root()
  if server.job and server.buf and vim.api.nvim_buf_is_valid(server.buf) then
    local win = vim.fn.bufwinid(server.buf)
    if win == -1 then
      vim.cmd("botright 15split")
      vim.api.nvim_win_set_buf(0, server.buf)
    else
      vim.api.nvim_set_current_win(win)
    end
    return vim.notify("Server terminal already running. Use :WfStop first to restart.")
  end
  server.job, server.buf = term(mvn_exe(dir) .. " " .. args, dir)
end

local function stop_server()
  if server.job then
    vim.fn.chansend(server.job, "\3") -- same as pressing Ctrl-C in the terminal
    server.job = nil
  else
    vim.notify("No server terminal running")
  end
end

-- Simple one-shot commands: name -> maven arguments
local simple = {
  MvnClean         = "clean",
  MvnCompile       = "compile",
  MvnTest          = "test",
  MvnPackage       = "package",
  MvnCleanPackage  = "clean package",
  MvnPackageSkip   = "package -DskipTests",
  MvnVerify        = "verify",
  MvnInstall       = "install",
  MvnOffline       = "-o package",
  MvnDepTree       = "dependency:tree",
  MvnPluginUpdates = "versions:display-plugin-updates",
  MvnDepUpdates    = "versions:display-dependency-updates",
  MvnEffectivePom  = "help:effective-pom",
  WfProvision      = "wildfly:provision",
  WfStart          = "wildfly:start",
  WfShutdown       = "wildfly:shutdown",
  WfDeploy         = "package wildfly:deploy",
  WfRedeploy       = "package wildfly:redeploy",
  WfUndeploy       = "wildfly:undeploy",
}
for name, args in pairs(simple) do
  vim.api.nvim_create_user_command(name, function() mvn(args) end, {})
end

-- :Mvn <any args>   e.g. :Mvn clean package -DskipTests
vim.api.nvim_create_user_command("Mvn", function(o) mvn(o.args) end, { nargs = "+" })

-- Test the class in the current buffer (e.g. HelloServletTest.java)
vim.api.nvim_create_user_command("MvnTestClass", function()
  mvn("test -Dtest=" .. vim.fn.expand("%:t:r"))
end, {})

-- Long-running server commands
vim.api.nvim_create_user_command("WfDev",  function() start_server("wildfly:dev") end, {})
vim.api.nvim_create_user_command("WfRun",  function() start_server("package wildfly:run") end, {})
vim.api.nvim_create_user_command("WfStop", stop_server, {})

-- Tail the server log
vim.api.nvim_create_user_command("WfLog", function()
  local dir = project_root()
  term("tail -f target/server/standalone/log/server.log", dir)
end, {})

-- Keymaps
local map = function(lhs, cmd, desc)
  vim.keymap.set("n", lhs, "<cmd>" .. cmd .. "<cr>", { desc = desc })
end
map("<leader>mc", "MvnClean",        "Maven clean")
map("<leader>mC", "MvnCleanPackage", "Maven clean package")
map("<leader>mo", "MvnCompile",      "Maven compile")
map("<leader>mt", "MvnTest",         "Maven test")
map("<leader>mT", "MvnTestClass",    "Maven test current class")
map("<leader>mp", "MvnPackage",      "Maven package")
map("<leader>ms", "MvnPackageSkip",  "Maven package (skip tests)")
map("<leader>mv", "MvnVerify",       "Maven verify")
map("<leader>md", "MvnDepTree",      "Maven dependency tree")
map("<leader>wd", "WfDev",           "WildFly dev")
map("<leader>wr", "WfRun",           "WildFly run")
map("<leader>wx", "WfStop",          "WildFly stop dev/run")
map("<leader>wp", "WfDeploy",        "WildFly deploy")
map("<leader>wR", "WfRedeploy",      "WildFly redeploy")
map("<leader>wu", "WfUndeploy",      "WildFly undeploy")
map("<leader>wl", "WfLog",           "WildFly server log")

-- Easier way out of terminal mode
vim.api.nvim_create_autocmd("TermOpen", {
  callback = function()
    vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]], { buffer = true })
  end,
})

return M
