$files = Get-ChildItem -Path "c:\Site4people_allwebpages\pagesnaame" -Filter "*.html"

$targetString = 'if (SCRIPT_URL === "https://script.google.com/macros/s/AKfycbxMSXV8pvvP8LaJPbAyRiz4nrdRJhz0OcWquTPQzRirE9Sqlyz7baepB2AF5I0Lh7PleQ/exec") {'
$replacementString = 'if (SCRIPT_URL === "YOUR_GOOGLE_APPS_SCRIPT_WEB_APP_URL") {'

$count = 0
foreach ($file in $files) {
    $content = Get-Content -Path $file.FullName -Raw
    if ($content.Contains($targetString)) {
        $content = $content.Replace($targetString, $replacementString)
        Set-Content -Path $file.FullName -Value $content -NoNewline
        $count++
    }
}

Write-Host "Successfully fixed validation condition in $count district pages."
