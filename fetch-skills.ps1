# fetch-skills.ps1
#
# 외부 스킬 레포들을 클론해서 본인 레포 안에 카테고리별로 정리합니다.
# .git 폴더는 제거되어 본인 레포의 일반 파일이 됩니다.
#
# 사용법:
#   현재 디렉토리(레포 루트)에서:
#   .\fetch-skills.ps1
#
# 외부 스킬 업데이트를 받고 싶을 때:
#   .\fetch-skills.ps1 -Force      # 기존 외부 스킬 폴더를 지우고 새로 받음

#requires -Version 5.1
[CmdletBinding()]
param(
    [switch]$Force,
    [string]$RepoRoot = (Get-Location).Path
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Error "git이 설치되어 있지 않습니다."
    exit 1
}

Write-Host "repo root : $RepoRoot"
Write-Host ""

# 카테고리 폴더 생성
$Categories = @('ros', 'cpp', 'web', 'unity', 'general')
foreach ($cat in $Categories) {
    New-Item -ItemType Directory -Force -Path (Join-Path $RepoRoot $cat) | Out-Null
}

# ── 헬퍼 ──────────────────────────────────────────────────────────
function Get-RepoToTemp {
    param([string]$Url, [string]$Name)
    $tempDir = Join-Path $env:TEMP "agent-skills-fetch\$Name"
    if (Test-Path $tempDir) {
        Remove-Item $tempDir -Recurse -Force
    }
    New-Item -ItemType Directory -Force -Path (Split-Path $tempDir) | Out-Null
    Write-Host "-> cloning $Name"
    git clone --depth 1 --quiet $Url $tempDir
    return $tempDir
}

function Copy-SkillDir {
    param(
        [string]$SrcPath,
        [string]$Category,
        [string]$Name
    )
    if (-not (Test-Path $SrcPath -PathType Container)) {
        Write-Host "  [skip] $Category/$Name (소스 없음)"
        return
    }
    if (-not (Test-Path (Join-Path $SrcPath 'SKILL.md'))) {
        Write-Host "  [skip] $Category/$Name (SKILL.md 없음)"
        return
    }
    $dstPath = Join-Path $RepoRoot "$Category\$Name"
    if (Test-Path $dstPath) {
        if (-not $Force) {
            Write-Host "  [exists] $Category/$Name (덮어쓰려면 -Force)"
            return
        }
        Remove-Item $dstPath -Recurse -Force
    }
    Copy-Item $SrcPath $dstPath -Recurse -Force
    # 외부 레포의 .git 흔적 제거
    Get-ChildItem $dstPath -Recurse -Force -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -eq '.git' } |
        ForEach-Object { Remove-Item $_.FullName -Recurse -Force -ErrorAction SilentlyContinue }
    Write-Host "  [ok]   $Category/$Name"
}

function Copy-AllSkillsFromDir {
    param(
        [string]$Parent,
        [string]$Category,
        [string]$Prefix = ''
    )
    if (-not (Test-Path $Parent -PathType Container)) {
        Write-Host "  [warn] 디렉토리 없음: $Parent"
        return
    }
    Get-ChildItem -Path $Parent -Directory -ErrorAction SilentlyContinue |
        Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') } |
        ForEach-Object {
            Copy-SkillDir $_.FullName $Category "$Prefix$($_.Name)"
        }
}

# ── 1. ROS ────────────────────────────────────────────────────────
Write-Host "── [ros] ─────────────────────────────────────────────────"

$tmp = Get-RepoToTemp 'https://github.com/dbwls99706/ros2-engineering-skills.git' 'ros2-engineering'
Copy-SkillDir $tmp 'ros' 'ros2-engineering-skills'

$tmp = Get-RepoToTemp 'https://github.com/arpitg1304/robotics-agent-skills.git' 'robotics-agent'
$ragSkills = Join-Path $tmp 'skills'
if (Test-Path $ragSkills) {
    Copy-AllSkillsFromDir $ragSkills 'ros'
}

$tmp = Get-RepoToTemp 'https://github.com/adityakamath/ros2-skill.git' 'ros2-skill'
Copy-SkillDir $tmp 'ros' 'ros2-skill'

