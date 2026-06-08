$pagesDir = "c:\Site4people_allwebpages\pagesnaame"
$files = Get-ChildItem -Path $pagesDir -Filter *.html
$results = @()

foreach ($file in $files) {
    $name = $file.Name
    if ($name -eq "index.html" -or $name -eq "districts_index.html" -or $name -eq "districts_index - Copy.html" -or $name -eq "index - Copy.html") {
        continue
    }
    
    $content = Get-Content -Path $file.FullName -Raw
    
    # Extract Title
    $title = ""
    if ($content -match '(?i)<title>(.*?)</title>') {
        $title = $Matches[1].Trim()
    }
    
    # Extract State (addressRegion)
    $state = ""
    if ($content -match '(?i)"addressRegion"\s*:\s*"(.*?)"') {
        $state = $Matches[1].Trim()
    }
    
    # Extract District (addressLocality)
    $district = ""
    if ($content -match '(?i)"addressLocality"\s*:\s*"(.*?)"') {
        $district = $Matches[1].Trim()
    }
    
    # If state is still empty, try to match geo.region
    if ([string]::IsNullOrEmpty($state)) {
        if ($content -match '(?i)name="geo.region"\s*content="IN-(.*?)"') {
            $stateCode = $Matches[1].Trim()
            if ($stateCode -eq "MP") { $state = "Madhya Pradesh" }
            elseif ($stateCode -eq "BR") { $state = "Bihar" }
            elseif ($stateCode -eq "CG") { $state = "Chhattisgarh" }
            elseif ($stateCode -eq "UP") { $state = "Uttar Pradesh" }
            elseif ($stateCode -eq "HR") { $state = "Haryana" }
            elseif ($stateCode -eq "PB") { $state = "Punjab" }
            elseif ($stateCode -eq "RJ") { $state = "Rajasthan" }
            elseif ($stateCode -eq "GJ") { $state = "Gujarat" }
            elseif ($stateCode -eq "MH") { $state = "Maharashtra" }
            elseif ($stateCode -eq "WB") { $state = "West Bengal" }
            elseif ($stateCode -eq "KA") { $state = "Karnataka" }
            elseif ($stateCode -eq "TN") { $state = "Tamil Nadu" }
            elseif ($stateCode -eq "KL") { $state = "Kerala" }
            elseif ($stateCode -eq "AP") { $state = "Andhra Pradesh" }
            elseif ($stateCode -eq "TS") { $state = "Telangana" }
            elseif ($stateCode -eq "OD") { $state = "Odisha" }
            elseif ($stateCode -eq "JH") { $state = "Jharkhand" }
            elseif ($stateCode -eq "AS") { $state = "Assam" }
            elseif ($stateCode -eq "TR") { $state = "Tripura" }
            elseif ($stateCode -eq "ML") { $state = "Meghalaya" }
            elseif ($stateCode -eq "MZ") { $state = "Mizoram" }
            elseif ($stateCode -eq "NL") { $state = "Nagaland" }
            elseif ($stateCode -eq "MN") { $state = "Manipur" }
            elseif ($stateCode -eq "SK") { $state = "Sikkim" }
            elseif ($stateCode -eq "HP") { $state = "Himachal Pradesh" }
            elseif ($stateCode -eq "UK" -or $stateCode -eq "UA") { $state = "Uttarakhand" }
            elseif ($stateCode -eq "JK") { $state = "Jammu & Kashmir" }
            elseif ($stateCode -eq "DL") { $state = "Delhi" }
            elseif ($stateCode -eq "GA") { $state = "Goa" }
            elseif ($stateCode -eq "PY") { $state = "Puducherry" }
            elseif ($stateCode -eq "AN") { $state = "Andaman & Nicobar" }
            elseif ($stateCode -eq "LD") { $state = "Lakshadweep" }
            elseif ($stateCode -eq "DN" -or $stateCode -eq "DD") { $state = "Dadra & Nagar Haveli and Daman & Diu" }
            else { $state = $stateCode }
        }
    }
    
    # If district or state is empty, try to get from Title or filename
    if ([string]::IsNullOrEmpty($district)) {
        if ($title -match '(?i)^(.*?)\s+Jobs') {
            $district = $Matches[1].Trim()
        } else {
            # fallback to clean filename
            $district = $file.BaseName -replace '(?i)rj$', '' -replace '(?i)pb$', '' -replace '(?i)tn$', '' -replace '(?i)ap$', '' -replace '(?i)sk$', '' -replace '(?i)as$', ''
            $district = $district -replace '([A-Z])', ' $1'
            $district = $district.Trim()
        }
    }
    
    # Extract Pincode
    $pincode = ""
    if ($content -match '(?i)"postalCode"\s*:\s*"(.*?)"') {
        $pincode = $Matches[1].Trim()
    }
    
    # If pincode not found in JSON-LD, look for any 6-digit number in the text that could be a pin
    if ([string]::IsNullOrEmpty($pincode)) {
        # Let's check for standard patterns like "pin code 123456" or "pincode 123456" or just a 6 digit number near postal/address
        if ($content -match '(?i)pin\s*code\s*:?\s*(\d{6})') {
            $pincode = $Matches[1].Trim()
        } elseif ($content -match '(?i)pincode\s*:?\s*(\d{6})') {
            $pincode = $Matches[1].Trim()
        }
    }
    
    $results += [PSCustomObject]@{
        fileName = $file.Name
        title = $title
        district = $district
        state = $state
        pincode = $pincode
    }
}

$results | ConvertTo-Json -Depth 5 | Out-File -FilePath "c:\Site4people_allwebpages\pages_db.json" -Encoding utf8
Write-Output "Extracted $($results.Count) files."
