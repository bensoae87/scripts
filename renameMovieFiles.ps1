
# ============================================
# Movie File Organizer
# Creates Title (YEAR) folders and moves movies
# ============================================

$Preview = $true

# Supported video extensions
$VideoExtensions = @(
    ".mkv",
    ".mp4",
    ".avi",
    ".mov",
    ".m4v",
    ".wmv",
    ".mpg",
    ".mpeg",
    ".ts",
    ".webm"
)

Write-Host "`n===== MOVIE FILE ORGANIZER =====" -ForegroundColor Cyan

Get-ChildItem -File | Where-Object {
    $VideoExtensions -contains $_.Extension.ToLower()
} | ForEach-Object {

    $File = $_
    $BaseName = $File.BaseName

    # Find movie title and four-digit year
    if ($BaseName -match '^(?<Title>.+?)[ ._-]*[\(\[]?(?<Year>(?:19|20)\d{2})[\)\]]?(?=$|[ ._-])') {

        $Title = $Matches['Title']
        $Year = $Matches['Year']

        # Clean up movie title
        $Title = $Title -replace '[._]+', ' '
        $Title = $Title -replace '\s+', ' '
        $Title = $Title.Trim(' ', '.', '-', '_')

        # Build destination folder
        $FolderName = "$Title ($Year)"
        $Destination = Join-Path $File.DirectoryName $FolderName

        # Destination file path
        $DestinationFile = Join-Path $Destination $File.Name

        Write-Host "`nMovie: $($File.Name)" -ForegroundColor White
        Write-Host "Folder: $FolderName" -ForegroundColor Green

        if (Test-Path -LiteralPath $DestinationFile) {
            Write-Host "SKIPPED: File already exists in destination." -ForegroundColor Yellow
        }
        elseif ($Preview) {
            Write-Host "PREVIEW: Would create folder and move file." -ForegroundColor Cyan
        }
        else {
            if (-not (Test-Path -LiteralPath $Destination)) {
                New-Item -ItemType Directory -Path $Destination | Out-Null
            }

            Move-Item -LiteralPath $File.FullName -Destination $Destination

            Write-Host "MOVED SUCCESSFULLY" -ForegroundColor Green
        }

    }
    else {
        Write-Host "SKIPPED: No recognizable year - $($File.Name)" -ForegroundColor Yellow
    }
}

Write-Host "`n===== COMPLETE =====" -ForegroundColor Cyan
