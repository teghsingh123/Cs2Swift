@echo off
rem Builds both programs. Needs the .NET 10 SDK; nothing is downloaded.
setlocal
cd /d "%~dp0"
dotnet publish src\cs2swift.csproj -c Release -o . --nologo -v q || exit /b 1
dotnet publish src\Cs2SwiftWindow.csproj -c Release -o . --nologo -v q || exit /b 1
echo Built cs2swift.exe and Cs2SwiftWindow.exe
