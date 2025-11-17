<#
  Scriptnaam:  MonitorFreeMemory-<Arda>.ps1
  Functie   :  Dit script monitort het vrije geheugen van de machine waarop het script uitgevoerd wordt.
               De resultaten worden weggeschreven naar een resultatenfile als uit te voeren SQL query.
  Auteur    :  Olaf Ritman (Improved by Blackbox)
  Versie    :  2.0
  Datum     :  17 november 2025

  Verwachte argumenten: aantal seconden (numeriek) en naam van de output file (tekst)

  De opdrachten staan tussen commentaar blokken in het script, voorafgegaan door "OPDRACHT:"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$false)]
    [int]$Seconds = 60,

    [Parameter(Mandatory=$false)]
    [string]$ResultFile = "MemoryResults.sql"
)

$MachineName = hostname

# OPDRACHT: Default waarden zijn nu parameters

# OPDRACHT: Controleren of argumenten zijn meegegeven - nu via parameters

# Detect OS
$IsWindows = $PSVersionTable.Platform -eq 'Win32NT'

if (Test-Path -LiteralPath $ResultFile) {
    Write-Host -ForegroundColor Red "WARNING: " -NoNewline
    Write-Host "$ResultFile already exists. What do you want to do?"
    Write-Host "[1] Add the results to this file"
    Write-Host "[2] Delete it and start with an empty one"
    Write-Host "[9] Quit"

    # OPDRACHT: Zorg dat de gebruiker net zolang gevraagd wordt tot een geldige keuze
    do {
        $answer = Read-Host -Prompt "Please make your choice (1,2,9)"
    } while ($answer -notin '1','2','9')

    if ($answer -eq '2') {
        Set-Content -Path $ResultFile -Value "DELETE FROM MemoryUsage WHERE ID > 0;`nINSERT INTO MemoryUsage (Hostname,FreeMemory,Date) VALUES"
    }

    # OPDRACHT: Stop het programma als het antwoord 9 is
    if ($answer -eq '9') { Exit }
}
else {
    Set-Content -Path $ResultFile -Value "DELETE FROM MemoryUsage WHERE ID > 0;`nINSERT INTO MemoryUsage (Hostname,FreeMemory,Date) VALUES"
}

$aantalSeconden = New-TimeSpan -Seconds $Seconds
$startAt = Get-Date
$stopAt = $startAt + $aantalSeconden

Clear-Host
$LineOut = "Checking free virtual memory on $MachineName for $Seconds seconds"
Write-Host $LineOut

# OPDRACHT: De volgende 4 regels maken een lijn van '=' tekens zo lang als de tekst van $LineOut
$LengthLineOut = $LineOut.Length
for ($i = 1; $i -le $LengthLineOut; $i++) {
    Write-Host -NoNewline "="
}
Write-Host "`r"

$insertLines = @()

# OPDRACHT: Zorg ervoor dat de volgende regels net zolang lopen tot $stopAt voorbij is
do {
    if ($IsWindows) {
        $FreeMemory = Get-CimInstance Win32_OperatingSystem | Select-Object -ExpandProperty FreePhysicalMemory
    } else {
        # Linux: Read from /proc/meminfo
        $memInfo = Get-Content /proc/meminfo | Where-Object { $_ -match '^MemFree:' }
        $FreeMemory = [int]($memInfo -split '\s+')[1]  # in KB
    }

    $TimeStamp = Get-Date -Format "yyyyMMddHHmmss"
    $NewLine = "('$MachineName',$FreeMemory,$TimeStamp)"
    $insertLines += $NewLine
    Write-Host "Free memory at $(Get-Date): $FreeMemory KB"

    # OPDRACHT: Bewegend teken op scherm voordat de volgende check plaatsvindt
    Write-Host -NoNewline "."
    Start-Sleep -Seconds 1

    # Progress
    $elapsed = (Get-Date) - $startAt
    $percent = [math]::Min(($elapsed.TotalSeconds / $Seconds) * 100, 100)
    Write-Progress -Activity "Monitoring Memory" -Status "Checking free memory..." -PercentComplete $percent

} while ((Get-Date) -lt $stopAt)

# Fix SQL: Join with commas, but remove trailing comma
$sqlValues = $insertLines -join ","
Add-Content -Path $ResultFile -Value $sqlValues
Add-Content -Path $ResultFile -Value ";"

Clear-Host
Write-Host -NoNewline "Monitoring process is done. Results can be found in "

# OPDRACHT: Kleuren van de bestandsnaam rood maken
Write-Host (Join-Path $pwd $ResultFile) -ForegroundColor Red

$answer = Read-Host -Prompt "`nDo you want to open it (y/n)?"
while (($answer -ne "y") -and ($answer -ne "n")) {
    $answer = Read-Host -Prompt "Please make your choice (y/n)"
}

# OPDRACHT: Open het bestand als de gebruiker 'y' kiest
if ($answer -eq "y") {
    if ($IsWindows) {
        Start-Process $ResultFile
    } else {
        Write-Host "File saved at: $(Join-Path $pwd $ResultFile)"
    }
} else {
    Write-Host "Dan niet joh..."
}

Write-Host "================================`nScript finished at", (Get-Date), "`n"