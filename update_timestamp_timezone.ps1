$files = Get-ChildItem -Path "c:\Site4people_allwebpages\pagesnaame" -Filter "*.html"

$targetString = 'timestamp: new Date().toISOString()'
$replacementString = 'timestamp: new Date().toLocaleString("en-US", { timeZone: "Asia/Kolkata" })'

$count = 0
foreach ($file in $files) {
    $content = Get-Content -Path $file.FullName -Raw
    if ($content.Contains($targetString)) {
        $content = $content.Replace($targetString, $replacementString)
        Set-Content -Path $file.FullName -Value $content -NoNewline
        $count++
    }
}

Write-Host "Successfully updated timestamp to Indian Standard Time (IST) in $count files."
