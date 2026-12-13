$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Speech
$game=Split-Path $PSScriptRoot
$lines=[IO.File]::ReadAllText("$game\systems\echoes.gd").Split('func journal(')[0]
$clips=[ordered]@{}
$voice=New-Object System.Speech.Synthesis.SpeechSynthesizer
try {
 foreach($m in [regex]::Matches($lines,'\[(0|1),"([^"]+)"')){
  $text=$m.Groups[2].Value
  if($clips.Contains($text) -or $text.Contains('咻')){continue}
  $role=[int]$m.Groups[1].Value
  if($m.Index -gt $lines.IndexOf('if s.step==4:') -and $m.Index -lt $lines.IndexOf('if s.step==5:')){$role=2}
  $voice.SelectVoice(@('Microsoft Kangkang','Microsoft Yaoyao','Microsoft Huihui Desktop')[$role])
  $voice.Rate=-1
  $file='line37_'+$clips.Count.ToString('00')
  $clips[$text]=$file
  $voice.SetOutputToWaveFile("$game\assets\sfx\$file.wav")
  $voice.Speak($text)
  $voice.SetOutputToNull()
 }
} finally {$voice.Dispose()}
[IO.File]::WriteAllText("$game\data\voice37.json",($clips|ConvertTo-Json),[Text.UTF8Encoding]::new($false))
