-- mautopairs.nvim — lightweight auto-pair plugin for Neovim
local M = {}

local default_pairs = {
  ["("] = ")",
  ["["] = "]",
  ["{"] = "}",
  ['"'] = '"',
  ["'"] = "'",
}

local PAIRS = {}

-- Оптимизированный подсчет символов на чистом Lua
local function count(s, ch)
    -- vim.pesc экранирует спецсимволы regex, если ch вдруг окажется ими
    local _, n = s:gsub(vim.pesc(ch), "")
    return n
end

-- Основная логика вставки
local function handle_pair(open_ch)
  local close_ch = PAIRS[open_ch]
  if not close_ch then return open_ch end

	local col =	vim.api.nvim_win_get_cursor(0)[2]
  local line = vim.api.nvim_get_current_line()
  local left, right = line:sub(1, col), line:sub(col + 1)

	-- count char - количество открывающих и закрывающий скобок
	local wol, wor = count(left, open_ch), count(right, open_ch)
	if open_ch == close_ch then
		-- не четное количество кавычек с любой стороны
		if wol % 2 ~= 0 or wor % 2 ~= 0 then
			return open_ch
		end
	end

  if wol - count(left, close_ch) == 0 and count(right, close_ch) - wor == 0 then
		-- оборачиваем слово только для двойныых кавычек
    if vim.fn.matchstr(right, '^\\k*') ~= '' then
			return open_ch
		end
    return open_ch .. close_ch .. "<C-G>U<Left>"
  end

  return open_ch
end

function M.setup(options)
  options = options or {}

  -- Явный парсинг опций: ожидаем { pairs = {...}, ... }
  local user_pairs = options.pairs
  if not user_pairs then
    -- поддержка плоского формата (backward-compat): { ["("] = ")", ... }
    user_pairs = {}
    for k, v in pairs(options) do
      -- if type(k) == "string" and #k == 1 and type(v) == "string" and #v == 1 then
      if type(k) == "string" and type(v) == "string" then
        user_pairs[k] = v
      end
    end
  end

  PAIRS = vim.tbl_extend("force", default_pairs, user_pairs)

  for open_ch in pairs(PAIRS) do
    vim.keymap.set("i", open_ch, function()
      return handle_pair(open_ch)
    end, { expr = true, desc = "Auto pair: " .. open_ch })
  end

end

return M
