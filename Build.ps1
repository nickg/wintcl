$ErrorActionPreference = "Stop"

$Url = "https://downloads.sourceforge.net/project/tcl/Tcl/9.0.4/tcl904-src.zip"
$ZipFile = "tcl904-src.zip"
$SourceDir = "tcl9.0.4"
$TcllibUrl = "https://core.tcl-lang.org/tcllib/uv/tcllib-2.0.zip"
$TcllibZipFile = "tcllib-2.0.zip"
$TcllibSourceDir = "tcllib-2.0"
$OutDir = "out"
$WinDir = Join-Path $SourceDir "win"

# 1. Download TCL if not already downloaded
if (-not (Test-Path $ZipFile)) {
    Write-Host "Downloading $ZipFile..."
    curl.exe -L -A "Wget/1.21.4" -o $ZipFile $Url
} else {
    Write-Host "$ZipFile already exists; skipping download."
}

# 2. Extract the zip if not already extracted
if (-not (Test-Path $SourceDir)) {
    Write-Host "Extracting $ZipFile..."
    Expand-Archive -Path $ZipFile -DestinationPath "." -Force
} else {
    Write-Host "$SourceDir already exists; skipping extraction."
}

# 3. Make out/ subdirectory
if (-not (Test-Path $OutDir)) {
    Write-Host "Creating $OutDir..."
    New-Item -ItemType Directory -Path $OutDir | Out-Null
} else {
    Write-Host "$OutDir already exists."
}

# 4. cd tcl904/win
Push-Location $WinDir

try {
    # 5. Build
    Write-Host "Building Tcl..."
    nmake -f makefile.vc MACHINE=AMD64 OPTS=noembed INSTALLDIR=..\..\out

    # 6. Install
    Write-Host "Installing Tcl..."
    nmake -f makefile.vc install MACHINE=AMD64 OPTS=noembed INSTALLDIR=..\..\out
}
finally {
    Pop-Location
}

if (-not (Test-Path $TcllibZipFile)) {
    Write-Host "Downloading $TcllibZipFile..."
    curl.exe -L -A "Wget/1.21.4" -o $TcllibZipFile $TcllibUrl
} else {
    Write-Host "$TcllibZipFile already exists; skipping download."
}

if (-not (Test-Path $TcllibSourceDir)) {
    Write-Host "Extracting $TcllibZipFile..."
    Expand-Archive -Path $TcllibZipFile -DestinationPath "." -Force
} else {
    Write-Host "$TcllibSourceDir already exists; skipping extraction."
}

.\out\bin\tclsh90.exe $TcllibSourceDir\installer.tcl `
    -no-gui `
    -no-wait `
    -pkg-path .\out\lib\tcl9.0 `
    -app-path .\out\bin `
    -example-path .\out\doc\tcllib\examples `
    -html-path .\out\doc\tcllib\html `
    -no-nroff
