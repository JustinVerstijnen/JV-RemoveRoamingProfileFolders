# Make sure to run PowerShell as administrator
$fullPath = "D:\Path\To\Profiles"
$literalPath = "\\?\$fullPath"
$emptydir = "C:\JVEmptyDir"

try {
    if (-not (Test-Path -LiteralPath $emptydir)) {
        New-Item -ItemType Directory $emptydir
        Write-Host "The empty directory does not exist: $emptydir. Creating it now to make the script fully work."
        return
    }

    takeown /F $fullPath /R /D Y
    icacls $literalPath /grant:r "$($env:USERNAME):(F)" /T /C

    attrib -R -S -H "$fullPath\*" /S /D

    Remove-Item -LiteralPath $literalPath -Force -Recurse -ErrorAction Stop -Verbose

    if (Test-Path -LiteralPath $literalPath) {
        Write-Warning "The folder still exists after Remove-Item. Running robocopy fallback."

        robocopy $emptydir $literalPath /MIR /XJ /R:0 /W:0 /COPY:DAT /DCOPY:DAT /PURGE

        Remove-Item -LiteralPath $literalPath -Force -Recurse -ErrorAction SilentlyContinue -Verbose
    }
}
catch {
    Write-Warning "An error occurred: $($_.Exception.Message)"
    Write-Warning "Running robocopy fallback to force the action."

    robocopy $emptydir $fullPath /MIR /XJ /R:0 /W:0 /COPY:DAT /DCOPY:DAT /PURGE
    Write-Warning "Removing the top level folder after cleaning the folder with the fallback commands...."
    Remove-Item -LiteralPath $literalPath -Force -Recurse -ErrorAction SilentlyContinue
}

Write-Host "Cleaning up the temporary empty directory."
Remove-Item $emptydir -Force -ErrorAction SilentlyContinue
