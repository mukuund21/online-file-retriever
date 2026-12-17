
# SendFileOnline One-Line File Retriever

$fpid = "315314bcf5d60efbc690b5403b09b11687d"

Write-Host "`n===== ONLINE FILE RETRIEVER =====" -ForegroundColor Cyan

$sid = (Read-Host "Enter the 6-character Share ID").Trim().ToUpper()

if ([string]::IsNullOrWhiteSpace($sid)) {
    Write-Host "Share ID cannot be empty." -ForegroundColor Red
    exit
}

$password = Read-Host "Enter password (press Enter if none)"

$body = @{
    sid      = $sid
    password = $password
} | ConvertTo-Json

try {
    Write-Host "`nFetching file information..." -ForegroundColor Yellow

    $result = Invoke-RestMethod `
        -Uri "https://www.sendfileonline.com/api/files/download?fpid=$fpid" `
        -Method Post `
        -ContentType "application/json" `
        -Body $body

    if (-not $result.files -or $result.files.Count -eq 0) {
        throw "No files found for this share."
    }

    $names = @($result.files | ForEach-Object { $_.name })

    Write-Host "Found $($names.Count) file(s)." -ForegroundColor Green

    $linkBody = @{
        sid      = $sid
        password = $password
        names    = $names
    } | ConvertTo-Json

    Write-Host "Generating download link(s)..." -ForegroundColor Yellow

    $links = Invoke-RestMethod `
        -Uri "https://www.sendfileonline.com/api/files/download/links?fpid=$fpid" `
        -Method Post `
        -ContentType "application/json" `
        -Body $linkBody

    foreach ($file in $links.downloadLinks) {
        $filename = [System.IO.Path]::GetFileName($file.name)

        Write-Host "Downloading $filename..." -ForegroundColor Yellow

        Invoke-WebRequest `
            -Uri $file.downloadLink `
            -OutFile (Join-Path (Get-Location).Path $filename)

        Write-Host "Downloaded: $filename" -ForegroundColor Green
    }

    Write-Host "`nAll downloads completed!" -ForegroundColor Cyan
}
catch {
    Write-Host "`nDownload failed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Check the Share ID, password, and file availability."
}
