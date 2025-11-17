<#
.SYNOPSIS
    Monitort het vrije geheugen van de machine.

.DESCRIPTION
    Dit script monitort het vrije geheugen van de machine waarop het script uitgevoerd wordt.
    De resultaten worden weggeschreven naar een resultatenfile als uit te voeren SQL query.

.PARAMETER Seconds
    Aantal seconden dat het geheugen gemonitord moet worden (default: 60)

.PARAMETER ResultFile
    Naam van de output file (default: MemoryResults.sql)

.EXAMPLE
    .\MonitorFreeMemory-Improved.ps1
    .\MonitorFreeMemory-Improved.ps1 -Seconds 120
    .\MonitorFreeMemory-Improved.ps1 -Seconds 120 -ResultFile "MyResults.sql"

.NOTES
    Auteur    : Olaf Ritman (Verbeterd)
    Versie    : 2.0
    Datum     : 17 november 2025
#>

[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateRange(1, 86400)]
    [int]$Seconds = 60,

    [Parameter(Position = 1)]
    [ValidateNotNullOrEmpty()]
    [string]$ResultFile = "MemoryResults.sql"
)

# Functie om gebruikersinput te valideren
function Get-ValidatedChoice {
    param(
        [string]$Prompt,
        [string[]]$ValidChoices
    )
    
    do {
        $choice = Read-Host -Prompt $Prompt
        if ($choice -in $ValidChoices) {
            return $choice
        }
        Write-Host "Ongeldige keuze. Probeer opnieuw." -ForegroundColor Yellow
    } while ($true)
}

# Functie om een scheidingslijn te printen
function Write-SeparatorLine {
    param([string]$Text)
    
    Write-Host $Text
    Write-Host ("=" * $Text.Length)
}

# Hoofdlogica
try {
    Clear-Host
    
    $MachineName = $env:COMPUTERNAME
    
    # Controleer of resultfile al bestaat
    if (Test-Path -LiteralPath $ResultFile) {
        Write-Host "WAARSCHUWING: " -ForegroundColor Red -NoNewline
        Write-Host "$ResultFile bestaat al. Wat wilt u doen?"
        Write-Host "[1] Resultaten toevoegen aan dit bestand"
        Write-Host "[2] Bestand verwijderen en opnieuw beginnen"
        Write-Host "[9] Afsluiten"
        
        $answer = Get-ValidatedChoice -Prompt "Maak uw keuze (1,2,9)" -ValidChoices @('1', '2', '9')
        
        switch ($answer) {
            '2' {
                Set-Content -Path $ResultFile -Value "DELETE FROM MemoryUsage WHERE ID > 0;" -ErrorAction Stop
                Add-Content -Path $ResultFile -Value "INSERT INTO MemoryUsage (Hostname,FreeMemory,Date) VALUES" -ErrorAction Stop
            }
            '9' {
                Write-Host "Script afgesloten door gebruiker." -ForegroundColor Yellow
                exit 0
            }
        }
    }
    else {
        # Maak nieuw bestand aan
        Set-Content -Path $ResultFile -Value "DELETE FROM MemoryUsage WHERE ID > 0;" -ErrorAction Stop
        Add-Content -Path $ResultFile -Value "INSERT INTO MemoryUsage (Hostname,FreeMemory,Date) VALUES" -ErrorAction Stop
    }
    
    # Bereken start- en eindtijd
    $startAt = Get-Date
    $stopAt = $startAt.AddSeconds($Seconds)
    
    Clear-Host
    Write-SeparatorLine "Controleren van vrij virtueel geheugen op $MachineName voor $Seconds seconden"
    Write-Host ""
    
    # Monitoring loop
    $measurementCount = 0
    do {
        try {
            # Haal vrij geheugen op
            $FreeMemory = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop | 
                          Select-Object -ExpandProperty FreePhysicalMemory
            
            $TimeStamp = Get-Date -Format "yyyyMMddHHmmss"
            $NewLine = "('$MachineName',$FreeMemory,$TimeStamp),"
            
            Add-Content -Path $ResultFile -Value $NewLine -ErrorAction Stop
            
            $measurementCount++
            Write-Host "Vrij geheugen om $(Get-Date -Format 'HH:mm:ss'): " -NoNewline
            Write-Host "$([math]::Round($FreeMemory / 1024, 2)) MB" -ForegroundColor Green
            
            # Wacht 1 seconde voordat de volgende meting
            if ((Get-Date) -lt $stopAt) {
                Write-Host "." -NoNewline
                Start-Sleep -Seconds 1
            }
        }
        catch {
            Write-Host "Fout bij het ophalen van geheugeninformatie: $_" -ForegroundColor Red
        }
        
    } while ((Get-Date) -lt $stopAt)
    
    # Verwijder laatste komma en voeg puntkomma toe
    $content = Get-Content -Path $ResultFile -Raw
    $content = $content.TrimEnd(",`r`n", ",`n") + ";"
    Set-Content -Path $ResultFile -Value $content -NoNewline
    
    Clear-Host
    Write-Host "`nMonitoring proces voltooid!" -ForegroundColor Green
    Write-Host "Aantal metingen: $measurementCount"
    Write-Host "Resultaten zijn opgeslagen in: " -NoNewline
    Write-Host "$((Get-Item $ResultFile).FullName)" -ForegroundColor Red
    Write-Host ""
    
    # Vraag of gebruiker het bestand wil openen
    $answer = Get-ValidatedChoice -Prompt "Wilt u het bestand openen? (y/n)" -ValidChoices @('y', 'n', 'Y', 'N')
    
    if ($answer -in @('y', 'Y')) {
        Invoke-Item $ResultFile
        Write-Host "Bestand geopend." -ForegroundColor Green
    }
    else {
        Write-Host "Bestand niet geopend." -ForegroundColor Yellow
    }
    
    Write-Host "`n================================"
    Write-Host "Script voltooid om $(Get-Date -Format 'HH:mm:ss')"
    Write-Host "================================`n"
}
catch {
    Write-Host "`nERROR: Er is een onverwachte fout opgetreden:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host "`nStack Trace:" -ForegroundColor Yellow
    Write-Host $_.ScriptStackTrace -ForegroundColor Yellow
    exit 1
}
