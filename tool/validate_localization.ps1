$ErrorActionPreference = 'Stop'
$files = @('lib/l10n/app_en.arb', 'lib/l10n/app_ru.arb', 'lib/l10n/app_kk.arb')
$reserved = @('as','assert','async','await','break','case','catch','class','const','continue','default','deferred','do','dynamic','else','enum','export','extends','extension','external','factory','false','final','finally','for','Function','get','hide','if','implements','import','in','interface','is','late','library','mixin','new','null','on','operator','part','required','rethrow','return','set','show','static','super','switch','sync','this','throw','true','try','typedef','var','void','while','with','yield')
$maps = @{}
foreach ($file in $files) {
  $json = Get-Content -Raw -Encoding UTF8 $file | ConvertFrom-Json
  $keys = @($json.PSObject.Properties.Name | Where-Object { $_ -ne '@@locale' })
  $bad = @($keys | Where-Object { $_ -notmatch '^[a-z][A-Za-z0-9]*$' -or $reserved -contains $_ })
  if ($bad.Count -gt 0) { throw "$file has invalid resource names: $($bad -join ', ')" }
  $maps[$file] = $keys
}
$baseline = $maps[$files[0]] | Sort-Object
foreach ($file in $files[1..2]) {
  $current = $maps[$file] | Sort-Object
  if ((Compare-Object $baseline $current).Count -gt 0) { throw "Resource keys differ in $file" }
}
Write-Output "Localization resources are valid: $($baseline.Count) synchronized keys in $($files.Count) locales."
