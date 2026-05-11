# Make sure to run PowerShell as administrator to make the script work
$fullPath = "D:\Profiles\luite.weijs.V6"
$literalPath = "\\?\$fullpath"

takeown /F $fullPath /R /D Y
icacls $literalPath /grant:r "$($env:USERNAME):(F)" /T /C
Remove-Item -Recurse $literalPath -Force -ErrorAction SilentlyContinue

# If above doesn't work:
# robocopy C:\Empty $fullPath /MIR /XJ
