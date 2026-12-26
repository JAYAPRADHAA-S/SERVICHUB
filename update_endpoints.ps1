param (
    [Parameter(Mandatory=$true)]
    [string]$NgrokUrl
)

# Clean ngrok URL (remove trailing slash or /api suffix if entered by mistake)
$NgrokUrl = $NgrokUrl.TrimEnd('/')
if ($NgrokUrl.EndsWith("/api")) {
    $NgrokUrl = $NgrokUrl.Substring(0, $NgrokUrl.Length - 4)
}

$NewBaseUrl = "$NgrokUrl/api"
Write-Host "`nSetting Base URL to: " -NoNewline
Write-Host $NewBaseUrl -ForegroundColor Green

# Define files to update
$Files = @(
    "d:\projects\servicehub\provider_app\lib\services\api_service.dart",
    "d:\projects\servicehub\provider_app\lib\services\auth_service.dart",
    "d:\projects\servicehub\seeker_app\lib\services\api_service.dart",
    "d:\projects\servicehub\seeker_app\lib\services\auth_service.dart",
    "d:\projects\servicehub\admin_dashboard\lib\services\api_service.dart"
)

$UpdatedCount = 0

foreach ($File in $Files) {
    if (Test-Path $File) {
        $Content = Get-Content $File -Raw
        
        # Matches: static const String baseUrl = '...';
        # OR: static const baseUrl = '...';
        # Regex captures both 'baseUrl = ' and its value inside single quotes
        $Pattern = "(static\s+const\s+(?:String\s+)?baseUrl\s*=\s*')[^']+'"
        
        if ($Content -match $Pattern) {
            $NewContent = $Content -replace $Pattern, "`$1$NewBaseUrl'"
            Set-Content $File $NewContent -NoNewline
            Write-Host " [✓] Updated endpoint: " -NoNewline -ForegroundColor Green
            Write-Host (Split-Path $File -Leaf) -ForegroundColor Cyan
            $UpdatedCount++
        } else {
            Write-Host " [!] Found file but no baseUrl pattern matched: " -NoNewline -ForegroundColor Yellow
            Write-Host (Split-Path $File -Leaf)
        }
    } else {
        Write-Host " [✗] File not found: " -NoNewline -ForegroundColor Red
        Write-Host $File
    }
}

Write-Host "`nFinished! Updated $UpdatedCount files successfully.`n" -ForegroundColor Green
