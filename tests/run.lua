package.path = "./?.lua;./?/init.lua;" .. package.path
local M = require("click_to_open_rate")
local fails = 0
local function check(name, ok) print((ok and "ok   " or "FAIL ") .. name); if not ok then fails = fails + 1 end end
local function near(a, b) return math.abs(a - b) < 1e-9 end

-- hand check: a = 1000 delivered, 400 opens, 80 clicks (+ 1000, 200, 20) => 2000, 600, 100
local rows = M.from_csv("campaign,delivered,opens,clicks\na,1000,400,80\nb,500,100,25\na,1000,200,20\n")
check("rows merged by campaign", #rows == 2 and rows[1].campaign == "b" and rows[2].delivered == 2000)
check("open rate = opens / delivered", near(rows[2].open_rate, 0.30))
check("click rate = clicks / delivered", near(rows[2].click_rate, 0.05))
check("click-to-open = clicks / opens", near(rows[2].click_to_open, 100 / 600))
check("best click-to-open first", rows[1].click_to_open == 0.25 and rows[1].click_to_open > rows[2].click_to_open)
local t = M.total(rows)
check("total counts", t.delivered == 2500 and t.opens == 700 and t.clicks == 125)
check("total rates", near(t.open_rate, 0.28) and near(t.click_rate, 0.05) and near(t.click_to_open, 125 / 700))

-- the README sample, worked by hand
local f = assert(io.open("sample.csv")); local s = M.from_csv(f:read("a")); f:close()
check("sample order", s[1].campaign == "product launch" and s[2].campaign == "welcome series" and s[3].campaign == "newsletter"
  and s[4].campaign == "webinar invite" and s[5].campaign == "winback offer")
check("sample product launch", s[1].delivered == 3000 and s[1].opens == 950 and s[1].clicks == 200 and near(s[1].click_to_open, 200 / 950))
check("sample ALL", (function() local a = M.total(s)
  return a.delivered == 8500 and a.opens == 2690 and a.clicks == 407 and near(a.open_rate, 2690 / 8500) and near(a.click_to_open, 407 / 2690) end)())

check("zero opens does not divide", M.from_csv("campaign,delivered,opens,clicks\nz,10,0,0\n")[1].click_to_open == 0)
check("zero delivered does not divide", M.from_csv("campaign,delivered,opens,clicks\nz,0,0,0\n")[1].open_rate == 0)
local ok, err = pcall(M.from_csv, "campaign,delivered,opens,clicks\nz,10,11,0\n")
check("opens above delivered is an error", not ok and err:match("opens cannot exceed delivered"))
ok, err = pcall(M.from_csv, "campaign,delivered,opens,clicks\nz,10,5,6\n")
check("clicks above opens is an error", not ok and err:match("clicks cannot exceed opens"))
check("missing column", not pcall(M.from_csv, "campaign,delivered\nz,5\n"))
check("non-numeric count", not pcall(M.from_csv, "campaign,delivered,opens,clicks\nz,x,1,1\n"))
check("negative count", not pcall(M.from_csv, "campaign,delivered,opens,clicks\nz,10,-1,0\n"))
check("empty input", not pcall(M.from_csv, ""))
os.exit(fails == 0 and 0 or 1)
