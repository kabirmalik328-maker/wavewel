$files = Get-ChildItem lib -Recurse -Filter *.dart
$changed = 0
$importAdded = 0

foreach ($file in $files) {
  $original = Get-Content -Path $file.FullName -Raw
  $lines = [System.Collections.Generic.List[string]](Get-Content -Path $file.FullName)
  $fileChanged = $false
  $constDepth = 0

  for ($i = 0; $i -lt $lines.Count; $i++) {
    $line = $lines[$i]
    $trimmed = $line.TrimStart()
    if ($trimmed.StartsWith('//')) { continue }

    if ($constDepth -gt 0) {
      $open = ([regex]::Matches($line, '\(')).Count
      $close = ([regex]::Matches($line, '\)')).Count
      $constDepth += ($open - $close)
      if ($constDepth -lt 0) { $constDepth = 0 }
      continue
    }

    if ($line -match '\bconst\b[^;\n]*\(') {
      $open = ([regex]::Matches($line, '\(')).Count
      $close = ([regex]::Matches($line, '\)')).Count
      $constDepth = $open - $close
      if ($constDepth -lt 0) { $constDepth = 0 }
      continue
    }

    $updated = $line

    $updated = [regex]::Replace(
      $updated,
      '(fontSize\s*:\s*)(\d+(?:\.\d+)?)(\s*)(?=,|\))',
      { param($m) "$($m.Groups[1].Value)$($m.Groups[2].Value).sp$($m.Groups[3].Value)" }
    )

    $updated = [regex]::Replace(
      $updated,
      '(\bwidth\s*:\s*)(\d+(?:\.\d+)?)(\s*)(?=,|\))',
      {
        param($m)
        $v = [double]$m.Groups[2].Value
        if ($v -lt 4) { return $m.Value }
        return "$($m.Groups[1].Value)$($m.Groups[2].Value).w$($m.Groups[3].Value)"
      }
    )

    $updated = [regex]::Replace(
      $updated,
      '(\bheight\s*:\s*)(\d+(?:\.\d+)?)(\s*)(?=,|\))',
      {
        param($m)
        $v = [double]$m.Groups[2].Value
        if ($v -lt 4) { return $m.Value }
        return "$($m.Groups[1].Value)$($m.Groups[2].Value).h$($m.Groups[3].Value)"
      }
    )

    $updated = [regex]::Replace(
      $updated,
      '(Radius\.circular\(\s*)(\d+(?:\.\d+)?)(\s*\))',
      {
        param($m)
        $v = [double]$m.Groups[2].Value
        if ($v -lt 2) { return $m.Value }
        return "$($m.Groups[1].Value)$($m.Groups[2].Value).r$($m.Groups[3].Value)"
      }
    )

    if ($updated -ne $line) {
      $lines[$i] = $updated
      $fileChanged = $true
    }
  }

  if (-not $fileChanged) { continue }

  $newContent = ($lines -join "`n")

  if (
    ($newContent -match '\.(?:sp|w|h|r)\b') -and
    ($newContent -notmatch "package:flutter_screenutil/flutter_screenutil\.dart")
  ) {
    $insertAt = -1
    for ($j = 0; $j -lt $lines.Count; $j++) {
      if ($lines[$j] -match "^import '") {
        $insertAt = $j
      }
    }
    if ($insertAt -ge 0) {
      $lines.Insert($insertAt + 1, "import 'package:flutter_screenutil/flutter_screenutil.dart';")
    } else {
      $lines.Insert(0, "import 'package:flutter_screenutil/flutter_screenutil.dart';")
    }
    $newContent = ($lines -join "`n")
    $importAdded++
  }

  if ($newContent -ne $original) {
    [System.IO.File]::WriteAllText($file.FullName, $newContent, [System.Text.UTF8Encoding]::new($false))
    $changed++
  }
}

Write-Output "Changed files: $changed"
Write-Output "Imports added: $importAdded"
