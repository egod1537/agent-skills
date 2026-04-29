# apply-skills.ps1
#
# 본인 레포의 스킬들을 ~/.codex/skills/ 에 정션으로 걸어줍니다.
# 어떤 환경에서도 본인 레포 받아서 이 스크립트만 돌리면 됩니다.
#
# 사용법:
#   .\apply-skills.ps1                     # 인터랙티브 (스킬 골라서 적용)
#   .\apply-skills.ps1 -All                # 전체 적용
#   .\apply-skills.ps1 -Categories ros,unity   # 특정 카테고리 단위
#   .\apply-skills.ps1 -Skills cpp/cpp-pro,ros/ros2-engineering-skills  # 개별
#   .\apply-skills.ps1 -All -Target "$env:USERPROFILE\.claude\skills"   # Claude Code

#requires -Version 5.1
[CmdletBinding()]
param(
    [string]$Target = "$env:USERPROFILE\.codex\skills",
    [string]$RepoRoot = (Get-Location).Path,
    [switch]$All,
    [string[]]$Categories,
    [string[]]$Skills,
    [switch]$List
)

$ErrorActionPreference = 'Stop'

$AllCategories = @('ros', 'cpp', 'web', 'unity', 'general')

# 레포 루트 검증
$hasAnyCategory = $false
foreach ($cat in $AllCategories) {
    if (Test-Path (Join-Path $RepoRoot $cat)) {
        $hasAnyCategory = $true
        break
    }
}
if (-not $hasAnyCategory) {
    Write-Error "현재 디렉토리($RepoRoot)에 스킬 카테고리 폴더가 없습니다. 레포 루트에서 실행하세요."
    exit 1
}

# ── 헬퍼 ──────────────────────────────────────────────────────────
function Get-AllSkills {
    $result = @()
    foreach ($cat in $AllCategories) {
        $catDir = Join-Path $RepoRoot $cat
        if (-not (Test-Path $catDir)) { continue }
        Get-ChildItem $catDir -Directory -ErrorAction SilentlyContinue |
            Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') } |
            ForEach-Object {
                $result += [PSCustomObject]@{
                    Category = $cat
                    Name     = $_.Name
                    Path     = $_.FullName
                    Id       = "$cat/$($_.Name)"
                }
            }
    }
    return $result
}

function Remove-Junction {
    param([string]$Path)
    if (Test-Path $Path) {
        cmd /c rmdir "$Path" 2>$null
        if (Test-Path $Path) {
            Remove-Item $Path -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

function Apply-Skill {
    param([PSCustomObject]$Skill)
    $catDir = Join-Path $Target $Skill.Category
    New-Item -ItemType Directory -Force -Path $catDir | Out-Null
    $linkPath = Join-Path $catDir $Skill.Name
    Remove-Junction $linkPath
    New-Item -ItemType Junction -Path $linkPath -Target $Skill.Path | Out-Null
    Write-Host "  [ok]   $($Skill.Id)"
}

# ── 적용 대상 결정 ────────────────────────────────────────────────
$allSkills = Get-AllSkills

if ($allSkills.Count -eq 0) {
    Write-Error "스킬을 찾을 수 없습니다. 먼저 fetch-skills.ps1을 실행했나요?"
    exit 1
}

# -List : 목록만 출력하고 종료
if ($List) {
    Write-Host "사용 가능한 스킬:"
    $allSkills | Group-Object Category | ForEach-Object {
        Write-Host ""
        Write-Host "  $($_.Name)/" -ForegroundColor Cyan
        $_.Group | ForEach-Object { Write-Host "    $($_.Name)" }
    }
    Write-Host ""
    Write-Host "총 $($allSkills.Count) 개"
    exit 0
}

$selected = @()

if ($All) {
    $selected = $allSkills
}
elseif ($Categories) {
    $selected = $allSkills | Where-Object { $_.Category -in $Categories }
    if ($selected.Count -eq 0) {
        Write-Error "지정한 카테고리에서 스킬을 찾지 못했습니다: $($Categories -join ', ')"
        exit 1
    }
}
elseif ($Skills) {
    $selected = $allSkills | Where-Object { $_.Id -in $Skills }
    $missing = $Skills | Where-Object { $_ -notin $selected.Id }
    if ($missing) {
        Write-Warning "찾지 못한 스킬: $($missing -join ', ')"
    }
}
else {
    # 인터랙티브 모드 — Out-GridView 다중 선택
    Write-Host "스킬 선택창 열림 (Ctrl+클릭 / Shift+클릭 으로 다중 선택)..."
    $selected = $allSkills |
        Select-Object Category, Name, Id, Path |
        Out-GridView -Title "적용할 스킬 선택 (확인 누르면 적용)" -PassThru
    if (-not $selected) {
        Write-Host "선택 없음. 종료."
        exit 0
    }
}

# ── 적용 ──────────────────────────────────────────────────────────
Write-Host ""
Write-Host "target : $Target"
Write-Host "── 적용 ──────────────────────────────────────────────────"
New-Item -ItemType Directory -Force -Path $Target | Out-Null

foreach ($skill in $selected) {
    Apply-Skill $skill
}

Write-Host ""
Write-Host "═════════════════════════════════════════════════════════"
Write-Host "[done] $($selected.Count) 개 스킬 적용 완료"
Write-Host "═════════════════════════════════════════════════════════"
Write-Host ""
Write-Host "Codex 재시작 후 /skills 로 확인하세요."
