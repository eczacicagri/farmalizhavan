<#
.SYNOPSIS
    farmalizhavan GitHub Pages sitesini ve v11.5.0 kurulum dosyasini GitHub'a yayinlar.
#>
param(
    [string]$GitHubUser = "eczacicagri",
    [string]$RepoName   = "farmalizhavan",
    [string]$Tag        = "v11.5.0"
)

$ErrorActionPreference = "Stop"
$RepoDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ExePath = Join-Path (Split-Path -Parent $RepoDir) "Farmaliz\dist_setup\Farmaliz_Kurulum_v11.5_HavanHibrit.exe"
$RemoteUrl = "https://github.com/$GitHubUser/$RepoName.git"

Write-Host "=== Farmaliz GitHub Pages & Release Yayinlayici ===" -ForegroundColor Cyan
Write-Host "Depo : $RemoteUrl"
Write-Host "Site : https://$GitHubUser.github.io/$RepoName/"

Set-Location $RepoDir

# Remote URL guncelle
$curOrigin = git remote get-url origin 2>$null
if (-not $curOrigin) {
    git remote add origin $RemoteUrl
} elseif ($curOrigin -ne $RemoteUrl) {
    git remote set-url origin $RemoteUrl
}

# GitHub CLI (gh) varsa depo + release + Pages tamamen otomatik
$gh = Get-Command gh -ErrorAction SilentlyContinue
if ($gh) {
    Write-Host "[1/3] GitHub CLI algilandi, depo kontrol ediliyor..." -ForegroundColor Green
    $exists = $true
    gh repo view "$GitHubUser/$RepoName" 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { $exists = $false }
    if (-not $exists) {
        gh repo create "$GitHubUser/$RepoName" --public --source=. --remote=origin --push
    } else {
        git push -u origin main
    }

    if (Test-Path $ExePath) {
        Write-Host "[2/3] Kurulum .exe dosyasi Release $Tag olarak yukleniyor (270 MB)..." -ForegroundColor Green
        gh release view $Tag --repo "$GitHubUser/$RepoName" 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) {
            gh release upload $Tag $ExePath --clobber --repo "$GitHubUser/$RepoName"
        } else {
            gh release create $Tag $ExePath `
                --repo "$GitHubUser/$RepoName" `
                --title "Farmaliz (BetaPrim) $Tag — TRIA & Havan Hibrit" `
                --notes "Otomatik gecis tarihi algilayicili, %100 salt-okunur EOS12 Havan Hibrit & TRIA kurulum paketi."
        }
    } else {
        Write-Warning "Kurulum .exe bulunamadi: $ExePath"
    }

    Write-Host "[3/3] GitHub Pages etkinlestiriliyor (main / root)..." -ForegroundColor Green
    try {
        gh api -X POST "repos/$GitHubUser/$RepoName/pages" -f "source[branch]=main" -f "source[path]=/" 2>$null | Out-Null
    } catch {}
    Write-Host "`nTAMAMLANDI! Web sitesi: https://$GitHubUser.github.io/$RepoName/" -ForegroundColor Cyan
    exit 0
}

# gh CLI yoksa standart git push + tarayicida 2 kolay sayfa ac
Write-Host "`n[1/2] Web sitesi dosyalari GitHub'a gonderiliyor (git push -u origin main)..." -ForegroundColor Yellow
Write-Host "Not: GitHub'da '$RepoName' deposunu henuz olusturmadiysaniz once https://github.com/new adresinden olusturun." -ForegroundColor Gray
git push -u origin main
if ($LASTEXITCODE -ne 0) {
    Write-Host "`nDepo henuz GitHub'da yok gibi gorunuyor. Yeni depo sayfasi tarayicida aciliyor..." -ForegroundColor Yellow
    Start-Process "https://github.com/new?name=$RepoName&visibility=public"
    Write-Host "Depoyu 'Create repository' ile olusturduktan sonra bu betigi tekrar calistirin." -ForegroundColor Cyan
    exit 1
}

Write-Host "`n[2/2] Web sitesi yuklendi! Simdi 270 MB .exe dosyasini Release'a eklemek ve Pages'i acmak icin sayfalar aciliyor:" -ForegroundColor Green
Write-Host "  • Release yukleme: https://github.com/$GitHubUser/$RepoName/releases/new?tag=$Tag"
Write-Host "  • Pages ayari    : https://github.com/$GitHubUser/$RepoName/settings/pages"
Write-Host "  • Kurulum dosyasi: $ExePath"
Start-Process "https://github.com/$GitHubUser/$RepoName/releases/new?tag=$Tag"
Start-Process "https://github.com/$GitHubUser/$RepoName/settings/pages"
if (Test-Path $ExePath) {
    Start-Process "explorer.exe" "/select,`"$ExePath`""
}
