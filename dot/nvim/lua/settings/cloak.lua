-- cloak.nvim: mask secret values with virtual text.
-- .env files are always cloaked. With STREAM_MODE=1 (set by ghostty's stream
-- config, dot/ghostty/stream.off) more secret-bearing files are cloaked, and
-- leaving a buffer re-cloaks anything uncloaked with :CloakPreviewLine/:CloakToggle.
local stream = vim.env.STREAM_MODE == "1"

local env = { file_pattern = { ".env*", "Rocket.toml" }, cloak_pattern = "=.+" }
local patterns = { env }

if stream then
    -- case-insensitive Lua pattern for a word: "key" -> "[kK][eE][yY]"
    local function ci(word)
        return (word:gsub("%a", function(c)
            return "[" .. c:lower() .. c:upper() .. "]"
        end))
    end

    -- keep the key visible, cloak only the value: `api_token: ****`
    local keys = {}
    for _, word in ipairs({ "token", "secret", "passw", "api_key", "apikey", "private_key", "access_key", "auth" }) do
        table.insert(keys, "([^%s=:]*" .. ci(word) .. "[^%s=:]*%s*[=:]%s*).+")
    end

    env.file_pattern = { ".env*", "*.env", ".envrc", "Rocket.toml", "*.tfvars", ".npmrc", ".pypirc" }
    vim.list_extend(patterns, {
        { file_pattern = { ".netrc", "*.netrc" }, cloak_pattern = "(password%s+).+", replace = "%1" },
        {
            file_pattern = { "*.yaml", "*.yml", "*.json", "*.toml", "*.ini", "*.conf", "*.cfg", "*.properties", "config" },
            cloak_pattern = keys,
            replace = "%1",
        },
        { file_pattern = { "*.pem", "*.key", "id_rsa*", "id_ed25519*", "id_ecdsa*" }, cloak_pattern = ".+" },
    })
end

require("cloak").setup({
    enabled = true,
    cloak_character = "*",
    cloak_on_leave = stream,
    patterns = patterns,
})
