param(
    [Parameter(Mandatory = $true)][string]$ProjectPath,
    [string]$GodotPath = 'Godot_v4.7.2-stable_win64_console.exe',
    [string]$OutputPath = (Join-Path $PSScriptRoot ('results-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))),
    [switch]$Full, # playtime_measure + traversal_bot_audit
    [switch]$IncludeLegacy # docs/gelistirme/audit.gd (v0.10.1) senaryolari; v3 oncesi, seal/ending_touch artik guncel degil (AUDIT_TIMEOUT)
)
$ErrorActionPreference = 'Stop'
$source = (Resolve-Path -LiteralPath $ProjectPath).Path
if (-not (Test-Path -LiteralPath (Join-Path $source 'project.godot'))) { throw 'Godot projesi bulunamadi.' }
$engine = (Get-Command $GodotPath -ErrorAction Stop).Source

# Godot ciktisini UTF-8 log dosyasina yazar. `*>` PS 5.1'de UTF-16 uretir ve stderr satirlarini
# NativeCommandError olarak sarar; burada her satir duz metne cevrilir. Cikis kodu $LASTEXITCODE'da kalir.
function Invoke-GodotLogged {
    param([string]$LogPath, [string[]]$GodotArgs)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        & $engine @GodotArgs 2>&1 | ForEach-Object { [string]$_ } | Out-File -LiteralPath $LogPath -Encoding utf8
    } finally { $ErrorActionPreference = $prev }
}
$auditId = [Guid]::NewGuid().ToString('N')
$work = Join-Path ([IO.Path]::GetTempPath()) ('TorimonAudit-' + $auditId)
$null = New-Item -ItemType Directory -Path $work
$null = New-Item -ItemType Directory -Path $OutputPath -Force
$output = (Resolve-Path -LiteralPath $OutputPath).Path
foreach ($folder in @('assets', 'scenes', 'scripts', 'themes', 'data', 'android')) {
    if ($folder -eq 'android' -and -not (Test-Path -LiteralPath (Join-Path $source $folder))) { continue }
    Copy-Item -LiteralPath (Join-Path $source $folder) -Destination $work -Recurse
}
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'audit.gd') -Destination $work
# e2e_runner export/belge kontrolleri icin kok ve taşınan belgeler
if (Test-Path -LiteralPath (Join-Path $source 'export_presets.cfg')) {
    Copy-Item -LiteralPath (Join-Path $source 'export_presets.cfg') -Destination $work
}
foreach ($rel in @('docs\reference\PROJECT.md','docs\testing\TEST_INFRA.md','docs\testing\TEST_READY.md','docs\specs\ENEMY_LORE_ART_BIBLE.md')) {
    $srcFile = Join-Path $source $rel
    if (Test-Path -LiteralPath $srcFile) {
        $dstFile = Join-Path $work $rel
        $null = New-Item -ItemType Directory -Path (Split-Path -Parent $dstFile) -Force
        Copy-Item -LiteralPath $srcFile -Destination $dstFile
    }
}
$originalConfig = [IO.File]::ReadAllText((Join-Path $source 'project.godot'))
$isolatedConfig = [regex]::Replace($originalConfig, 'config/name="[^"]*"', ('config/name="TorimonAudit_' + $auditId + '"'))
[IO.File]::WriteAllText((Join-Path $work 'project.godot'), $isolatedConfig, [Text.UTF8Encoding]::new($false))
$oldCase = $env:TORIMON_AUDIT_CASE
$oldSmoke = $env:TORIMON_SMOKE
$oldTest = $env:TORIMON_TEST
$oldTitle = $env:TORIMON_FORCE_TITLE
$records = @()
# Discover audits from the isolated copy. Keep the milestone suites with nonstandard names.
$devAudits = @(Get-ChildItem -LiteralPath (Join-Path $work 'scripts/dev') -File -Filter '*.gd' |
    Where-Object {
        ($_.Name -like '*_audit.gd' -or $_.Name -like 'stress_*.gd') -and
        $_.Name -ne 'traversal_bot_audit.gd'
    } | Sort-Object Name | ForEach-Object { $_.BaseName })
