$ErrorActionPreference = "Continue"

$repoDir = "C:\Users\Hasee\Desktop\破甲\pojia-07x-repo"
$metaDir = "C:\Users\Hasee\Desktop\破甲\_publish07x"
$meta    = Get-Content (Join-Path $metaDir "meta.json") -Raw -Encoding UTF8 | ConvertFrom-Json
$msgFile = Join-Path $metaDir "commitmsg.txt"

Write-Output "=== 1. 取凭据 ==="
$cred = ("protocol=https`nhost=github.com`n`n" | git credential fill 2>$null)
$tok = ($cred | Where-Object { $_ -like "password=*" }) -replace "^password=", ""
if (-not $tok) { Write-Output "!! no token"; exit 1 }
$tok = $tok.Trim()
Write-Output ("token len = " + $tok.Length)

$headers = @{
    Authorization          = "token $tok"
    "User-Agent"           = "ps-publish"
    Accept                 = "application/vnd.github+json"
}

function Invoke-GH {
    param([string]$Method, [string]$Uri, [string]$JsonPath)
    if ($JsonPath) {
        $body = [IO.File]::ReadAllBytes($JsonPath)
        return Invoke-RestMethod -Method $Method -Uri $Uri -Headers $headers -Body $body -ContentType "application/json; charset=utf-8" -TimeoutSec 60
    }
    return Invoke-RestMethod -Method $Method -Uri $Uri -Headers $headers -TimeoutSec 60
}

Write-Output "=== 2. 建仓（已存在则跳过）==="
$created = $false
try {
    $null = Invoke-GH -Method GET -Uri "https://api.github.com/repos/hunmeng2012/$($meta.name)"
    Write-Output "repo exists, skip create"
} catch {
    $createJson = Join-Path $metaDir "create.json"
    $obj = @{ name = $meta.name; description = $meta.description; homepage = $meta.homepage; private = $false; has_issues = $true; has_wiki = $false; auto_init = $false } | ConvertTo-Json -Depth 5
    [IO.File]::WriteAllText($createJson, $obj, (New-Object Text.UTF8Encoding($false)))
    $r = Invoke-GH -Method POST -Uri "https://api.github.com/user/repos" -JsonPath $createJson
    Write-Output ("created: " + $r.full_name)
    $created = $true
}

Write-Output "=== 3. 本地提交 ==="
if (-not (Test-Path (Join-Path $repoDir ".git"))) {
    git -C $repoDir init -b main 2>&1 | Out-Null
}
git -C $repoDir add -A 2>&1 | Out-Null
$c = git -C $repoDir -c user.name="hunmeng2012" -c user.email="hunmeng2012@users.noreply.github.com" commit -F $msgFile 2>&1
($c | Select-Object -First 3) | ForEach-Object { Write-Output "  $_" }
$head = (git -C $repoDir rev-parse HEAD).Trim()
Write-Output ("HEAD = " + $head)

Write-Output "=== 4. 推送 ==="
$remoteUrl = "https://github.com/hunmeng2012/$($meta.name).git"
git -C $repoDir remote remove origin 2>$null
git -C $repoDir remote add origin $remoteUrl
$pushed = $false
for ($i = 1; $i -le 6; $i++) {
    $p = git -C $repoDir push -u origin main 2>&1
    if ($LASTEXITCODE -eq 0) { $pushed = $true; Write-Output "push ok (try $i)"; break }
    Write-Output ("push fail try $i : " + (($p | Select-Object -First 3) -join " | "))
    Start-Sleep -Seconds 6
}
Write-Output ("pushed = " + $pushed)

Write-Output "=== 5. 仓库元信息（描述 / 官网 / topics）==="
try {
    $patchJson = Join-Path $metaDir "patch.json"
    $patchObj = @{ description = $meta.description; homepage = $meta.homepage } | ConvertTo-Json
    [IO.File]::WriteAllText($patchJson, $patchObj, (New-Object Text.UTF8Encoding($false)))
    $pr = Invoke-GH -Method PATCH -Uri "https://api.github.com/repos/hunmeng2012/$($meta.name)" -JsonPath $patchJson
    Write-Output ("desc ok: " + $pr.description)
} catch { Write-Output ("patch failed: " + $_.Exception.Message) }

try {
    $topicJson = Join-Path $metaDir "topics.json"
    $topicObj = @{ names = $meta.topics } | ConvertTo-Json -Depth 4
    [IO.File]::WriteAllText($topicJson, $topicObj, (New-Object Text.UTF8Encoding($false)))
    $t = Invoke-GH -Method PUT -Uri "https://api.github.com/repos/hunmeng2012/$($meta.name)/topics" -JsonPath $topicJson
    Write-Output ("topics: " + ($t.names -join ", "))
} catch { Write-Output ("topics failed: " + $_.Exception.Message) }

Write-Output "=== 6. 校验 ==="
try {
    $info = Invoke-GH -Method GET -Uri "https://api.github.com/repos/hunmeng2012/$($meta.name)"
    $cm = Invoke-GH -Method GET -Uri "https://api.github.com/repos/hunmeng2012/$($meta.name)/commits?per_page=1"
    Write-Output ("url=" + $info.html_url)
    Write-Output ("pushed_at=" + $info.pushed_at + "  stars=" + $info.stargazers_count)
    Write-Output ("head=" + $cm[0].sha.Substring(0,7) + "  msg=" + $cm[0].commit.message.Trim())
} catch { Write-Output ("verify failed: " + $_.Exception.Message) }

Write-Output "=== done ==="
