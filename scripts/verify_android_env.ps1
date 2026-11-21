param([switch]$AllCases)
$ErrorActionPreference = 'Stop'
$projectPath = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$envPath = Join-Path $projectPath '.env'
$originalBytes = [IO.File]::ReadAllBytes($envPath)
$originalText = [Text.Encoding]::UTF8.GetString($originalBytes)
$cases = @('APP_ALLOW_HTTP="true" # temporary LAN')
if ($AllCases) {
    $cases += @("APP_ALLOW_HTTP='true'", 'APP_ALLOW_HTTP=true # temporary LAN', 'APP_ALLOW_HTTP=false')
}
Push-Location (Join-Path $projectPath 'android')
try {
    foreach ($entry in $cases) {
        $updatedText = [regex]::Replace($originalText, '(?m)^APP_ALLOW_HTTP=.*$', $entry)
        [IO.File]::WriteAllText($envPath, $updatedText, [Text.UTF8Encoding]::new($false))
        & .\gradlew :app:processReleaseMainManifest --console=plain
        if ($LASTEXITCODE -ne 0) { throw 'Release manifest build failed.' }
        $manifestPath = Join-Path $projectPath 'build\app\intermediates\merged_manifest\release\processReleaseMainManifest\AndroidManifest.xml'
        [xml]$manifest = [IO.File]::ReadAllText($manifestPath)
        $actual = $manifest.manifest.application.GetAttribute('usesCleartextTraffic', 'http://schemas.android.com/apk/res/android')
        $expected = if ($entry -eq 'APP_ALLOW_HTTP=false') { 'false' } else { 'true' }
        if ($actual -ne $expected) { throw "Android env mismatch: $entry; expected $expected, got $actual" }
        Write-Output "PASS: $entry -> usesCleartextTraffic=$actual"
    }
} finally {
    [IO.File]::WriteAllBytes($envPath, $originalBytes)
    Pop-Location
}
