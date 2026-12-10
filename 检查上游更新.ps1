$ErrorActionPreference = 'Continue'
# 复查上游有没有更新：比对 GitHub 上文件的 blob sha 与采集时的快照
# 用法：pwsh -File "E:\OpenSourceApps\01_Video\影视TVBox\检查上游更新.ps1"
# 输出：控制台表格 + 上游更新报告-<时间>.md + 上游更新报告-<时间>.csv（放在同目录）

$base = 'E:\OpenSourceApps\01_Video\影视TVBox'
$ledgerPath = Join-Path $base '上游采集台账.json'
$ledger = Get-Content $ledgerPath -Raw -Encoding UTF8 | ConvertFrom-Json
$stamp = Get-Date -Format 'yyyyMMdd-HHmm'

$rows = foreach ($u in $ledger.upstreams) {
    $j = & gh api "repos/$($u.repo)/contents/$($u.path)" 2>$null | ConvertFrom-Json
    $status = if (-not $j) { '取不到(已删/改名)' }
              elseif ($j.sha -eq $u.sha) { '无变化' }
              else { '有更新' }
    $lastCommit = $null
    try { $lastCommit = (& gh api "repos/$($u.repo)/commits?path=$($u.path)&per_page=1" --jq '.[0].commit.committer.date' 2>$null) } catch {}

    [pscustomobject]@{
        类型       = $u.kind
        标签       = $u.label
        仓库       = $u.repo
        采集地址   = $u.api_url
        页面地址   = $u.page_url
        采集时间   = $u.fetched_at
        采集时大小 = $u.size
        现在大小   = if ($j) { $j.size } else { 0 }
        上游最后提交 = if ($lastCommit) { ([datetime]$lastCommit).ToLocalTime().ToString('yyyy-MM-dd HH:mm') } else { '' }
        状态       = $status
        上次sha    = $u.sha
        当前sha    = if ($j) { $j.sha } else { '' }
    }
}

$csv = Join-Path $base "上游更新报告-$stamp.csv"
$rows | Export-Csv -Path $csv -NoTypeInformation -Encoding UTF8

$md = Join-Path $base "上游更新报告-$stamp.md"
$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine("# 上游更新报告 $((Get-Date).ToString('yyyy-MM-dd HH:mm'))")
[void]$sb.AppendLine('')
[void]$sb.AppendLine('规则不变：**只探活、只添加，不筛查、不去重、不删除**；筛查与删除由用户自己做。')
[void]$sb.AppendLine('')
[void]$sb.AppendLine('| 状态 | 类型 | 标签 | 仓库 / 文件 | 采集时间 | 采集时 → 现在大小 | 上游最后提交 | 采集地址 |')
[void]$sb.AppendLine('| --- | --- | --- | --- | --- | --- | --- | --- |')
foreach ($r in $rows) {
    $mark = switch ($r.状态) { '有更新' { '🟢 有更新' } '无变化' { '⚪ 无变化' } default { '🔴 ' + $r.状态 } }
    [void]$sb.AppendLine("| $mark | $($r.类型) | $($r.标签) | ``$($r.仓库)`` / ``$($r.页面地址)`` | $($r.采集时间) | $($r.采集时大小) → $($r.现在大小) | $($r.上游最后提交) | $($r.采集地址) |")
}
[void]$sb.AppendLine('')
$upd = $rows | Where-Object 状态 -eq '有更新'
if ($upd) {
    [void]$sb.AppendLine("## 本轮需要重新采集的 $($upd.Count) 个")
    foreach ($u in $upd) { [void]$sb.AppendLine("- $($u.类型) / $($u.标签)：``$($u.仓库)`` → $($u.采集地址)") }
} else {
    [void]$sb.AppendLine('## 本轮无上游更新（所有文件 sha 与采集时一致）')
}
[IO.File]::WriteAllText($md, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))

$rows | Select-Object 状态,类型,标签,仓库,采集时大小,现在大小,上游最后提交 | Format-Table -AutoSize
"报告: $md"
"CSV : $csv"