$files = Get-ChildItem -Path "c:\Site4people_allwebpages\pagesnaame" -Filter "*.html"
$placeholder = '"YOUR_GOOGLE_APPS_SCRIPT_WEB_APP_URL"'
$realUrl = '"https://script.google.com/macros/s/AKfycbxMSXV8pvvP8LaJPbAyRiz4nrdRJhz0OcWquTPQzRirE9Sqlyz7baepB2AF5I0Lh7PleQ/exec"'

foreach ($file in $files) {
    if ($file.Name -eq "index.html") { continue }
    
    $content = [System.IO.File]::ReadAllText($file.FullName)
    if ($content.Contains($placeholder)) {
        $content = $content.Replace($placeholder, $realUrl)
        [System.IO.File]::WriteAllText($file.FullName, $content)
    }
}
Write-Output "All district files updated with the real URL."
