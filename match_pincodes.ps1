$pagesDbPath = "c:\Site4people_allwebpages\pages_db.json"
$pincodesPath = "c:\Site4people_allwebpages\pincodes.json"

if (-not (Test-Path -Path $pincodesPath)) {
    Write-Error "pincodes.json not found!"
    exit
}

Write-Output "Reading pages_db.json..."
$pages = Get-Content -Path $pagesDbPath -Raw | ConvertFrom-Json
Write-Output "Reading pincodes.json (this may take a few seconds due to 18MB size)..."
$pinData = Get-Content -Path $pincodesPath -Raw | ConvertFrom-Json

Write-Output "Mapping pincodes to district names..."
$pinDict = @{}
foreach ($item in $pinData) {
    if ($null -eq $item.districtName) { continue }
    $dName = $item.districtName.Trim().ToLower()
    $pin = $item.pincode
    if (-not $pinDict.ContainsKey($dName)) {
        $pinDict[$dName] = [System.Collections.Generic.HashSet[string]]::new()
    }
    $pinDict[$dName].Add([string]$pin) | Out-Null
}

Write-Output "Loaded $($pinDict.Count) districts from pincode database."

$matchedCount = 0
foreach ($page in $pages) {
    $cleanName = $page.district.Trim().ToLower()
    $pins = $null
    
    # Try exact match
    if ($pinDict.ContainsKey($cleanName)) {
        $pins = $pinDict[$cleanName]
    } else {
        # Try removing spaces
        $noSpaces = $cleanName -replace '\s+', ''
        # Try stripping state suffixes or common abbreviations if any
        $cleanNameFuzzy = $cleanName -replace 'rj$', '' -replace 'pb$', '' -replace 'tn$', '' -replace 'ap$', '' -replace 'sk$', '' -replace 'as$', '' -replace 'mp$', '' -replace 'up$', '' -replace 'br$', ''
        $cleanNameFuzzy = $cleanNameFuzzy.Trim()
        $noSpacesFuzzy = $cleanNameFuzzy -replace '\s+', ''
        
        foreach ($key in $pinDict.Keys) {
            $keyNoSpaces = $key -replace '\s+', ''
            if ($noSpaces -eq $keyNoSpaces -or $noSpacesFuzzy -eq $keyNoSpaces -or $cleanNameFuzzy -eq $key -or $key -like "*$cleanNameFuzzy*" -or $cleanNameFuzzy -like "*$key*") {
                $pins = $pinDict[$key]
                break
            }
        }
    }
    
    if ($pins -ne $null) {
        $pinArray = [string[]]($pins)
        [System.Array]::Sort($pinArray)
        
        # Take a subset of 8 pincodes to keep the payload size reasonable
        $selectedPins = @()
        if ($pinArray.Count -le 8) {
            $selectedPins = $pinArray
        } else {
            for ($i = 0; $i -lt 8; $i++) {
                $selectedPins += $pinArray[$i]
            }
        }
        
        $page.pincode = $selectedPins -join ", "
        $matchedCount++
    } else {
        # Fallback pincode prefixes based on state if no match
        $state = $page.state.ToLower()
        if ($state -eq "bihar") { $page.pincode = "800001" }
        elseif ($state -eq "chhattisgarh") { $page.pincode = "490001" }
        elseif ($state -eq "madhya pradesh") { $page.pincode = "450001" }
        elseif ($state -eq "uttar pradesh") { $page.pincode = "226001" }
        elseif ($state -eq "rajasthan") { $page.pincode = "302001" }
        elseif ($state -eq "gujarat") { $page.pincode = "380001" }
        elseif ($state -eq "maharashtra") { $page.pincode = "400001" }
        elseif ($state -eq "punjab") { $page.pincode = "140001" }
        elseif ($state -eq "haryana") { $page.pincode = "120001" }
        elseif ($state -eq "tamil nadu") { $page.pincode = "600001" }
        elseif ($state -eq "karnataka") { $page.pincode = "560001" }
        elseif ($state -eq "kerala") { $page.pincode = "670001" }
        elseif ($state -eq "west bengal") { $page.pincode = "700001" }
        elseif ($state -eq "odisha") { $page.pincode = "750001" }
        elseif ($state -eq "assam") { $page.pincode = "781001" }
        else { $page.pincode = "" }
    }
}

# Save updated pages_db.json
$pages | ConvertTo-Json -Depth 5 | Out-File -FilePath $pagesDbPath -Encoding utf8
Write-Output "Matched $matchedCount of $($pages.Count) pages. Saved updated pages_db.json."
