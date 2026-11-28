# click-to-open-rate

Lua command line tool and library. Give it a CSV with delivered emails, opens and clicks per campaign and it prints the open rate (opens / delivered), the click rate (clicks / delivered) and the click-to-open rate (clicks / opens), best click-to-open first, plus the total. Rows for the same campaign are added together.

Part of the [OneGTMLab](https://www.onegtmlab.dev) free GTM tools. Background on the idea: [conversion rate optimization](https://www.onegtmlab.dev/glossary/conversion-rate-optimization).

## Install

```
luarocks install click-to-open-rate
```

## Use

CSV columns: campaign, delivered, opens, clicks. Opens cannot exceed delivered and clicks cannot exceed opens, or the tool stops with an error.

```
$ lua bin/click-to-open-rate sample.csv
campaign           delivered   opens  clicks  open rate  click rate  click-to-open
product launch          3000     950     200      31.7%        6.7%          21.1%
welcome series          1200     480      96      40.0%        8.0%          20.0%
newsletter              2000     640      64      32.0%        3.2%          10.0%
webinar invite           800     320      32      40.0%        4.0%          10.0%
winback offer           1500     300      15      20.0%        1.0%           5.0%
ALL                     8500    2690     407      31.6%        4.8%          15.1%
```

## Test

```
lua tests/run.lua
```

Offline, no network calls, no dependencies beyond the language runtime. MIT licensed.
