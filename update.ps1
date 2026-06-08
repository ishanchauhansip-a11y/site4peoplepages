$files = Get-ChildItem -Path "c:\Site4people_allwebpages\pagesnaame" -Filter "*.html"
foreach ($file in $files) {
    $content = [System.IO.File]::ReadAllText($file.FullName)
    $modified = $false
    
    if (-not $content.Contains("family=Poppins")) {
        $content = $content -replace '<link href="https://fonts\.googleapis\.com/css2\?family=Inter', '<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">`n  <link href="https://fonts.googleapis.com/css2?family=Inter'
        $modified = $true
    }
    
    if ($content.Contains("'Playfair Display', serif;")) {
        $content = $content -replace '\.logo-text\s*\{[\s\S]*?\}', '.logo-text { font-family: ''Poppins'', sans-serif; font-size: 1.42rem; font-weight: 600; color: #ffffff; letter-spacing: -0.5px; }'
        $modified = $true
    }
    
    if ($modified) {
        [System.IO.File]::WriteAllText($file.FullName, $content)
    }
}
Write-Output "All HTML files updated successfully."