$devAudits += @(
    'm1_forensic_auditor_suite', 'm1_stress_challenger2',
    'm2_adversarial_forensic_suite', 'm2_challenger1_stress', 'audio_probe', 'e2e_runner'
)
if ($Full) { $devAudits += @('playtime_measure', 'traversal_bot_audit') }
# Case-sensitive: corrupt-save fixtures intentionally log "JSON parse error".
$failurePattern = 'SCRIPT ERROR|Parse Error|FAILURES=[1-9]|failures=[1-9]|(?:^|\s|\])FAIL(?:\s|\[|$)'
$devRecords = @()
try {
    # Godot stderr (ornegin import uyarilari) PowerShell 5.1'de NativeCommandError olmasin; sonuc $LASTEXITCODE ile denetlenir.
    $ErrorActionPreference = 'Continue'
    $env:TORIMON_SMOKE = $null
    Invoke-GodotLogged -LogPath (Join-Path $output 'import.log') -GodotArgs @('--headless', '--editor', '--path', $work, '--import', '--quit')
    # Ilk import bazen font/ses cikti dosyalarini yazmadan biter (fontdata yok -> tum denetimler yuklenemez); ikinci gecis ucuzdur.
    Invoke-GodotLogged -LogPath (Join-Path $output 'import2.log') -GodotArgs @('--headless', '--editor', '--path', $work, '--import', '--quit')
    # Temiz kopyada ilk import font/ses icin hata kodu donebilir; senaryolar kendi sonucunu dogrular, kod yalniz uyari.
    if ($LASTEXITCODE -ne 0) { Write-Warning 'Import sifirdan olmayan cikis kodu dondu (import.log); senaryolar yine de calistirilacak.' }
    if ($IncludeLegacy) {
    foreach ($case in @('baseline','save_write','save_read','death','seal','core_corpse','trim','ending_touch','bad_attacks','plate_chain')) {
        # Every fixture has its own user data. The two save cases share one namespace.
        $namespace = if ($case -in @('save_write','save_read')) { 'save' } else { $case }
        $caseConfig = [regex]::Replace($originalConfig, 'config/name="[^"]*"', ('config/name="TorimonAudit_' + $auditId + '_' + $namespace + '"'))
        [IO.File]::WriteAllText((Join-Path $work 'project.godot'), $caseConfig, [Text.UTF8Encoding]::new($false))
        $env:TORIMON_AUDIT_CASE = $case
        Invoke-GodotLogged -LogPath (Join-Path $output ($case + '.log')) -GodotArgs @('--headless', '--path', $work, '--script', 'res://audit.gd')
        $resultFile = Join-Path $work ('audit_' + $case + '.json')
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $resultFile)) { throw "Senaryo calismadi: $case" }
        Copy-Item -LiteralPath $resultFile -Destination $output
        $records += Get-Content -LiteralPath $resultFile -Raw | ConvertFrom-Json
    }
    }
    # --- v3 dev denetimleri (izole kopya, TORIMON_TEST=1) ---
    $env:TORIMON_TEST = '1'
    foreach ($a in $devAudits) {
        # Keep existing dev_<name>.log and summary names for *_audit.gd consumers.
        $name = $a -replace '_audit$', ''
        $ns = if ($a -eq 'e2e_runner') { 'dev_e2e' } else { 'dev_' + $name }
        $devConfig = [regex]::Replace($originalConfig, 'config/name="[^"]*"', ('config/name="TorimonAudit_' + $auditId + '_' + $ns + '"'))
        [IO.File]::WriteAllText((Join-Path $work 'project.godot'), $devConfig, [Text.UTF8Encoding]::new($false))
        $env:TORIMON_FORCE_TITLE = if ($a -eq 'start_flow_audit') { '1' } else { $null }
        $log = Join-Path $output ($ns + '.log')
        Invoke-GodotLogged -LogPath $log -GodotArgs @('--headless', '--path', $work, '--script', ("res://scripts/dev/{0}.gd" -f $a))
        $code = $LASTEXITCODE
        $text = Get-Content -LiteralPath $log -Raw -Encoding UTF8
        $pass = ([regex]::Matches($text, '\bPASS\b')).Count
        $fail = ([regex]::Matches($text, $failurePattern)).Count
        $devRecords += [pscustomobject]@{ audit = $name; exit_code = $code; pass_lines = $pass; fail_lines = $fail; passed = ($code -eq 0 -and $fail -eq 0) }
    }
    $env:TORIMON_FORCE_TITLE = $null
    $env:TORIMON_SMOKE = '1'
    $smokeLog = Join-Path $output 'dev_smoke.log'
    Invoke-GodotLogged -LogPath $smokeLog -GodotArgs @('--headless', '--path', $work)
    $code = $LASTEXITCODE
    $fail = ([regex]::Matches((Get-Content -LiteralPath $smokeLog -Raw -Encoding UTF8), $failurePattern)).Count
    $devRecords += [pscustomobject]@{ audit = 'faz67_smoke'; exit_code = $code; pass_lines = 0; fail_lines = $fail; passed = ($code -eq 0 -and $fail -eq 0) }
    $env:TORIMON_SMOKE = $null
    $devFailed = @($devRecords | Where-Object { -not $_.passed })
    $devRecords | Format-Table -AutoSize | Out-String | Write-Output
    $checks = @($records | ForEach-Object { $_.results })
    $failed = @($checks | Where-Object { -not $_.passed })
    $summary = [ordered]@{ cases = $records.Count; checks = $checks.Count; passed = $checks.Count - $failed.Count; failed = $failed.Count; dev_audits = $devRecords.Count; dev_failed = $devFailed.Count; isolated_project = $work; records = $records; dev_records = $devRecords }
    $summary | ConvertTo-Json -Depth 20 | Set-Content -LiteralPath (Join-Path $output 'summary.json') -Encoding utf8
    Write-Output ("{0} senaryo, {1} kontrol, {2} basarili, {3} basarisiz. Sonuclar: {4}" -f $records.Count,$checks.Count,($checks.Count-$failed.Count),$failed.Count,$output)
    Write-Output 'Bunlar mevcut surumun davranis kontrolleridir; fixture ile gecen final, dogal oyun rotasini kanitlamaz.'
    Write-Output ("{0} dev denetimi, {1} basarisiz." -f $devRecords.Count, $devFailed.Count)
    if ($failed.Count -gt 0 -or $devFailed.Count -gt 0) { exit 1 }
} finally {
    $env:TORIMON_AUDIT_CASE = $oldCase
    $env:TORIMON_SMOKE = $oldSmoke
    $env:TORIMON_TEST = $oldTest
    $env:TORIMON_FORCE_TITLE = $oldTitle
}
