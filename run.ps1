$ErrorActionPreference = "Stop"

$projectDir = "c:\Users\bhagy\OneDrive\Desktop\HotelReservationSystem"
$libDir = "$projectDir\WebContent\WEB-INF\lib"
$classesDir = "$projectDir\WebContent\WEB-INF\classes"

Write-Host "Creating necessary directories..."
if (-not (Test-Path $libDir)) { New-Item -ItemType Directory -Force -Path $libDir }
if (-not (Test-Path $classesDir)) { New-Item -ItemType Directory -Force -Path $classesDir }

Write-Host "Downloading dependencies..."
$h2Jar = "$libDir\h2-2.1.214.jar"
if (-not (Test-Path $h2Jar)) {
    Invoke-WebRequest -Uri "https://repo1.maven.org/maven2/com/h2database/h2/2.1.214/h2-2.1.214.jar" -OutFile $h2Jar
}
$servletJar = "$libDir\javax.servlet-api-4.0.1.jar"
if (-not (Test-Path $servletJar)) {
    Invoke-WebRequest -Uri "https://repo1.maven.org/maven2/javax/servlet/javax.servlet-api/4.0.1/javax.servlet-api-4.0.1.jar" -OutFile $servletJar
}

Write-Host "Compiling Java files..."
Set-Location $projectDir
$javaFiles = Get-ChildItem -Path src -Recurse -Filter *.java | Select-Object -ExpandProperty FullName
if ($javaFiles.Count -eq 0) {
    Write-Host "No Java files found!"
} else {
    $classpath = "$servletJar;$h2Jar"
    $javacArgs = @("-d", $classesDir, "-cp", $classpath) + $javaFiles
    & javac $javacArgs
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Compilation failed."
    }
}

Write-Host "Setting up embedded Tomcat runner (using Tomcat 9)..."
$tomcatDir = "$projectDir\tomcat"
if (-not (Test-Path $tomcatDir)) {
    Write-Host "Downloading Tomcat..."
    Invoke-WebRequest -Uri "https://archive.apache.org/dist/tomcat/tomcat-9/v9.0.84/bin/apache-tomcat-9.0.84.zip" -OutFile "$projectDir\tomcat.zip"
    Expand-Archive -Path "$projectDir\tomcat.zip" -DestinationPath $projectDir -Force
    Rename-Item -Path "$projectDir\apache-tomcat-9.0.84" -NewName "tomcat"
    Remove-Item "$projectDir\tomcat.zip"
}

Write-Host "Deploying application to Tomcat..."
$webappsDir = "$tomcatDir\webapps\ROOT"
New-Item -ItemType Directory -Force -Path $webappsDir | Out-Null
robocopy "$projectDir\WebContent" "$webappsDir" /E /XF h2-2.1.214.jar > $null
if ($LASTEXITCODE -ge 8) { throw "Deployment copy failed." }

Write-Host "Starting Tomcat Server at port 8080..."
Start-Process -FilePath "$tomcatDir\bin\startup.bat" -WindowStyle Normal -WorkingDirectory "$tomcatDir\bin"

Write-Host "Wait 5 seconds for server to start, then opening browser..."
Start-Sleep -Seconds 5
Start-Process "http://localhost:8080"
Write-Host "Done!"
