$fullPath = "path/to/profile"

$literalPath = "\\?\$fullpath"
takeown /F $fullPath /R /D Y
icacls $fullPath /grant:r "$($env:USERNAME):(F)" /T /C
Remove-Item -Recurse $literalPath -Force -ErrorAction SilentlyContinue
