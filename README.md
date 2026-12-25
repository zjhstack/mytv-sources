# mytv-sources

个人自用 TVBox / MyDouyin / LibreTV 片源清单（公网订阅用）。

## 点播（sites）

| 文件 | 内容 |
| --- | --- |
| `merged-sources.json` | 204 站 TVBox 配置（192 正常站按延迟升序 + 12 敏感站后置） |
| `tvbox.json` | 同上，TVBox 标准名 |
| `tvbox-with-lives.json` | 204 站 + lives 5 档 |
| `播放源总清单-204站.csv` | 站点清单（Key/Name/Api/延迟） |

## 直播（m3u）

| 文件 | 条数 |
| --- | --- |
| `live-merged.m3u` | 22761（全库） |
| `live-MediaTV-Fast.m3u` | 8695（极速 ≤1000ms） |
| `live-tv-4180.m3u` | 4180（央卫视精选） |

## 订阅地址（推荐用 commit SHA）

```
https://cdn.jsdelivr.net/gh/zjhstack/mytv-sources@e0abb79/merged-sources.json
https://cdn.jsdelivr.net/gh/zjhstack/mytv-sources@e0abb79/live-merged.m3u
https://cdn.jsdelivr.net/gh/zjhstack/mytv-sources@e0abb79/live-tv-4180.m3u
```

`e0abb79` = 204 站敏感后置版。tag `v20261225` 虽已强指同内容，但 jsDelivr 对 tag 的缓存刷新极慢（多日仍返回旧内容），所以一律写 commit SHA。

## 当前状态（2026-12-25）

- 点播：700 站复核 → 可播 388 → 去重 204 个唯一 API，剔除 312 死站
- 直播：22761 / 4180 / 8695 / 6244 / 7822（极速/普通/慢速分档）