# ── 2. C++ ────────────────────────────────────────────────────────
Write-Host ""
Write-Host "── [cpp] ─────────────────────────────────────────────────"

$jeffallanTmp = Get-RepoToTemp 'https://github.com/Jeffallan/claude-skills.git' 'jeffallan'
Copy-SkillDir (Join-Path $jeffallanTmp 'skills\cpp-pro') 'cpp' 'cpp-pro'

# ── 3. Unity ──────────────────────────────────────────────────────
Write-Host ""
Write-Host "── [unity] ───────────────────────────────────────────────"

$tmp = Get-RepoToTemp 'https://github.com/The1Studio/theone-training-skills.git' 'theone'
Copy-SkillDir (Join-Path $tmp '.claude\skills\theone-unity-standards') 'unity' 'theone-unity-standards'

# Jeffallan은 이미 받았음
Copy-SkillDir (Join-Path $jeffallanTmp 'skills\game-developer') 'unity' 'game-developer'

# ── 4. Web ────────────────────────────────────────────────────────
Write-Host ""
Write-Host "── [web] ─────────────────────────────────────────────────"

$tmp = Get-RepoToTemp 'https://github.com/anthropics/skills.git' 'anthropics'
Copy-SkillDir (Join-Path $tmp 'skills\frontend-design') 'web' 'frontend-design'

$tmp = Get-RepoToTemp 'https://github.com/vercel-labs/agent-skills.git' 'vercel'
Copy-AllSkillsFromDir (Join-Path $tmp 'skills') 'web' 'vercel-'

$tmp = Get-RepoToTemp 'https://github.com/mcollina/skills.git' 'mcollina'
$mcSkillsDir = Join-Path $tmp 'skills'
if (Test-Path $mcSkillsDir) {
    Copy-AllSkillsFromDir $mcSkillsDir 'web' 'mcollina-'
} else {
    Get-ChildItem $tmp -Directory -ErrorAction SilentlyContinue |
        Where-Object {
            $_.Name -notmatch '^\.' -and
            (Test-Path (Join-Path $_.FullName 'SKILL.md'))
        } |
        ForEach-Object {
            Copy-SkillDir $_.FullName 'web' "mcollina-$($_.Name)"
        }
}

# ── 5. General ────────────────────────────────────────────────────
Write-Host ""
Write-Host "── [general] ─────────────────────────────────────────────"

$tmp = Get-RepoToTemp 'https://github.com/addyosmani/agent-skills.git' 'addyosmani'
Copy-AllSkillsFromDir (Join-Path $tmp 'skills') 'general'

# ── 임시 폴더 청소 ────────────────────────────────────────────────
Remove-Item (Join-Path $env:TEMP 'agent-skills-fetch') -Recurse -Force -ErrorAction SilentlyContinue

# ── 결과 ──────────────────────────────────────────────────────────
Write-Host ""
Write-Host "═════════════════════════════════════════════════════════"
Write-Host "[done] 카테고리별 결과:"
Write-Host "═════════════════════════════════════════════════════════"
$totalCount = 0
foreach ($cat in $Categories) {
    $catDir = Join-Path $RepoRoot $cat
    if (Test-Path $catDir) {
        $items = Get-ChildItem $catDir -Directory -ErrorAction SilentlyContinue
        $count = $items.Count
        $totalCount += $count
        Write-Host ""
        Write-Host "  $cat/  ($count개)" -ForegroundColor Cyan
        $items | ForEach-Object { Write-Host "    $($_.Name)" }
    }
}
Write-Host ""
Write-Host "총 $totalCount 개 스킬"
Write-Host ""
Write-Host "── 다음 단계 ─────────────────────────────────────────────"
Write-Host "1) git add . && git commit -m 'add external skills'"
Write-Host "2) git push"
Write-Host ""
Write-Host "다른 환경에서 사용:"
Write-Host "  git clone <your-repo>"
Write-Host "  cd <your-repo>"
Write-Host "  .\apply-skills.ps1                # 인터랙티브 선택"
Write-Host "  .\apply-skills.ps1 -All           # 전체 적용"
Write-Host "  .\apply-skills.ps1 -Categories ros,unity   # 카테고리 단위"
