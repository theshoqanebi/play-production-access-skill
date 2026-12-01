param(
    [Parameter(Mandatory = $true)][string]$Path,
    [int]$Max = 300
)

# Checks that a production access questionnaire file has questions 1-10 and that
# every answer is at most $Max characters (as pasted into the form, without
# Markdown markers like ** or the "Answer:" label).

if (-not (Test-Path -LiteralPath $Path)) {
    Write-Output "File not found: $Path"
    exit 1
}

$text = [System.IO.File]::ReadAllText((Resolve-Path -LiteralPath $Path), [System.Text.Encoding]::UTF8)
$lines = $text -split "`r?`n"

$answers = [ordered]@{}
$current = $null
$buffer = @()

function Save-Answer {
    if ($null -ne $script:current) {
        $script:answers[$script:current] = ($script:buffer -join ' ').Trim()
    }
}

foreach ($line in $lines) {
    if ($line -match '^##\s+(\d+)\)') {
        Save-Answer
        $current = [string][int]$Matches[1]
        $buffer = @()
        continue
    }
    if ($null -eq $current) { continue }
    if ($line -match '^\s*---\s*$' -or $line -match '^#') {
        Save-Answer
        $current = $null
        $buffer = @()
        continue
    }
    if ($line.Trim() -ne '') { $buffer += $line.Trim() }
}
Save-Answer

$failed = $false
foreach ($n in 1..10) {
    if (-not $answers.Contains([string]$n)) {
        Write-Output ("Q{0}: MISSING" -f $n)
        $failed = $true
        continue
    }
    $plain = $answers[[string]$n] -replace '\*\*Answer:\*\*\s*', '' -replace '\*\*|__', '' -replace '(?<!\w)[*_](?!\s)|(?<!\s)[*_](?!\w)', ''
    $plain = $plain.Trim()
    $len = (New-Object System.Globalization.StringInfo $plain).LengthInTextElements
    if ($len -eq 0) {
        Write-Output ("Q{0}: EMPTY" -f $n)
        $failed = $true
    } elseif ($len -gt $Max) {
        Write-Output ("Q{0}: {1} chars  OVER LIMIT by {2}" -f $n, $len, ($len - $Max))
        $failed = $true
    } else {
        Write-Output ("Q{0}: {1} chars  ok" -f $n, $len)
    }
}

if ($failed) {
    Write-Output "FAIL: fix the answers above (max $Max characters each)."
    exit 1
}
Write-Output "PASS: all 10 answers are $Max characters or fewer."
exit 0
