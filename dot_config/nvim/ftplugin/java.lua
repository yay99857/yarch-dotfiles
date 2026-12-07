-- ============================================================================
-- ftplugin/java.lua — Eclipse JDTLS via nvim-jdtls (Gradle / Minecraft ready)
-- Auto-discovers JDK 21+ and project runtimes from JAVA_HOME, /usr/lib/jvm,
-- mise, and ~/.gradle/jdks, with isolated workspace caches per project.
-- ============================================================================

vim.opt_local.shiftwidth = 4
vim.opt_local.tabstop = 4
vim.opt_local.softtabstop = 4

local ok, jdtls = pcall(require, "jdtls")
if not ok then
  return
end

local mason_jdtls = vim.fn.stdpath("data") .. "/mason/packages/jdtls"
local jdtls_bin = vim.fn.stdpath("data") .. "/mason/bin/jdtls"
if vim.fn.executable(jdtls_bin) ~= 1 then
  if not vim.g._jdtls_missing_warned then
    vim.g._jdtls_missing_warned = true
    vim.notify("jdtls not installed yet — run :MasonInstall jdtls", vim.log.levels.WARN)
  end
  return
end

-- Discover installed JDKs (JAVA_HOME, ~/.gradle/jdks, /usr/lib/jvm, mise)
local function discover_jdks()
  local found = {}
  local seen = {}

  local function add_dir(dir)
    if not dir or dir == "" or seen[dir] then
      return
    end
    local java_bin = dir .. "/bin/java"
    if vim.fn.executable(java_bin) ~= 1 then
      return
    end
    seen[dir] = true
    local major = tonumber(dir:match("[%-_/]?(%d%d)[%.%-_]"))
    if not major then
      local out = vim.fn.system({ java_bin, "-version" })
      major = tonumber(out:match('version "(%d+)'))
    end
    if major then
      table.insert(found, { major = major, path = dir })
    end
  end

  if vim.env.JAVA_HOME then
    add_dir(vim.env.JAVA_HOME)
  end

  local roots = {
    vim.fn.expand("~/.gradle/jdks"),
    "/usr/lib/jvm",
    vim.fn.expand("~/.local/share/mise/installs/java"),
  }
  for _, root in ipairs(roots) do
    if vim.fn.isdirectory(root) == 1 then
      for _, entry in ipairs(vim.fn.globpath(root, "*", false, true)) do
        if vim.fn.isdirectory(entry) == 1 then
          add_dir(entry)
        end
      end
    end
  end

  return found
end

local jdks = discover_jdks()

-- Pick JDK 21 first (ideal for JDTLS), then highest >= 21, then whatever is available
local server_jdk = nil
for _, j in ipairs(jdks) do
  if j.major == 21 then
    server_jdk = j.path
    break
  end
end
if not server_jdk then
  table.sort(jdks, function(a, b) return a.major > b.major end)
  if jdks[1] and jdks[1].major >= 21 then
    server_jdk = jdks[1].path
  elseif jdks[1] then
    server_jdk = jdks[1].path
  end
end

local runtimes = {}
local runtime_seen = {}
for _, j in ipairs(jdks) do
  local name = "JavaSE-" .. tostring(j.major)
  if not runtime_seen[name] then
    runtime_seen[name] = true
    table.insert(runtimes, { name = name, path = j.path })
  end
end

local root_dir = vim.fs.root(0, {
  "gradlew",
  "settings.gradle",
  "settings.gradle.kts",
  "build.gradle",
  "build.gradle.kts",
  "pom.xml",
  ".git",
}) or vim.fn.getcwd()

local project_name = vim.fn.fnamemodify(root_dir, ":t")
local workspace_dir = vim.fn.expand("~/.cache/jdtls/workspace/") .. project_name
vim.fn.mkdir(workspace_dir, "p")

local cmd = {
  jdtls_bin,
  "--jvm-arg=-Xmx2g",
  "-data",
  workspace_dir,
}
if server_jdk then
  table.insert(cmd, 2, "--java-executable=" .. server_jdk .. "/bin/java")
end

-- Check for lombok jar inside Mason jdtls if present
local lombok = mason_jdtls .. "/lombok.jar"
if vim.fn.filereadable(lombok) == 1 then
  table.insert(cmd, 2, "--jvm-arg=-javaagent:" .. lombok)
end

local config = {
  cmd = cmd,
  root_dir = root_dir,
  settings = {
    java = {
      eclipse = { downloadSources = true },
      maven = { downloadSources = true },
      import = {
        gradle = { enabled = true },
        maven = { enabled = true },
      },
      configuration = {
        updateBuildConfiguration = "interactive",
        runtimes = runtimes,
      },
      implementationsCodeLens = { enabled = true },
      referencesCodeLens = { enabled = true },
      inlayHints = {
        parameterNames = { enabled = "literals" },
      },
      signatureHelp = { enabled = true },
      completion = {
        favoriteStaticMembers = {
          "org.junit.jupiter.api.Assertions.*",
          "java.util.Objects.requireNonNull",
          "java.util.Objects.requireNonNullElse",
        },
      },
      sources = {
        organizeImports = {
          starThreshold = 9999,
          staticStarThreshold = 9999,
        },
      },
    },
  },
  init_options = {
    bundles = {},
  },
  on_attach = function(_, bufnr)
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
    end
    map("n", "<leader>co", jdtls.organize_imports, "Java: Organize imports")
    map("n", "<leader>cv", jdtls.extract_variable, "Java: Extract variable")
    map("v", "<leader>cv", function() jdtls.extract_variable(true) end, "Java: Extract variable")
    map("n", "<leader>cc", jdtls.extract_constant, "Java: Extract constant")
    map("v", "<leader>cc", function() jdtls.extract_constant(true) end, "Java: Extract constant")
    map("v", "<leader>cm", function() jdtls.extract_method(true) end, "Java: Extract method")
  end,
}

jdtls.start_or_attach(config)
