-- ------------------------------------------------------------------------------------------------
-- System

-- Neovim lua uses lua v5.1
local unpack = table.unpack or unpack

-- Resolve 'home'
local windows = vim.fn.has("win32") == 1
local home = windows and os.getenv('USERPROFILE') or os.getenv('HOME')

-- ------------------------------------------------------------------------------------------------
-- Find the root of the project the containing the .nvim folder and launchfile

local targetFolder = '/.nvim/'
local launchfile = 'launch.json'

-- The root of the project is whichever folder has the .nvim folder in it
local function findroot()
    local searchpath = vim.fn.getcwd()
    repeat
        if (vim.fn.isdirectory(searchpath .. targetFolder) == 1) then
            return searchpath
        end
        searchpath = vim.fs.normalize(searchpath .. '/..')
    until (searchpath == home or searchpath == '/')
    return nil
end

-- Returns either the root and the launch.json path, or nil
local function findfile()
    local rootpath = findroot()
    if (rootpath) then
        local launchpath = rootpath .. targetFolder .. launchfile
        if vim.uv.fs_stat(launchpath) then
            return rootpath, launchpath
        else
            error("launch.json file not present at " .. launchpath)
        end
    else
        print(".nvim folder not found")
    end
    return nil
end

-- ------------------------------------------------------------------------------------------------
-- Job management

local jobs = {}

local function startjob(job)
    -- If there is no name or command supplied, do nothing
    if (not job["name"] or not job["command"]) then
        return nil
    end

    -- Start the job
    local description = job["name"] .. " (" .. job["command"] .. ")"
    local jobid = vim.fn.jobstart({ job["command"], unpack(job["arguments"] or {}) }, {
        on_exit = function(exited_jobid, code)
            jobs[exited_jobid] = nil
            if code ~= 0 and code ~= 143 then
                vim.schedule(function()
                    print(description .. " process exited with unexpected code " .. code)
                end)
            end
        end
    })
    -- Check it actually started
    if (jobid) <= 0 then
        jobs[jobid] = nil
        vim.notify("Job " .. description .. " failed to start!", vim.log.levels.ERROR)
    else
        jobs[jobid] = true
        vim.notify("Job " .. description .. " started.", vim.log.levels.INFO)
    end

    -- If a wait timeout was specified, then wait: otherwise the task is asynchronous
    local timeout = job["timeout_ms"]
    if (jobs[jobid] and timeout) then
        local finished = vim.wait(timeout, function() return (jobs[jobid] == nil) end, 500)
        if not finished then
            vim.notify("Job " .. description .. " timed out after " .. timeout .. "ms", vim.log.levels.ERROR)
        end
    end
    return jobid
end

local function terminatejobs()
    for jobid, _ in pairs(jobs) do
        vim.fn.jobstop(jobid)
        jobs[jobid] = nil
    end
end

-- ------------------------------------------------------------------------------------------------
-- Launch file reader

local function launchfromjson()
    local rootpath, launchjson = findfile()
    terminatejobs()

    if (launchjson) then
        local contents = vim.fn.readblob(launchjson)
        -- 'null' values will not appear in the data table
        local ok, data = pcall(vim.json.decode, contents, { luanil = { object = true }, skip_comments = true })
        if (ok and type(data) == "table" and data["program"]) then
            for _, job in ipairs(data["launchjobs"] or {}) do
                startjob(job)
            end
            return rootpath .. "/" .. data["program"]
        else
            vim.notify("File " .. launchjson .. " is malformed!", vim.log.levels.ERROR)
        end
    end
    return nil
end

-- ------------------------------------------------------------------------------------------------
-- Module API

local M = {}

M.launchfromjson = launchfromjson
M.terminate = terminatejobs

return M
