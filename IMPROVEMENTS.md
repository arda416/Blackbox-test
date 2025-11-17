# Verbeteringen PowerShell Script - MonitorFreeMemory

## Overzicht van Verbeteringen

### 1. **Parameter Declaratie met Validatie**
**Oud:**
```powershell
$seconds = 60
$ResultFile = "MemoryResults.sql"
If ($args[0] -Is [int]) {$seconds = $args[0]}
If ($args.Count -ge 2) {$ResultFile = $args[1]}
```

**Nieuw:**
```powershell
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateRange(1, 86400)]
    [int]$Seconds = 60,

    [Parameter(Position = 1)]
    [ValidateNotNullOrEmpty()]
    [string]$ResultFile = "MemoryResults.sql"
)
```

**Voordelen:**
- Automatische parameter validatie
- Betere foutmeldingen
- IntelliSense ondersteuning
- Duidelijkere parameter definitie

---

### 2. **Comment-Based Help**
**Nieuw toegevoegd:**
```powershell
.SYNOPSIS
.DESCRIPTION
.PARAMETER
.EXAMPLE
.NOTES
```

**Voordelen:**
- `Get-Help` commando werkt nu
- Professionele documentatie
- Gebruikers kunnen `-?` gebruiken voor hulp

---

### 3. **Herbruikbare Functies**
**Nieuw:**
```powershell
function Get-ValidatedChoice { ... }
function Write-SeparatorLine { ... }
```

**Voordelen:**
- DRY principe (Don't Repeat Yourself)
- Makkelijker te testen
- Betere leesbaarheid

---

### 4. **Error Handling met Try-Catch**
**Oud:**
```powershell
# Geen error handling
$FreeMemory = Get-CimInstance Win32_OperatingSystem | Select-Object -ExpandProperty FreePhysicalMemory
```

**Nieuw:**
```powershell
try {
    $FreeMemory = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop | 
                  Select-Object -ExpandProperty FreePhysicalMemory
}
catch {
    Write-Host "Fout bij het ophalen van geheugeninformatie: $_" -ForegroundColor Red
}
```

**Voordelen:**
- Script crasht niet bij fouten
- Duidelijke foutmeldingen
- Betere gebruikerservaring

---

### 5. **Verbeterde Hostname Detectie**
**Oud:**
```powershell
$MachineName = hostname
```

**Nieuw:**
```powershell
$MachineName = $env:COMPUTERNAME
```

**Voordelen:**
- Sneller (geen externe command nodig)
- Meer PowerShell-native
- Betrouwbaarder

---

### 6. **SQL Query Correctie**
**Nieuw toegevoegd:**
```powershell
# Verwijder laatste komma en voeg puntkomma toe
$content = Get-Content -Path $ResultFile -Raw
$content = $content.TrimEnd(",`r`n", ",`n") + ";"
Set-Content -Path $ResultFile -Value $content -NoNewline
```

**Voordelen:**
- Genereert geldige SQL syntax
- Geen trailing comma meer
- SQL kan direct uitgevoerd worden

---

### 7. **Betere Datum/Tijd Handling**
**Oud:**
```powershell
$aantalSeconden = New-Timespan -Seconds $seconds
$startAt = Get-Date
$stopAt = $startAt + $aantalSeconden
```

**Nieuw:**
```powershell
$startAt = Get-Date
$stopAt = $startAt.AddSeconds($Seconds)
```

**Voordelen:**
- Eenvoudiger en directer
- Minder variabelen
- Beter leesbaar

---

### 8. **Verbeterde Output Formatting**
**Nieuw:**
```powershell
Write-Host "$([math]::Round($FreeMemory / 1024, 2)) MB" -ForegroundColor Green
```

**Voordelen:**
- Toont geheugen in MB (leesbaarder dan KB)
- Kleurgecodeerde output
- Afgeronde waarden

---

### 9. **Measurement Counter**
**Nieuw toegevoegd:**
```powershell
$measurementCount++
Write-Host "Aantal metingen: $measurementCount"
```

**Voordelen:**
- Gebruiker ziet hoeveel metingen zijn gedaan
- Betere feedback
- Verificatie dat script correct werkt

---

### 10. **Case-Insensitive Input**
**Oud:**
```powershell
If ($answer -eq "y") {Invoke-Item $ResultFile}
```

**Nieuw:**
```powershell
if ($answer -in @('y', 'Y')) {
    Invoke-Item $ResultFile
}
```

**Voordelen:**
- Accepteert zowel 'y' als 'Y'
- Gebruiksvriendelijker
- Minder frustratie

---

### 11. **Volledige Pad Weergave**
**Nieuw:**
```powershell
Write-Host "$((Get-Item $ResultFile).FullName)" -ForegroundColor Red
```

**Voordelen:**
- Toont volledig pad naar bestand
- Gebruiker weet exact waar bestand staat
- Geen verwarring over locatie

---

### 12. **Exit Codes**
**Nieuw:**
```powershell
exit 0  # Succes
exit 1  # Fout
```

**Voordelen:**
- Automation-vriendelijk
- Scripts kunnen status controleren
- Best practice voor productie scripts

---

## Samenvatting van Voordelen

### Betrouwbaarheid
- ✅ Error handling toegevoegd
- ✅ Input validatie
- ✅ Geldige SQL output

### Onderhoudbaarheid
- ✅ Herbruikbare functies
- ✅ Duidelijke structuur
- ✅ Betere comments en documentatie

### Gebruiksvriendelijkheid
- ✅ Betere foutmeldingen
- ✅ Kleurgecodeerde output
- ✅ Meer feedback tijdens uitvoering

### Professionaliteit
- ✅ Comment-based help
- ✅ Parameter validatie
- ✅ Best practices gevolgd

---

## Gebruik

### Basis gebruik:
```powershell
.\MonitorFreeMemory-Improved.ps1
```

### Met parameters:
```powershell
.\MonitorFreeMemory-Improved.ps1 -Seconds 120 -ResultFile "MyResults.sql"
```

### Help opvragen:
```powershell
Get-Help .\MonitorFreeMemory-Improved.ps1 -Full
```

---

## Compatibiliteit
- PowerShell 5.1+
- Windows PowerShell
- PowerShell Core 7+ (cross-platform)
