param(
    [Parameter(Mandatory = $true)][string]$Project,
    [string]$RepoSlug = '',
    [string]$GitHubUser = 'Rajubahardar'
)

$ErrorActionPreference = 'Stop'
$utf8NoBom = New-Object System.Text.UTF8Encoding $false
$wsRoot    = 'D:\OpenClaw\.openclaw\workspace'

function Invoke-Native {
    param([scriptblock]$Cmd)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $global:LASTEXITCODE = 0
        $out  = @(& $Cmd 2>&1 | ForEach-Object { [string]$_ })
        $code = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prev
    }
    return [pscustomobject]@{ Output = $out; ExitCode = $code }
}

function Normalize-Dir([string]$p) {
    if ([string]::IsNullOrWhiteSpace($p)) { return '' }
    return ($p -replace '/', '\').TrimEnd('\').ToLowerInvariant()
}

function Get-ImageInfo([string]$imgPath) {
    $img = $null
    try {
        Add-Type -AssemblyName System.Drawing -ErrorAction Stop
        $img = [System.Drawing.Image]::FromFile($imgPath)
        $w = [int]$img.Width
        $h = [int]$img.Height
        $ratio = if ($h -gt 0) { [math]::Round($w / $h, 3) } else { 0 }
        return [pscustomobject]@{ Width = $w; Height = $h; Ratio = $ratio }
    } catch {
        return [pscustomobject]@{ Width = 0; Height = 0; Ratio = 0 }
    } finally {
        if ($null -ne $img) { $img.Dispose() }
    }
}

# 1. Resolve project folder
$candidate = if ([System.IO.Path]::IsPathRooted($Project)) { $Project } else { Join-Path $wsRoot $Project }
if (-not (Test-Path -LiteralPath $candidate -PathType Container)) {
    throw "Project folder not found: $candidate"
}
$projectDir = (Resolve-Path -LiteralPath $candidate).Path
$projName   = Split-Path -Leaf $projectDir

# 2. Ensure linkedin_kit/ directory structure (never touches project source files)
$kitDir = Join-Path $projectDir 'linkedin_kit'
$imgDir = Join-Path $kitDir 'images'
New-Item -ItemType Directory -Force -Path $kitDir, $imgDir | Out-Null

# 3. Ensure linkedin_kit/ is ignored by local .gitignore if present
$giPath   = Join-Path $projectDir '.gitignore'
$giStatus = 'missing'
if (Test-Path -LiteralPath $giPath) {
    $giRaw = [System.IO.File]::ReadAllText($giPath, [System.Text.Encoding]::UTF8)
    if ($giRaw -match '(?m)^\s*/?linkedin_kit/?\s*$') {
        $giStatus = 'already_ignored'
    } else {
        $append = "`n# Local LinkedIn launch kit (drafts, carousel HTML/PDF, staged images)`nlinkedin_kit/`n"
        $prefix = if ($giRaw.Length -gt 0 -and -not $giRaw.EndsWith("`n")) { "`n" } else { '' }
        [System.IO.File]::WriteAllText($giPath, ($giRaw + $prefix + $append), $utf8NoBom)
        $giStatus = 'added_linkedin_kit'
    }
}

# 4. Detect live GitHub remote, slug, published release tag (ignores drafts/untagged!), MATLAB Online & Pages URLs
$remoteUrl       = ''
$detectedSlug    = ''
$repoLive        = $false
$repoUrl         = ''
$releaseTag      = ''
$releaseUrl      = ''
$pagesUrl        = ''
$matlabOnlineUrl = ''
$fileExchangeUrl = ''

$rTop        = Invoke-Native { git -C $projectDir rev-parse --show-toplevel }
$rawTop      = if ($rTop.ExitCode -eq 0 -and $rTop.Output.Count -gt 0) { $rTop.Output[0].Trim() } else { '' }
$gitIsolated = ((Normalize-Dir $rawTop) -eq (Normalize-Dir $projectDir))

if ($gitIsolated) {
    $rRem = Invoke-Native { git -C $projectDir remote get-url origin }
    if ($rRem.ExitCode -eq 0 -and $rRem.Output.Count -gt 0) {
        $remoteUrl = $rRem.Output[0].Trim()
        if ($remoteUrl -match 'github\.com[:/]([^/\s]+)/([^/\s]+?)(?:\.git)?/?$') {
            $GitHubUser   = $Matches[1]
            $detectedSlug = $Matches[2]
        }
    }
}

if ([string]::IsNullOrWhiteSpace($RepoSlug)) {
    $RepoSlug = if (-not [string]::IsNullOrWhiteSpace($detectedSlug)) { $detectedSlug } else { $projName }
}
$fullRepo = "$GitHubUser/$RepoSlug"
$repoUrl  = "https://github.com/$fullRepo"

if (Get-Command gh -ErrorAction SilentlyContinue) {
    $rRepo = Invoke-Native { gh repo view $fullRepo --json url,defaultBranchRef,latestRelease,homepageUrl }
    if ($rRepo.ExitCode -eq 0) {
        try {
            $repoMeta = ($rRepo.Output -join "`n") | ConvertFrom-Json
            if ($repoMeta.url) { $repoUrl = [string]$repoMeta.url; $repoLive = $true }
            if ($repoMeta.latestRelease -and $repoMeta.latestRelease.tagName -and (-not $repoMeta.latestRelease.isDraft)) {
                $candUrl = [string]$repoMeta.latestRelease.url
                if ($candUrl -notmatch '/untagged-') {
                    $releaseTag = [string]$repoMeta.latestRelease.tagName
                    $releaseUrl = $candUrl
                }
            }
            if ($repoMeta.homepageUrl -and ([string]$repoMeta.homepageUrl -match '^https?://')) {
                $hp = [string]$repoMeta.homepageUrl
                if ($hp -match 'mathworks\.com/matlabcentral/fileexchange') { $fileExchangeUrl = $hp }
                if ($hp -match 'github\.io') { $pagesUrl = $hp }
            }
        } catch {}
    }
}

$hasDashboard = [bool](Test-Path -LiteralPath (Join-Path $projectDir 'dashboard\index.html'))
if ($hasDashboard -and [string]::IsNullOrWhiteSpace($pagesUrl)) {
    $pagesUrl = "https://$($GitHubUser.ToLowerInvariant()).github.io/$RepoSlug/dashboard/"
}

$slxFiles = @(Get-ChildItem -LiteralPath $projectDir -Recurse -File -Filter '*.slx' |
    Where-Object { $_.FullName -notmatch '[\\/](\.git|slprj|_sim_cache|linkedin_kit)[\\/]' })
$mFiles = @(Get-ChildItem -LiteralPath $projectDir -Recurse -File -Filter '*.m' |
    Where-Object { $_.FullName -notmatch '[\\/](\.git|slprj|_sim_cache|linkedin_kit)[\\/]' })
if ($slxFiles.Count -gt 0 -or $mFiles.Count -gt 0) {
    $matlabOnlineUrl = "https://matlab.mathworks.com/open/github/v1?repo=$fullRepo"
}

$launchKitPath = Join-Path $projectDir 'LAUNCH_KIT.md'
if ([string]::IsNullOrWhiteSpace($fileExchangeUrl) -and (Test-Path -LiteralPath $launchKitPath)) {
    $lkText = [System.IO.File]::ReadAllText($launchKitPath, [System.Text.Encoding]::UTF8)
    if ($lkText -match '(https://(?:www\.)?mathworks\.com/matlabcentral/fileexchange/[0-9]+[^\s\)\]>"]*)') {
        $fileExchangeUrl = $Matches[1]
    }
}

# 5. Stage clean, numbered PNG/JPG images into linkedin_kit/images/
Get-ChildItem -LiteralPath $imgDir -File -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue

$srcPngs = @(Get-ChildItem -LiteralPath $projectDir -Recurse -File |
    Where-Object {
        $_.Extension.ToLowerInvariant() -in @('.png', '.jpg', '.jpeg') -and
        $_.FullName -notmatch '[\\/](\.git|slprj|_sim_cache|__pycache__|linkedin_kit)[\\/]'
    } | Sort-Object @{Expression={ if ($_.FullName -match '[\\/]plots[\\/]') { 0 } else { 1 } }}, Name)

$stagedImages = [System.Collections.Generic.List[object]]::new()
$idx = 1
foreach ($pf in $srcPngs) {
    $safeBase = ($pf.BaseName -replace '[^A-Za-z0-9_-]+', '_').Trim('_').ToLowerInvariant()
    if ([string]::IsNullOrWhiteSpace($safeBase)) { $safeBase = 'figure' }
    $ext     = $pf.Extension.ToLowerInvariant()
    $dstName = ('{0:D2}_{1}{2}' -f $idx, $safeBase, $ext)
    $dstPath = Join-Path $imgDir $dstName
    Copy-Item -LiteralPath $pf.FullName -Destination $dstPath -Force
    $info   = Get-ImageInfo $dstPath
    $srcRel = ($pf.FullName.Substring($projectDir.Length).TrimStart('\', '/')) -replace '\\', '/'
    $stagedImages.Add([pscustomobject]@{
        order        = [int]$idx
        filename     = [string]$dstName
        rel_from_kit = "images/$dstName"
        abs_path     = [string]$dstPath
        source_rel   = [string]$srcRel
        bytes        = [int64]$pf.Length
        width        = [int]$info.Width
        height       = [int]$info.Height
        aspect_ratio = [double]$info.Ratio
    })
    $idx++
}

# 6. Inventory extra docs, evidence files, CSV files
$extraDocs = [object[]]@(Get-ChildItem -LiteralPath $projectDir -Recurse -File |
    Where-Object {
        $_.Extension.ToLowerInvariant() -in @('.pdf', '.docx', '.pptx') -and
        $_.FullName -notmatch '[\\/](\.git|slprj|_sim_cache|__pycache__|linkedin_kit)[\\/]'
    } | Sort-Object Name | ForEach-Object {
        [pscustomobject]@{
            rel   = [string](($_.FullName.Substring($projectDir.Length).TrimStart('\', '/')) -replace '\\', '/')
            bytes = [int64]$_.Length
        }
    })

$evidenceList = [System.Collections.Generic.List[string]]::new()
foreach ($cand in @('README.md', 'REPORT.md', 'RELEASE_NOTES.md', 'LAUNCH_KIT.md', 'CITATION.cff', 'DEVLOG.md', 'BUGS.md')) {
    if (Test-Path -LiteralPath (Join-Path $projectDir $cand)) {
        $evidenceList.Add([string]$cand)
    }
}

$csvFiles = [string[]]@(Get-ChildItem -LiteralPath $projectDir -Recurse -File -Filter '*.csv' |
    Where-Object { $_.FullName -notmatch '[\\/](\.git|slprj|_sim_cache|linkedin_kit)[\\/]' } |
    Sort-Object FullName | ForEach-Object {
        ($_.FullName.Substring($projectDir.Length).TrimStart('\', '/')) -replace '\\', '/'
    })

# 7. Detect headless PDF engine (Edge or Chrome)
$browserPath = ''
foreach ($bp in @(
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
)) {
    if ($bp -and (Test-Path -LiteralPath $bp)) {
        $browserPath = $bp
        break
    }
}

# 8. Extract title hint from README.md (UTF-8 safe)
$titleHint  = ($projName -replace '[_-]+', ' ')
$titleHint  = (Get-Culture).TextInfo.ToTitleCase($titleHint)
$readmePath = Join-Path $projectDir 'README.md'
if (Test-Path -LiteralPath $readmePath) {
    $readmeLines = [System.IO.File]::ReadAllText($readmePath, [System.Text.Encoding]::UTF8) -split "`r?`n"
    $firstH1 = ($readmeLines | Select-Object -First 15 | Where-Object { $_ -match '^#\s+(.+)$' } | Select-Object -First 1)
    if ($firstH1 -and ($firstH1 -match '^#\s+(.+)$')) {
        $titleHint = $Matches[1].Trim()
    }
}

# Pre-evaluate every audit field (avoids PS 5.1 PSToObjectArrayBinder bug)
$stagedArr       = $stagedImages.ToArray()
$evidenceArr     = $evidenceList.ToArray()
$hasSlx          = [bool]($slxFiles.Count -gt 0)
$pdfEngineFound  = [bool](-not [string]::IsNullOrWhiteSpace($browserPath))
$suggestedPdf    = "${RepoSlug}_linkedin_carousel.pdf"
$suggestedPdfAbs = Join-Path $kitDir $suggestedPdf
$generatedAt     = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'

$audit = [ordered]@{
    project_name        = [string]$projName
    repo_slug           = [string]$RepoSlug
    github_user         = [string]$GitHubUser
    title_hint          = [string]$titleHint
    project_dir         = [string]$projectDir
    linkedin_kit_dir    = [string]$kitDir
    images_dir          = [string]$imgDir
    gitignore_status    = [string]$giStatus
    git_isolated        = [bool]$gitIsolated
    repo_live           = [bool]$repoLive
    repo_url            = [string]$repoUrl
    release_tag         = [string]$releaseTag
    release_url         = [string]$releaseUrl
    matlab_online_url   = [string]$matlabOnlineUrl
    pages_url           = [string]$pagesUrl
    file_exchange_url   = [string]$fileExchangeUrl
    has_slx             = $hasSlx
    has_dashboard       = $hasDashboard
    staged_images       = $stagedArr
    extra_docs          = $extraDocs
    evidence_files      = $evidenceArr
    csv_files           = $csvFiles
    pdf_engine          = [string]$browserPath
    pdf_engine_found    = $pdfEngineFound
    suggested_pdf_name  = [string]$suggestedPdf
    suggested_pdf_path  = [string]$suggestedPdfAbs
    generated_at        = [string]$generatedAt
}

$auditPath = Join-Path $kitDir 'audit_linkedin.json'
$json      = $audit | ConvertTo-Json -Depth 6
[System.IO.File]::WriteAllText($auditPath, $json, $utf8NoBom)

Write-Host '=== PREP_LINKEDIN COMPLETE ===' -ForegroundColor Cyan
Write-Host "Audit JSON    : $auditPath"
Write-Host "Kit Folder    : $kitDir"
Write-Host "Gitignore     : $giStatus"
Write-Host "Repo Live     : $repoLive ($repoUrl)"
Write-Host "Release Tag   : $(if ($releaseTag) { "$releaseTag -> $releaseUrl" } else { 'none (draft or unpublished)' })"
Write-Host "MATLAB Online : $(if ($matlabOnlineUrl) { $matlabOnlineUrl } else { 'n/a' })"
Write-Host "Dashboard URL : $(if ($pagesUrl) { $pagesUrl } else { 'n/a' })"
Write-Host "File Exchange : $(if ($fileExchangeUrl) { $fileExchangeUrl } else { 'not set yet' })"
Write-Host "Staged Images : $($stagedArr.Length)"
foreach ($si in $stagedArr) {
    Write-Host ("  [{0}] {1} ({2}x{3}, ratio {4}) <- {5}" -f $si.order, $si.filename, $si.width, $si.height, $si.aspect_ratio, $si.source_rel)
}
Write-Host "Extra Docs    : $($extraDocs.Length)"
Write-Host "Evidence      : $($evidenceArr -join ', ')"
Write-Host "PDF Engine    : $(if ($browserPath) { $browserPath } else { 'NOT FOUND (install Edge/Chrome)' })"
if (-not $repoLive) {
    Write-Host 'WARNING       : GitHub repo is NOT live yet. Run /publish + APPROVE GITHUB first, or links will be pending.' -ForegroundColor Yellow
}
