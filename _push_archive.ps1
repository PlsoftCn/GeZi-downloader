$ErrorActionPreference = 'Continue'
$repo = "D:\GtHbProj\GeZi-downloader"
$url = "https://github.com/PlsoftCn/GeZi-downloader-Archive.git"
$log = "$repo\_push_archive.log"
Set-Location $repo
function Log($m){ $t = Get-Date -Format "HH:mm:ss"; Add-Content -LiteralPath $log -Value "$t $m"; }

$revs = git rev-list --reverse HEAD
Log "总提交 $($revs.Count)，开始分批推送"

function PushWithRetry($refspec, $retry = 8){
  for($i = 1; $i -le $retry; $i++){
    $out = git -c http.version=HTTP/1.1 push $url $refspec 2>&1
    if($LASTEXITCODE -eq 0){ Log "OK $refspec (第 $i 次)"; return $true }
    Log "重试 $i/$retry $refspec : " + (($out | Select-Object -Last 1) -join ' ')
    Start-Sleep -Seconds 12
  }
  return $false
}

$okCount = 0; $fail = @()
for($k = 80; $k -le $revs.Count; $k += 40){
  $c = $revs[$k-1]
  if(PushWithRetry ($c + ":refs/heads/main")){ $okCount++ } else { $fail += $k }
}
if(PushWithRetry "HEAD:refs/heads/main"){ $okCount++ } else { $fail += "HEAD" }
PushWithRetry "--tags" | Out-Null

Log "成功 $okCount 批，失败: $($fail -join ',')"
$final = git ls-remote $url 2>&1
Log ("ls-remote: " + (($final | Out-String).Trim()))
Log "DONE"