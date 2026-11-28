-- Open rate, click rate and click-to-open rate per email campaign.
local M = {}

local function split(line)
  local out = {}
  for field in (line .. ","):gmatch("([^,]*),") do out[#out + 1] = field:match("^%s*(.-)%s*$") end
  return out
end

local function rate(a, b)
  if b == 0 then return 0 end
  return a / b
end

local function count(text)
  if text and text:match("^%d+$") then return tonumber(text) end
  return nil
end

-- text: CSV with columns campaign, delivered, opens, clicks. Rows for one campaign are added together.
function M.from_csv(text)
  local head, idx, order, by = nil, {}, {}, {}
  for raw in text:gmatch("[^\r\n]+") do
    if raw:match("%S") then
      local cells = split(raw)
      if not head then
        head = cells
        for i, h in ipairs(head) do idx[h] = i end
        for _, need in ipairs({ "campaign", "delivered", "opens", "clicks" }) do
          if not idx[need] then error("missing column: " .. need, 0) end
        end
      else
        local name = cells[idx.campaign]
        if not name or name == "" then error("row without a campaign name", 0) end
        local d, o, c = count(cells[idx.delivered]), count(cells[idx.opens]), count(cells[idx.clicks])
        if not (d and o and c) then error("counts must be whole numbers, zero or more (" .. name .. ")", 0) end
        if o > d then error("opens cannot exceed delivered (" .. name .. ")", 0) end
        if c > o then error("clicks cannot exceed opens (" .. name .. ")", 0) end
        if not by[name] then
          by[name] = { campaign = name, delivered = 0, opens = 0, clicks = 0 }
          order[#order + 1] = name
        end
        local r = by[name]
        r.delivered, r.opens, r.clicks = r.delivered + d, r.opens + o, r.clicks + c
      end
    end
  end
  if not head then error("empty input", 0) end
  local rows = {}
  for _, n in ipairs(order) do rows[#rows + 1] = by[n] end
  for _, r in ipairs(rows) do
    r.open_rate, r.click_rate, r.click_to_open = rate(r.opens, r.delivered), rate(r.clicks, r.delivered), rate(r.clicks, r.opens)
  end
  table.sort(rows, function(a, b)
    if a.click_to_open ~= b.click_to_open then return a.click_to_open > b.click_to_open end
    return a.campaign < b.campaign
  end)
  return rows
end

function M.total(rows)
  local t = { campaign = "ALL", delivered = 0, opens = 0, clicks = 0 }
  for _, r in ipairs(rows) do t.delivered, t.opens, t.clicks = t.delivered + r.delivered, t.opens + r.opens, t.clicks + r.clicks end
  t.open_rate, t.click_rate, t.click_to_open = rate(t.opens, t.delivered), rate(t.clicks, t.delivered), rate(t.clicks, t.opens)
  return t
end

function M.render(rows)
  local out = { string.format("%-18s %9s %7s %7s %10s %11s %14s", "campaign", "delivered", "opens", "clicks", "open rate", "click rate", "click-to-open") }
  local function line(r)
    out[#out + 1] = string.format("%-18s %9d %7d %7d %9.1f%% %10.1f%% %13.1f%%", r.campaign, r.delivered, r.opens, r.clicks,
      r.open_rate * 100, r.click_rate * 100, r.click_to_open * 100)
  end
  for _, r in ipairs(rows) do line(r) end
  line(M.total(rows))
  return table.concat(out, "\n") .. "\n"
end

return M
