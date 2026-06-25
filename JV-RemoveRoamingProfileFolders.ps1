# Make sure to run PowerShell as administrator
$fullPath = "D:\Path\To\Profiles"
$literalPath = "\\?\$fullPath"
$emptydir = "C:\JVEmptyDir"

try {
    # Basic safety check
    if ([string]::IsNullOrWhiteSpace($fullPath) -or $fullPath -match '^[a-zA-Z]:\\?$') {
        throw "The path is empty or points to a drive root. Aborting for safety."
    }

    if (-not (Test-Path -LiteralPath $emptydir)) {
        Write-Host "The empty directory does not exist: $emptydir. Creating it now."
        New-Item -ItemType Directory -Path $emptydir -Force | Out-Null
    }
    else {
        # Make sure the empty directory is actually empty
        Get-ChildItem -LiteralPath $emptydir -Force -ErrorAction SilentlyContinue | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue
    }

    Write-Host "Taking ownership of: $fullPath"
    takeown /F "$fullPath" /R /D Y

    Write-Host "Granting full control to current user."
    icacls "$literalPath" /grant:r "$($env:USERDOMAIN)\$($env:USERNAME):(F)" /T /C

    Write-Host "Removing read-only, system and hidden attributes."
    attrib -R -S -H "$fullPath\*" /S /D

    Write-Host "Trying normal Remove-Item."
    Remove-Item -LiteralPath $literalPath -Force -Recurse -ErrorAction Stop -Verbose

    if (Test-Path -LiteralPath $literalPath) {
        Write-Warning "The folder still exists after Remove-Item. Running robocopy fallback."

        robocopy "$emptydir" "$literalPath" /MIR /XJ /R:0 /W:0 /COPY:DAT /DCOPY:DAT /PURGE

        Write-Warning "Trying to remove the top level folder after robocopy fallback."
        Remove-Item -LiteralPath $literalPath -Force -Recurse -ErrorAction SilentlyContinue -Verbose
    }

    # Final hard delete action
    if (Test-Path -LiteralPath $literalPath) {
        Write-Warning "The folder still exists. Running final rmdir fallback."
        cmd.exe /c "rmdir /s /q `"$literalPath`""
    }

    if (Test-Path -LiteralPath $literalPath) {
        Write-Warning "The folder still exists after all delete actions: $fullPath"
    }
    else {
        Write-Host "Folder successfully removed: $fullPath"
    }
}
catch {
    Write-Warning "An error occurred: $($_.Exception.Message)"
    Write-Warning "Running robocopy fallback to force the action."

    robocopy "$emptydir" "$literalPath" /MIR /XJ /R:0 /W:0 /COPY:DAT /DCOPY:DAT /PURGE

    Write-Warning "Removing the top level folder after cleaning the folder with the fallback commands."
    Remove-Item -LiteralPath $literalPath -Force -Recurse -ErrorAction SilentlyContinue -Verbose

    # Final hard delete action in catch block as well
    if (Test-Path -LiteralPath $literalPath) {
        Write-Warning "The folder still exists. Running final rmdir fallback."
        cmd.exe /c "rmdir /s /q `"$literalPath`""
    }

    if (Test-Path -LiteralPath $literalPath) {
        Write-Warning "The folder still exists after all delete actions: $fullPath"
    }
    else {
        Write-Host "Folder successfully removed: $fullPath"
    }
}
finally {
    Write-Host "Cleaning up the temporary empty directory."
    Remove-Item -LiteralPath $emptydir -Force -Recurse -ErrorAction SilentlyContinue
}
