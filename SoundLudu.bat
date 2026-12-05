@echo off
setlocal
title SoundLudu - instalador
set "SL_BAT=%~f0"
echo.
echo   Instalando o SoundLudu...
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $t=[IO.File]::ReadAllText($env:SL_BAT,[Text.Encoding]::UTF8); $n='install.ps1'; $a=$t.LastIndexOf('::BEGIN-FILE '+$n); $s=$t.IndexOf([char]10,$a)+1; $e=$t.LastIndexOf('::END-FILE '+$n); $p=Join-Path $env:TEMP 'soundludu-install.ps1'; [IO.File]::WriteAllText($p,$t.Substring($s,$e-$s)); & $p -Bat $env:SL_BAT"
if errorlevel 1 (
  echo.
  echo   Nao consegui instalar o SoundLudu.
  echo   Tire um print desta janela e mande para quem te enviou o app.
  echo.
  pause
  exit /b 1
)
timeout /t 3 >nul
exit /b 0
::BEGIN-FILE install.ps1
# SoundLudu - instalador (chamado pelo SoundLudu.bat)
param([string]$Bat)
$ErrorActionPreference = 'Stop'
$dir = Join-Path $env:LOCALAPPDATA 'SoundLuduTeste'
$t = [IO.File]::ReadAllText($Bat, [Text.Encoding]::UTF8)
function Part($n) {
  $a = $t.LastIndexOf('::BEGIN-FILE ' + $n)
  if ($a -lt 0) { throw "Arquivo interno ausente: $n" }
  $s = $t.IndexOf([char]10, $a) + 1
  $e = $t.LastIndexOf('::END-FILE ' + $n)
  return $t.Substring($s, $e - $s)
}
$newVer = (Part 'version.txt').Trim()
$vf = Join-Path $dir 'version.txt'
$cur = $null
if (Test-Path $vf) { $cur = (Get-Content $vf -Raw).Trim() }
New-Item -ItemType Directory -Force -Path $dir | Out-Null

$install = $true
if ($cur -and (Test-Path (Join-Path $dir 'server.ps1'))) {
  try { if ([version]$cur -gt [version]$newVer) { $install = $false } } catch {}
}
if ($install) {
  $utf8 = New-Object Text.UTF8Encoding $false
  foreach ($n in 'index.html', 'server.ps1', 'iniciar.vbs', 'version.txt') {
    [IO.File]::WriteAllText((Join-Path $dir $n), (Part $n), $utf8)
  }
  [IO.File]::WriteAllBytes((Join-Path $dir 'icon.ico'), [Convert]::FromBase64String(((Part 'icon.ico.b64') -replace '\s', '')))
  Write-Host "  SoundLudu $newVer instalado."
} else {
  Write-Host "  Voce ja tem a versao $cur (mais nova). Mantendo."
}

$wscript = Join-Path $env:WINDIR 'System32\wscript.exe'
$vbs = Join-Path $dir 'iniciar.vbs'
$ws = New-Object -ComObject WScript.Shell
foreach ($folder in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs'))) {
  if (-not $folder) { continue }
  try {
    $lnk = $ws.CreateShortcut((Join-Path $folder 'SoundLudu.lnk'))
    $lnk.TargetPath = $wscript
    $lnk.Arguments = '"' + $vbs + '"'
    $lnk.WorkingDirectory = $dir
    $lnk.IconLocation = (Join-Path $dir 'icon.ico') + ',0'
    $lnk.Description = 'SoundLudu'
    $lnk.Save()
  } catch { Write-Host "  Nao consegui criar o atalho em $folder" }
}
Write-Host "  Atalho 'SoundLudu' criado na area de trabalho."
Start-Process -FilePath $wscript -ArgumentList ('"' + $vbs + '"')
::END-FILE install.ps1
::BEGIN-FILE version.txt
0.10.0
::END-FILE version.txt
::BEGIN-FILE index.html
<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>SoundLudu</title>
<link rel="icon" href="data:image/svg+xml,%3Csvg%20xmlns%3D%22http%3A//www.w3.org/2000/svg%22%20viewBox%3D%220%200%20256%20256%22%20width%3D%22256%22%20height%3D%22256%22%3E%20%3Cdefs%3E%20%3ClinearGradient%20id%3D%22bg%22%20x1%3D%220%22%20y1%3D%220%22%20x2%3D%220%22%20y2%3D%221%22%3E%3Cstop%20offset%3D%220%22%20stop-color%3D%22%232a2d35%22/%3E%3Cstop%20offset%3D%221%22%20stop-color%3D%22%23111216%22/%3E%3C/linearGradient%3E%20%3CradialGradient%20id%3D%22pad%22%20cx%3D%22.38%22%20cy%3D%22.3%22%20r%3D%22.85%22%3E%3Cstop%20offset%3D%220%22%20stop-color%3D%22%23ff7a63%22/%3E%3Cstop%20offset%3D%22.55%22%20stop-color%3D%22%23ff4433%22/%3E%3Cstop%20offset%3D%221%22%20stop-color%3D%22%23c9261a%22/%3E%3C/radialGradient%3E%20%3C/defs%3E%20%3Crect%20x%3D%228%22%20y%3D%228%22%20width%3D%22240%22%20height%3D%22240%22%20rx%3D%2258%22%20fill%3D%22url%28%23bg%29%22/%3E%20%3Crect%20x%3D%229.5%22%20y%3D%229.5%22%20width%3D%22237%22%20height%3D%22237%22%20rx%3D%2256.5%22%20fill%3D%22none%22%20stroke%3D%22%23ffffff%22%20stroke-opacity%3D%22.08%22%20stroke-width%3D%223%22/%3E%20%3Ccircle%20cx%3D%22128%22%20cy%3D%22134%22%20r%3D%2282%22%20fill%3D%22%23000%22%20opacity%3D%22.35%22/%3E%20%3Ccircle%20cx%3D%22128%22%20cy%3D%22128%22%20r%3D%2282%22%20fill%3D%22url%28%23pad%29%22/%3E%20%3Ccircle%20cx%3D%22128%22%20cy%3D%22128%22%20r%3D%2280%22%20fill%3D%22none%22%20stroke%3D%22%23fff%22%20stroke-opacity%3D%22.18%22%20stroke-width%3D%223%22/%3E%20%3Cg%20fill%3D%22%23fff%22%3E%20%3Crect%20x%3D%2273%22%20y%3D%22108%22%20width%3D%2216%22%20height%3D%2240%22%20rx%3D%228%22/%3E%20%3Crect%20x%3D%2298%22%20y%3D%2288%22%20width%3D%2216%22%20height%3D%2280%22%20rx%3D%228%22/%3E%20%3Crect%20x%3D%22120%22%20y%3D%2270%22%20width%3D%2216%22%20height%3D%22116%22%20rx%3D%228%22/%3E%20%3Crect%20x%3D%22142%22%20y%3D%2288%22%20width%3D%2216%22%20height%3D%2280%22%20rx%3D%228%22/%3E%20%3Crect%20x%3D%22167%22%20y%3D%22108%22%20width%3D%2216%22%20height%3D%2240%22%20rx%3D%228%22/%3E%20%3C/g%3E%20%3C/svg%3E">
<script type="application/json" id="claude-artifacts-manifest">{"permissions": ["shortcuts"]}</script>
<link href="https://fonts.googleapis.com/css2?family=Archivo:wght@600;800&family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
<style>
/* VOICE: pro audio utility for streamers — calm, dense, exact; loud only when a pad fires
   IDEA: a hardware sampler / broadcast cart machine: rubber pads, a red ON AIR lamp, a rack status strip
   PICTURE: the pad bank itself; each pad lights and fills as it plays
   COLOUR and TYPE: graphite rack + warm paper in light, one signal red; Archivo for names, Inter for controls
   LAYOUT: routing rack at left, pad bank right, status strip at the foot; stacks under 860px */
:root{color-scheme:light dark;--bg:light-dark(#f3f2ee,#0f1013);--side:light-dark(#e8e6df,#16171b);--panel:light-dark(#ffffff,#1d1f25);--pad:light-dark(#ffffff,#1f2228);--ink:light-dark(#16171b,#eceae4);--mute:light-dark(#5f6168,#9799a1);--line:light-dark(#d5d3cb,#2b2e36);--red:#ff4433;--redsoft:light-dark(#ffe2dd,#3b1d1a);--ok:light-dark(#0b7a5c,#45d3a6)}
:root[data-theme=light]{color-scheme:light}:root[data-theme=dark]{color-scheme:dark}
*{box-sizing:border-box;min-width:0}
html,body{height:100%}
body{margin:0;background:var(--bg);color:var(--ink);font:14px/1.5 Inter,system-ui,sans-serif;overflow-x:clip;display:grid;grid-template-columns:300px minmax(0,1fr);grid-template-rows:minmax(0,1fr) auto}
button,select,input,textarea{font:inherit;color:inherit}
button{cursor:pointer}
:focus-visible{outline:2px solid var(--red);outline-offset:2px}
@media (max-width:860px){body{display:block;height:auto}}
@media (prefers-reduced-motion:reduce){*,*::before,*::after{animation:none!important;transition:none!important}}
</style>
</head>
<body>

<style>
aside{background:var(--side);border-right:1px solid var(--line);overflow-y:auto;padding:18px 18px 28px;display:grid;gap:18px;align-content:start}
.brand{display:flex;align-items:center;gap:10px}
.logo{flex:none;width:30px;height:30px}
.lamp{width:9px;height:9px;border-radius:50%;background:var(--line);transition:background .12s,box-shadow .12s;flex:none}
.lamp.on{background:var(--red);box-shadow:0 0 0 4px var(--redsoft),0 0 16px var(--red)}
h1{font:800 22px/1.05 Archivo,Inter,sans-serif;margin:0;letter-spacing:-.01em}
.ver{margin-left:auto;font-size:11px;color:var(--mute);border:1px solid var(--line);border-radius:6px;padding:2px 6px;white-space:nowrap}
.sec{display:grid;gap:10px}
.sec>h2{font:600 12px/1 Inter,sans-serif;color:var(--mute);margin:4px 0 0;display:flex;align-items:center;justify-content:space-between;gap:8px}
.box{background:var(--panel);border:1px solid var(--line);border-radius:12px;padding:12px;display:grid;gap:10px}
.lbl{font-size:12px;color:var(--mute);margin:0 0 -4px}
select,.inp{width:100%;min-height:40px;border-radius:9px;border:1px solid var(--line);background:var(--bg);padding:0 10px;font-size:15px}
.row{display:grid;grid-template-columns:4.2em minmax(0,1fr) 3.2em;align-items:center;gap:8px;font-size:12px;color:var(--mute)}
.row output{text-align:right;font-variant-numeric:tabular-nums;white-space:nowrap;color:var(--ink)}
input[type=range]{width:100%;accent-color:var(--red);height:26px;margin:0}
.tog{display:flex;align-items:center;justify-content:space-between;gap:10px;font-weight:600;font-size:14px}
.sw{position:relative;width:40px;height:22px;flex:none;appearance:none;border-radius:11px;background:var(--line);cursor:pointer;transition:background .15s;margin:0}
.sw::after{content:"";position:absolute;top:3px;left:3px;width:16px;height:16px;border-radius:50%;background:#fff;transition:transform .15s}
.sw:checked{background:var(--red)}.sw:checked::after{transform:translateX(18px)}
.note{font-size:12px;color:var(--mute);margin:0;line-height:1.45}
.note.ok{color:var(--ok)}.note.warn{color:var(--red)}
.link{background:none;border:0;padding:0;color:var(--red);font-weight:600;text-decoration:underline;font-size:12px}
.seg{display:grid;grid-template-columns:repeat(3,1fr);background:var(--bg);border:1px solid var(--line);border-radius:10px;padding:3px;gap:3px}
.seg button{border:0;background:none;border-radius:7px;min-height:34px;font-size:12px;font-weight:600;color:var(--mute)}
.seg button[aria-pressed=true]{background:var(--panel);color:var(--ink);box-shadow:0 1px 2px rgba(0,0,0,.15)}
</style>
<aside aria-label="Roteamento de áudio">
  <div class="brand"><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="30" height="30" class="logo" aria-hidden="true">
  <defs>
    <linearGradient id="lgbg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2a2d35"/><stop offset="1" stop-color="#111216"/></linearGradient>
    <radialGradient id="lgpad" cx=".38" cy=".3" r=".85"><stop offset="0" stop-color="#ff7a63"/><stop offset=".55" stop-color="#ff4433"/><stop offset="1" stop-color="#c9261a"/></radialGradient>
  </defs>
  <rect x="8" y="8" width="240" height="240" rx="58" fill="url(#lgbg)"/>
  <rect x="9.5" y="9.5" width="237" height="237" rx="56.5" fill="none" stroke="#ffffff" stroke-opacity=".08" stroke-width="3"/>
  <circle cx="128" cy="134" r="82" fill="#000" opacity=".35"/>
  <circle cx="128" cy="128" r="82" fill="url(#lgpad)"/>
  <circle cx="128" cy="128" r="80" fill="none" stroke="#fff" stroke-opacity=".18" stroke-width="3"/>
  <g fill="#fff">
    <rect x="73"  y="108" width="16" height="40"  rx="8"/>
    <rect x="98"  y="88"  width="16" height="80"  rx="8"/>
    <rect x="120" y="70"  width="16" height="116" rx="8"/>
    <rect x="142" y="88"  width="16" height="80"  rx="8"/>
    <rect x="167" y="108" width="16" height="40"  rx="8"/>
  </g>
</svg><h1>SoundLudu</h1><span class="lamp" id="lamp" title="Tocando"></span><span class="ver" id="ver"></span></div>

  <div class="sec">
    <h2>Configuração do PC</h2>
    <div class="seg" role="group" aria-label="Tipo de configuração">
      <button data-mode="vm">Voicemeeter</button><button data-mode="cable">VB-Cable</button><button data-mode="outro">Outro</button>
    </div>
    <p class="note" id="modeNote"></p>
  </div>

  <div class="sec">
    <h2>Saída dos sons</h2>
    <div class="box">
      <select id="outSel" aria-label="Dispositivo de saída"></select>
      <div class="row"><span>Volume</span><input type="range" id="outVol" min="0" max="200"><output id="outVolO"></output></div>
      <p class="note" id="outNote"></p>
    </div>
  </div>

  <div class="sec">
    <h2>Ouvir no meu fone</h2>
    <div class="box">
      <label class="tog">Monitorar sons <input type="checkbox" class="sw" id="monOn"></label>
      <div class="row"><span>Volume</span><input type="range" id="monVol" min="0" max="200"><output id="monVolO"></output></div>
    </div>
  </div>

  <div class="sec">
    <h2>Minha voz</h2>
    <div class="box">
      <label class="tog">Mixar meu microfone <input type="checkbox" class="sw" id="micOn"></label>
      <select id="micSel" aria-label="Microfone real"></select>
      <div class="row"><span>Volume</span><input type="range" id="micVol" min="0" max="200"><output id="micVolO"></output></div>
      <p class="note" id="micNote"></p>
    </div>
  </div>

  <div class="sec">
    <h2>Reprodução</h2>
    <div class="box">
      <label class="tog">Tocar vários juntos <input type="checkbox" class="sw" id="overlap"></label>
      <p class="note">Desligado: um som novo corta o anterior.</p>
    </div>
    <p class="note" id="permNote"></p>
  </div>
</aside>

<style>
main{overflow-y:auto;display:flex;flex-direction:column}
.bar{position:sticky;top:0;z-index:3;background:var(--bg);border-bottom:1px solid var(--line);display:flex;gap:10px;align-items:center;flex-wrap:wrap;padding:14px clamp(16px,2.4vw,28px);app-region:drag}
.bar *{app-region:no-drag}
.bar h2{font:800 20px/1.1 Archivo,sans-serif;margin:0 auto 0 0;app-region:drag}
.search{min-height:40px;width:220px;padding:0 12px;border-radius:10px;border:1px solid var(--line);background:var(--panel);font-size:16px}
.btn{min-height:40px;padding:0 14px;border-radius:10px;border:1px solid var(--line);background:var(--panel);font-weight:600;display:inline-flex;align-items:center;gap:8px;white-space:nowrap}
.btn:hover{border-color:var(--mute)}
.btn.red{background:var(--red);border-color:var(--red);color:#fff}
.kb{display:inline-flex;align-items:center;min-height:26px;padding:0 8px;border-radius:7px;border:1px solid var(--line);background:var(--bg);font:600 12px/1 Inter,sans-serif;color:var(--ink);white-space:nowrap}
.kb:empty{display:none}
.kb.rec{border-color:var(--red);color:var(--red);animation:blink 1s infinite}
@keyframes blink{50%{opacity:.45}}
</style>
<main>
<style>
.upd{display:flex;align-items:center;gap:12px;flex-wrap:wrap;background:var(--ink);color:var(--bg);padding:10px clamp(16px,2.4vw,28px)}
.upd p{margin:0;flex:1 1 260px;font-size:14px}.upd b{font-weight:700}
.upd small{display:block;opacity:.75;font-size:12px}
.upd .btn{border-color:transparent;min-height:36px}
.upd .ghost{background:transparent;color:var(--bg);border:1px solid color-mix(in srgb,var(--bg) 40%,transparent)}
</style>
  <div class="upd" id="upd" hidden><p><b id="updTitle"></b><small id="updNotes"></small></p><button class="btn red" id="updGo">Atualizar agora</button><button class="btn ghost" id="updLater">Depois</button></div>
  <div class="bar">
    <h2>Sons</h2>
    <input class="search" id="q" type="search" placeholder="Buscar som…" aria-label="Buscar som">
    <button class="btn" id="stopAll" title="Clique: parar tudo · Botão direito: definir atalho">■ Parar tudo <span class="kb" id="stopKeyLbl"></span></button>
    <button class="btn red" id="addBtn">+ Adicionar áudios</button>
    <input type="file" id="file" accept="audio/*" multiple hidden>
  </div>

<style>
.bank{padding:18px clamp(16px,2.4vw,28px) 32px;flex:1}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(230px,1fr));gap:12px}
.pad{position:relative;overflow:hidden;background:var(--pad);border:1px solid var(--line);border-radius:14px;padding:12px;display:grid;gap:10px;box-shadow:0 1px 0 rgba(0,0,0,.04),inset 0 -3px 0 rgba(0,0,0,.06);transition:transform .08s,border-color .15s}
.pad.playing{border-color:var(--red)}
.pad.hit{transform:scale(.975)}
.fill{position:absolute;left:0;bottom:0;height:3px;width:0;background:var(--red);pointer-events:none}
.pad.playing .glow{opacity:1}
.glow{position:absolute;inset:0;background:var(--redsoft);opacity:0;transition:opacity .15s;pointer-events:none}
.pad>*:not(.fill):not(.glow){position:relative}
.top{display:flex;gap:10px;align-items:center}
.play{flex:none;width:46px;height:46px;border-radius:50%;border:0;background:var(--ink);color:var(--bg);font-size:15px;display:grid;place-items:center}
.pad.playing .play{background:var(--red);color:#fff}
.pname{flex:1;font:600 16px/1.2 Archivo,Inter,sans-serif;border:1px solid transparent;background:none;padding:6px 6px;border-radius:7px;text-overflow:ellipsis}
.pname:hover,.pname:focus{background:var(--bg);border-color:var(--line)}
.meta{display:flex;align-items:center;gap:8px;font-size:12px;color:var(--mute);flex-wrap:wrap}
.meta .kb{cursor:pointer;min-height:30px}
.meta .kb.unset{border-style:dashed;color:var(--mute)}
.tag{font-size:11px;font-weight:700;padding:2px 6px;border-radius:5px;white-space:nowrap}
.tag.g{color:var(--ok);background:color-mix(in srgb,var(--ok) 14%,transparent)}
.tag.w{color:var(--red);background:var(--redsoft)}
.dur{margin-left:auto;font-variant-numeric:tabular-nums}
.vol{display:grid;grid-template-columns:auto minmax(0,1fr) 2.8em auto;gap:8px;align-items:center;font-size:12px;color:var(--mute)}
.vol output{text-align:right;font-variant-numeric:tabular-nums;color:var(--ink)}
.del{background:none;border:1px solid transparent;color:var(--mute);font-size:12px;min-height:30px;min-width:30px;border-radius:7px;padding:0 6px}
.del:hover{border-color:var(--line)}
.del.confirm{color:#fff;background:var(--red);font-weight:700}
.drop{border:2px dashed var(--line);background:transparent;border-radius:14px;min-height:150px;display:grid;place-items:center;text-align:center;color:var(--mute);padding:16px;font-weight:600}
.drop:hover{border-color:var(--red);color:var(--ink)}
.drop b{display:block;font:800 30px/1 Archivo,sans-serif;color:var(--red);margin-bottom:6px}
body.dragging .drop{border-color:var(--red);background:var(--redsoft)}
.empty{max-width:520px;margin:6vh auto 20px;text-align:center}
.empty h3{font:800 32px/1.08 Archivo,sans-serif;margin:0 0 10px;text-wrap:balance}
.empty p{color:var(--mute);margin:0 0 18px;font-size:16px}
.empty .btns{display:flex;gap:10px;justify-content:center;flex-wrap:wrap}
</style>
  <section class="bank" aria-label="Banco de sons">
    <div class="empty" id="empty" hidden>
      <h3>Seu banco de sons está vazio</h3>
      <p>Arraste músicas e efeitos do computador para cá. Depois escolha uma tecla para cada som.</p>
      <div class="btns"><button class="btn red" id="emptyAdd">+ Adicionar áudios</button><button class="btn" data-open="help">Como configurar</button></div>
    </div>
    <div class="grid" id="grid"></div>
  </section>
</main>

<style>
footer{grid-column:1/-1;border-top:1px solid var(--line);background:var(--side);display:flex;align-items:center;gap:16px;flex-wrap:wrap;padding:8px 18px;font-size:12px;color:var(--mute)}
footer .st{display:flex;align-items:center;gap:6px;white-space:nowrap}
footer .dot{width:8px;height:8px;border-radius:50%;background:var(--line)}
footer .dot.ok{background:var(--ok)}footer .dot.warn{background:var(--red)}
footer .sp{margin-left:auto}
footer button{background:none;border:1px solid var(--line);border-radius:8px;min-height:32px;padding:0 12px;font-weight:600;font-size:12px}
footer button.red{border-color:var(--red);color:var(--red)}
</style>
<footer>
  <span class="st"><span class="dot" id="dOut"></span><span id="sOut"></span></span>
  <span class="st"><span class="dot" id="dKeys"></span><span id="sKeys"></span></span>
  <span class="st" id="sCount"></span>
  <span class="sp"></span>
  <button data-open="help">Ajuda</button>
  <button class="red" data-open="fb">Enviar feedback</button>
</footer>

<style>
dialog{border:1px solid var(--line);border-radius:16px;background:var(--panel);color:var(--ink);padding:0;width:min(640px,94vw);max-height:88vh}
dialog::backdrop{background:rgba(10,10,12,.55)}
.dh{display:flex;align-items:center;justify-content:space-between;gap:10px;padding:16px 20px;border-bottom:1px solid var(--line)}
.dh h3{font:800 20px/1.1 Archivo,sans-serif;margin:0}
.x{background:none;border:0;font-size:22px;width:40px;height:40px;border-radius:8px;color:var(--mute)}
.db{padding:16px 20px 20px;overflow-y:auto;display:grid;gap:14px}
.db ol{margin:0;padding-left:1.3em;display:grid;gap:8px}
.db code{background:var(--bg);border:1px solid var(--line);padding:0 5px;border-radius:5px;font-size:13px}
.tabs{display:flex;gap:6px}
.tabs button{border:1px solid var(--line);background:var(--bg);border-radius:9px;min-height:36px;padding:0 14px;font-weight:600}
.tabs button[aria-selected=true]{background:var(--ink);color:var(--bg);border-color:var(--ink)}
.stars{display:flex;gap:6px}
.stars button{width:44px;height:44px;border-radius:10px;border:1px solid var(--line);background:var(--bg);font-weight:700}
.stars button.on{background:var(--red);border-color:var(--red);color:#fff}
.checks{display:grid;gap:8px}
.checks label{display:flex;gap:10px;align-items:center;font-size:14px}
.checks input{width:18px;height:18px;accent-color:var(--red)}
textarea{width:100%;min-height:110px;border-radius:10px;border:1px solid var(--line);background:var(--bg);padding:10px;font-size:15px;resize:vertical}
.out{font:12px/1.45 ui-monospace,Consolas,monospace;min-height:150px}
.acts{display:flex;gap:10px;flex-wrap:wrap;align-items:center}
</style>
<dialog id="help">
  <div class="dh"><h3>Como configurar</h3><button class="x" aria-label="Fechar" data-close>×</button></div>
  <div class="db">
    <div class="tabs" role="tablist"><button role="tab" data-tab="vm" aria-selected="true">Voicemeeter Banana</button><button role="tab" data-tab="cable" aria-selected="false">VB-Cable</button></div>
    <div data-pane="vm">
      <ol>
        <li>No Voicemeeter, em <b>Hardware Input 1</b>, escolha seu microfone e ligue <b>B1</b>.</li>
        <li>Em <b>A1</b> (canto superior direito), escolha seu fone.</li>
        <li>Aqui, em Configuração do PC, escolha <b>Voicemeeter</b>. A saída vira <code>Voicemeeter AUX Input</code>.</li>
        <li>Na faixa <b>Voicemeeter AUX</b>, ligue <b>B1</b> (os outros ouvem) e <b>A1</b> (você ouve).</li>
        <li>No Discord, FiveM ou OBS, microfone = <code>Voicemeeter Out B1</code>.</li>
        <li>Deixe “Monitorar sons” e “Mixar meu microfone” desligados: o Voicemeeter já faz isso.</li>
      </ol>
    </div>
    <div data-pane="cable" hidden>
      <ol>
        <li>Instale o VB-Audio Virtual Cable e reinicie o PC.</li>
        <li>Aqui, em Configuração do PC, escolha <b>VB-Cable</b>. A saída vira <code>CABLE Input</code>.</li>
        <li>Ligue <b>Mixar meu microfone</b> e escolha seu microfone real, para sua voz ir junto.</li>
        <li>Ligue <b>Monitorar sons</b> para ouvir no fone.</li>
        <li>No Discord, FiveM ou OBS, microfone = <code>CABLE Output</code>.</li>
      </ol>
    </div>
    <p class="note"><b>Atalhos:</b> clique na tecla de um som e aperte a tecla desejada (Esc cancela, Backspace apaga). Eles funcionam com o jogo aberto quando aparece “global”. A tecla escolhida fica reservada para o SoundLudu enquanto ele estiver aberto, então prefira o teclado numérico ou combinações como <code>Ctrl+Shift+1</code>.</p>
  </div>
</dialog>

<dialog id="fb">
  <div class="dh"><h3>Feedback do teste</h3><button class="x" aria-label="Fechar" data-close>×</button></div>
  <div class="db">
    <input class="inp" id="fbName" placeholder="Seu nome ou nick" aria-label="Seu nome">
    <div><p class="lbl" style="margin-bottom:6px">Nota geral</p><div class="stars" id="stars"></div></div>
    <div class="checks" id="fbChecks">
      <label><input type="checkbox" value="Os sons tocam no app">Os sons tocam no app</label>
      <label><input type="checkbox" value="Os outros ouvem no Discord/jogo">Os outros ouvem no Discord/jogo</label>
      <label><input type="checkbox" value="Minha voz continua saindo normal">Minha voz continua saindo normal</label>
      <label><input type="checkbox" value="Atalhos funcionam com o jogo aberto">Atalhos funcionam com o jogo aberto</label>
      <label><input type="checkbox" value="Volumes funcionam bem">Volumes funcionam bem</label>
    </div>
    <textarea id="fbText" placeholder="O que deu errado, o que achou confuso, o que faltou…" aria-label="Comentários"></textarea>
    <div class="acts"><button class="btn red" id="fbCopy">Copiar feedback</button><button class="btn" id="fbSave">Salvar .txt</button><span class="note" id="fbMsg"></span></div>
    <textarea class="out" id="fbOut" readonly aria-label="Texto do feedback"></textarea>
    <p class="note">Cole o texto no Discord ou WhatsApp de quem te mandou o app.</p>
  </div>
</dialog>

<script>
{
const VERSION='0.10.0';
const $=s=>document.querySelector(s), $$=s=>[...document.querySelectorAll(s)];
const grid=$('#grid'),fileIn=$('#file');
const S={mode:'',outId:'',micId:'',outVol:100,micOn:false,micVol:100,monOn:false,monVol:60,overlap:false,stopKey:null};
let sounds=[];const playing=new Map();
let recording=null,desktop=null,globals=new Set(),query='',devs=[];
const helper={on:false,fails:0};
$('#ver').textContent='v'+VERSION+' beta';

/* ---------- storage ---------- */
let dbp=null;
function db(){if(!dbp)dbp=new Promise((res,rej)=>{try{const r=indexedDB.open('soundpad',1);r.onupgradeneeded=()=>{r.result.createObjectStore('sounds',{keyPath:'id'});r.result.createObjectStore('kv')};r.onsuccess=()=>res(r.result);r.onerror=()=>rej(r.error)}catch(e){rej(e)}});return dbp}
async function tx(store,mode,fn){try{const d=await db();return await new Promise((res,rej)=>{const t=d.transaction(store,mode);const r=fn(t.objectStore(store));t.oncomplete=()=>res(r&&r.result);t.onerror=()=>rej(t.error)})}catch(e){console.warn(e)}}
const saveSound=s=>tx('sounds','readwrite',st=>st.put({id:s.id,name:s.name,vol:s.vol,key:s.key,blob:s.blob,order:s.order}));
const delSound=id=>tx('sounds','readwrite',st=>st.delete(id));
let svT;const saveSettings=()=>{clearTimeout(svT);svT=setTimeout(()=>tx('kv','readwrite',st=>st.put(S,'settings')),200)};

/* ---------- audio ---------- */
const AC=window.AudioContext||window.webkitAudioContext;
const ctxOut=new AC({latencyHint:'interactive'}),ctxMon=new AC({latencyHint:'interactive'});
const outBus=ctxOut.createGain(),sfxOut=ctxOut.createGain(),micG=ctxOut.createGain(),monG=ctxMon.createGain();
sfxOut.connect(outBus);micG.connect(outBus);monG.connect(ctxMon.destination);
let fallbackEl=null;
if(typeof ctxOut.setSinkId==='function')outBus.connect(ctxOut.destination);
else{const d=ctxOut.createMediaStreamDestination();outBus.connect(d);fallbackEl=new Audio();fallbackEl.srcObject=d.stream}
function applyGains(){sfxOut.gain.value=S.outVol/100;micG.gain.value=S.micOn?S.micVol/100:0;monG.gain.value=S.monOn?S.monVol/100:0}
const resume=()=>{ctxOut.resume();ctxMon.resume();fallbackEl&&fallbackEl.play().catch(()=>{})};
const labelOf=id=>(devs.find(d=>d.deviceId===id)||{}).label||'';
let outOk=false;
async function setOut(id){
  try{if(fallbackEl){await fallbackEl.setSinkId(id||'');fallbackEl.play().catch(()=>{})}else await ctxOut.setSinkId(id||'');
    outOk=!!id;note('#outNote',id?'Enviando para '+labelOf(id)+'.':'Saída padrão: os sons ainda não vão para o microfone.',id?'ok':'')}
  catch(e){outOk=false;note('#outNote','Não consegui usar esse dispositivo ('+e.message+').','warn')}
  status();
}
let micStream=null,micNode=null;
async function setMic(){
  if(micNode){micNode.disconnect();micNode=null}if(micStream){micStream.getTracks().forEach(t=>t.stop());micStream=null}
  if(S.micOn){try{micStream=await navigator.mediaDevices.getUserMedia({audio:{deviceId:S.micId?{exact:S.micId}:undefined,echoCancellation:false,noiseSuppression:true,autoGainControl:false}});micNode=ctxOut.createMediaStreamSource(micStream);micNode.connect(micG)}
    catch(e){S.micOn=false;$('#micOn').checked=false;note('#micNote','Microfone bloqueado ('+e.message+').','warn')}}
  applyGains();
}

/* ---------- devices & modes ---------- */
const MODES={
  vm:{out:[/voicemeeter aux input|vaio3/i,/voicemeeter input|voicemeeter vaio/i],mic:false,mon:false,text:'Sons vão para a faixa AUX do Voicemeeter. Sua voz e o fone ficam por conta dele.'},
  cable:{out:[/cable input/i],mic:true,mon:true,text:'Sons e sua voz vão juntos pelo CABLE. No jogo use CABLE Output como microfone.'},
  outro:{out:[],mic:false,mon:true,text:'Escolha manualmente a saída que vai para o seu microfone.'}
};
function pickOut(mode){const outs=devs.filter(d=>d.kind==='audiooutput'&&d.deviceId&&d.deviceId!=='default');for(const re of MODES[mode].out){const d=outs.find(x=>re.test(x.label));if(d)return d.deviceId}return ''}
function setMode(mode,applyDefaults){
  S.mode=mode;$$('.seg button').forEach(b=>b.setAttribute('aria-pressed',b.dataset.mode===mode));
  $('#modeNote').textContent=MODES[mode].text;
  if(applyDefaults){const id=pickOut(mode);if(id||mode!=='outro')S.outId=id;S.micOn=MODES[mode].mic;S.monOn=MODES[mode].mon;
    $('#outSel').value=S.outId;$('#micOn').checked=S.micOn;$('#monOn').checked=S.monOn;setOut(S.outId);setMic();
    if(mode!=='outro'&&!id)note('#outNote',mode==='vm'?'Não achei o Voicemeeter. Ele está instalado e aberto?':'Não achei o CABLE Input. O VB-Cable está instalado?','warn')}
  $('#micNote').textContent=mode==='vm'?'Com Voicemeeter deixe desligado: sua voz já passa por ele.':'Mistura seu microfone real com os sons.';
  saveSettings();
}
async function listDevices(){
  try{devs=await navigator.mediaDevices.enumerateDevices()}catch(e){devs=[]}
  const outs=devs.filter(d=>d.kind==='audiooutput'&&d.deviceId&&d.deviceId!=='default'),ins=devs.filter(d=>d.kind==='audioinput'&&d.deviceId&&d.deviceId!=='default');
  const named=devs.some(d=>d.label);
  fill('#outSel',[{deviceId:'',label:'Saída padrão do sistema'},...outs],S.outId);
  fill('#micSel',[{deviceId:'',label:'Microfone padrão'},...ins],S.micId);
  if(!named){showPerm();return setOut(S.outId)}
  note('#permNote','','');
  if(!S.mode){const m=devs.some(d=>/voicemeeter/i.test(d.label))?'vm':devs.some(d=>/cable (input|output)/i.test(d.label))?'cable':'outro';setMode(m,true)}
  else{setMode(S.mode,false);if(!S.outId&&S.mode!=='outro'){S.outId=pickOut(S.mode);$('#outSel').value=S.outId}setOut(S.outId)}
}
function fill(sel,list,val){const el=$(sel);el.innerHTML='';for(const d of list){const o=document.createElement('option');o.value=d.deviceId;o.textContent=d.label||'Dispositivo sem nome';el.append(o)}el.value=list.some(d=>d.deviceId===val)?val:''}
async function askPerm(){try{const s=await navigator.mediaDevices.getUserMedia({audio:true});s.getTracks().forEach(t=>t.stop());await listDevices();return true}catch(e){note('#permNote','Acesso aos dispositivos negado. Sem ele não consigo achar o Voicemeeter/VB-Cable.','warn');return false}}
function showPerm(){const p=$('#permNote');p.className='note warn';p.textContent='Libere o acesso aos dispositivos de áudio para achar o Voicemeeter/VB-Cable. ';const b=document.createElement('button');b.className='link';b.textContent='Liberar acesso';b.onclick=askPerm;p.append(b)}
function note(sel,t,cls){const n=$(sel);n.textContent=t;n.className='note '+(cls||'')}
navigator.mediaDevices?.addEventListener?.('devicechange',listDevices);

/* ---------- playback ---------- */
async function decode(s){if(s.buf)return s.buf;const ab=await s.blob.arrayBuffer();s.buf=await ctxMon.decodeAudioData(ab);return s.buf}
async function play(s){
  resume();let buf;try{buf=await decode(s)}catch(e){setDur(s,'formato inválido');return}
  if(!S.overlap)stopAll();else stop(s.id);
  const srcs=[],gains=[];
  for(const [ctx,dest] of [[ctxOut,sfxOut],[ctxMon,monG]]){const src=ctx.createBufferSource(),g=ctx.createGain();src.buffer=buf;g.gain.value=s.vol/100;src.connect(g).connect(dest);src.start();srcs.push(src);gains.push(g)}
  const inst={srcs,gains,start:performance.now(),dur:buf.duration*1000};
  srcs[0].onended=()=>{const l=playing.get(s.id);if(l){const i=l.indexOf(inst);if(i>=0)l.splice(i,1);if(!l.length)playing.delete(s.id)}paint()};
  playing.set(s.id,[...(playing.get(s.id)||[]),inst]);
  const el=grid.querySelector(`[data-id="${s.id}"]`);if(el){el.classList.add('hit');setTimeout(()=>el.classList.remove('hit'),90)}
  paint();tick();
}
function stop(id){for(const i of playing.get(id)||[])i.srcs.forEach(x=>{try{x.onended=null;x.stop()}catch(e){}});playing.delete(id)}
function stopAll(){for(const id of [...playing.keys()])stop(id);paint()}
let raf=0;function tick(){cancelAnimationFrame(raf);const step=()=>{const now=performance.now();for(const el of grid.querySelectorAll('.pad')){const l=playing.get(el.dataset.id),f=el.querySelector('.fill');if(l&&l.length){const i=l[l.length-1];f.style.width=Math.min(100,(now-i.start)/i.dur*100)+'%'}else f.style.width='0'}if(playing.size)raf=requestAnimationFrame(step)};step()}
function paint(){for(const el of grid.querySelectorAll('.pad')){const on=playing.has(el.dataset.id);el.classList.toggle('playing',on);const p=el.querySelector('.play');p.textContent=on?'■':'▶';p.setAttribute('aria-label',on?'Parar':'Tocar')}$('#lamp').classList.toggle('on',playing.size>0)}
function setDur(s,t){const e=grid.querySelector(`[data-id="${s.id}"] .dur`);if(e)e.textContent=t}

/* ---------- keys ---------- */
const VK={Space:32,Enter:13,Tab:9,ArrowLeft:37,ArrowUp:38,ArrowRight:39,ArrowDown:40,Home:36,End:35,PageUp:33,PageDown:34,Insert:45,Delete:46,Minus:189,Equal:187,Comma:188,Period:190,Slash:191,Semicolon:186,Quote:222,BracketLeft:219,BracketRight:221,Backslash:220,Backquote:192,IntlBackslash:226,NumpadAdd:107,NumpadSubtract:109,NumpadMultiply:106,NumpadDivide:111,NumpadDecimal:110,NumpadEnter:13,Pause:19};
function vkOf(code){let m;if(m=code.match(/^Key([A-Z])$/))return m[1].charCodeAt(0);if(m=code.match(/^Digit(\d)$/))return 48+ +m[1];if(m=code.match(/^Numpad(\d)$/))return 96+ +m[1];if(m=code.match(/^F(\d{1,2})$/))return 111+ +m[1];return VK[code]||0}
const NAMES={Space:'Espaço',ArrowLeft:'←',ArrowUp:'↑',ArrowRight:'→',ArrowDown:'↓',NumpadAdd:'Num +',NumpadSubtract:'Num -',NumpadMultiply:'Num *',NumpadDivide:'Num /',NumpadDecimal:'Num ,',NumpadEnter:'Num Enter',Minus:'-',Equal:'=',Comma:',',Period:'.',Slash:';',Semicolon:'Ç',Quote:'~',BracketLeft:'´',BracketRight:'[',Backslash:']',Backquote:"'",IntlBackslash:'\\',IntlRo:'/'};
function keyName(code){let m;if(m=code.match(/^Key([A-Z])$/))return m[1];if(m=code.match(/^Digit(\d)$/))return m[1];if(m=code.match(/^Numpad(\d)$/))return 'Num '+m[1];return NAMES[code]||code}
const ACC={Space:'Space',ArrowLeft:'Left',ArrowUp:'Up',ArrowRight:'Right',ArrowDown:'Down',NumpadAdd:'numadd',NumpadSubtract:'numsub',NumpadMultiply:'nummult',NumpadDivide:'numdiv',NumpadDecimal:'numdec',Home:'Home',End:'End',PageUp:'PageUp',PageDown:'PageDown',Insert:'Insert',Delete:'Delete'};
function accPart(code){let m;if(m=code.match(/^Key([A-Z])$/))return m[1];if(m=code.match(/^Digit(\d)$/))return m[1];if(m=code.match(/^Numpad(\d)$/))return 'num'+m[1];if(/^F\d{1,2}$/.test(code))return code;return ACC[code]||null}
function makeKey(e){const vk=vkOf(e.code)?(e.keyCode||vkOf(e.code)):(e.code==='IntlRo'?193:0);if(!vk)return null;
  const mods=(e.altKey?1:0)|(e.ctrlKey?2:0)|(e.shiftKey?4:0)|(e.metaKey?8:0);
  const ml=[e.ctrlKey&&'Ctrl',e.altKey&&'Alt',e.shiftKey&&'Shift',e.metaKey&&'Win'].filter(Boolean);
  const ap=accPart(e.code),am=[e.ctrlKey&&'Ctrl',e.altKey&&'Alt',e.shiftKey&&'Shift',e.metaKey&&'Super'].filter(Boolean);
  return {code:e.code,ctrl:e.ctrlKey,alt:e.altKey,shift:e.shiftKey,meta:e.metaKey,vk,mods,label:[...ml,keyName(e.code)].join('+'),accel:ap&&am.length>=2?[...am,ap].join('+'):null}}
const same=(k,e)=>k&&k.code===e.code&&!!k.ctrl===e.ctrlKey&&!!k.alt===e.altKey&&!!k.shift===e.shiftKey&&!!k.meta===e.metaKey;
const MODK=/^(Control|Alt|Shift|Meta|OS)(Left|Right)$/;
function startRecording(id){recording=id;suspendGlobals();render();if(id==='stop')$('#stopKeyLbl').textContent='Pressione…'}
addEventListener('keydown',e=>{
  if(recording){if(MODK.test(e.code))return;e.preventDefault();e.stopPropagation();const r=recording;recording=null;
    if(e.code!=='Escape'){const k=e.code==='Backspace'?null:makeKey(e);
      if(e.code==='Backspace'||k){for(const o of sounds)if(k&&o.id!==r&&o.key&&o.key.label===k.label){o.key=null;saveSound(o)}
        if(k&&r!=='stop'&&S.stopKey&&S.stopKey.label===k.label)S.stopKey=null;
        if(r==='stop'){S.stopKey=k;saveSettings()}else{const s=sounds.find(x=>x.id===r);if(s){s.key=k;saveSound(s)}}}}
    render();syncGlobals();return}
  if(e.target.closest('input:not([type=range]):not([type=checkbox]),textarea,select,dialog[open]'))return;
  if(e.repeat)return;
  if(same(S.stopKey,e)&&!globals.has('__stop')){e.preventDefault();stopAll();return}
  const s=sounds.find(x=>same(x.key,e));if(s&&!globals.has(s.id)){e.preventDefault();play(s)}
},true);

/* ---------- global hotkeys: local helper (.bat) or Claude desktop app ---------- */
let gsQ=Promise.resolve();
function bindList(){const l=sounds.filter(s=>s.key).map(s=>[s.id,s.key]);if(S.stopKey)l.push(['__stop',S.stopKey]);return l}
function suspendGlobals(){gsQ=gsQ.then(async()=>{globals=new Set();
  if(helper.on){try{await fetch('/api/binds',{method:'POST',body:''})}catch(e){}}
  else if(desktop&&desktop.globalShortcut){try{await desktop.globalShortcut.unregisterAll()}catch(e){}}})}
function syncGlobals(){gsQ=gsQ.then(async()=>{
  if(helper.on){
    const body=bindList().map(([id,k])=>`${id}|${k.vk||vkOf(k.code)}|${k.mods!=null?k.mods:(k.alt?1:0)|(k.ctrl?2:0)|(k.shift?4:0)|(k.meta?8:0)}`).join('\n');
    try{const r=await fetch('/api/binds',{method:'POST',body});globals=new Set((await r.text()).split('\n').filter(Boolean))}catch(e){globals=new Set()}
  }else if(desktop&&desktop.globalShortcut){
    let st='unavailable';try{st=await desktop.permissions.state('shortcuts')}catch(e){}
    if(st==='granted'){try{await desktop.globalShortcut.unregisterAll()}catch(e){}globals=new Set();
      for(const [id,k] of bindList())if(k.accel){try{if(await desktop.globalShortcut.register(k.accel,()=>onGlobal(id)))globals.add(id)}catch(e){}}}
  }
  render();status();
})}
function onGlobal(id){if(recording)return;if(id==='__stop')return stopAll();const s=sounds.find(x=>x.id===id);if(s)play(s)}
async function pollLoop(){
  for(;;){try{const r=await fetch('/api/poll',{cache:'no-store'});if(!r.ok)throw 0;const t=await r.text();if(!helper.on){helper.on=true;syncGlobals()}helper.fails=0;for(const id of t.split('\n').filter(Boolean))onGlobal(id)}
    catch(e){helper.fails++;if(helper.fails>=3&&helper.on){helper.on=false;globals=new Set();render();status()}await new Promise(r=>setTimeout(r,1500))}}
}
async function detectHelper(){try{const r=await fetch('/api/ping',{cache:'no-store'});if(r.ok&&(await r.text()).trim()==='ok'){helper.on=true;pollLoop();return true}}catch(e){}return false}

/* ---------- status ---------- */
function status(){
  const o=$('#sOut'),d=$('#dOut');o.textContent=outOk?'Saída: '+labelOf(S.outId):'Saída: padrão do sistema';d.className='dot '+(outOk?'ok':'warn');
  const k=$('#sKeys'),dk=$('#dKeys'),n=bindList().length;
  if(helper.on||(desktop&&desktop.globalShortcut)){k.textContent=`Atalhos globais: ${globals.size} de ${n} ativos`;dk.className='dot '+(n&&globals.size<n?'warn':'ok')}
  else{k.textContent='Atalhos só com a janela em foco';dk.className='dot'}
  $('#sCount').textContent=sounds.length+(sounds.length===1?' som':' sons');
}

/* ---------- render ---------- */
const fmt=sec=>isFinite(sec)?Math.floor(sec/60)+':'+String(Math.round(sec%60)).padStart(2,'0'):'';
function render(){
  grid.innerHTML='';$('#empty').hidden=sounds.length>0;
  const list=sounds.filter(s=>!query||s.name.toLowerCase().includes(query));
  const anyGlobal=helper.on||(desktop&&desktop.globalShortcut);
  for(const s of list){
    const el=document.createElement('div');el.className='pad';el.dataset.id=s.id;
    el.innerHTML=`<div class="glow"></div><div class="fill"></div>
      <div class="top"><button class="play" aria-label="Tocar">▶</button><input class="pname" aria-label="Nome do som"></div>
      <div class="meta"><button class="kb"></button><span class="tg"></span><span class="dur"></span></div>
      <div class="vol"><span>Vol</span><input type="range" min="0" max="200" aria-label="Volume do som"><output></output><button class="del" aria-label="Remover som">✕</button></div>`;
    const nm=el.querySelector('.pname');nm.value=s.name;nm.title=s.name;
    nm.onchange=()=>{s.name=nm.value.trim()||s.name;saveSound(s)};nm.onkeydown=e=>{if(e.key==='Enter')nm.blur()};
    el.querySelector('.play').onclick=()=>playing.has(s.id)?(stop(s.id),paint()):play(s);
    const r=el.querySelector('input[type=range]'),o=el.querySelector('output');r.value=s.vol;o.textContent=s.vol+'%';
    r.oninput=()=>{s.vol=+r.value;o.textContent=s.vol+'%';for(const i of playing.get(s.id)||[])i.gains.forEach(g=>g.gain.value=s.vol/100)};r.onchange=()=>saveSound(s);
    const kb=el.querySelector('.kb');
    if(recording===s.id){kb.textContent='Pressione uma tecla…';kb.classList.add('rec')}else if(s.key)kb.textContent=s.key.label;else{kb.textContent='+ Atalho';kb.classList.add('unset')}
    kb.title='Definir atalho';kb.onclick=()=>startRecording(s.id);
    const tg=el.querySelector('.tg');
    if(s.key&&globals.has(s.id)){tg.className='tag g';tg.textContent='global'}
    else if(s.key&&helper.on&&recording==null){tg.className='tag w';tg.textContent='em uso por outro app';tg.title='Outro programa já usa essa tecla. Escolha outra.'}
    else if(s.key&&anyGlobal&&!s.key.accel&&!helper.on){tg.className='tag w';tg.textContent='só em foco';tg.title='Use duas modificadoras + tecla, ex.: Ctrl+Shift+1'}
    el.querySelector('.dur').textContent=s.buf?fmt(s.buf.duration):'';
    const d=el.querySelector('.del');d.onclick=()=>{if(!d.classList.contains('confirm')){d.classList.add('confirm');d.textContent='Remover?';setTimeout(()=>{d.classList.remove('confirm');d.textContent='✕'},3000);return}
      stop(s.id);sounds=sounds.filter(x=>x!==s);delSound(s.id);render();syncGlobals()};
    grid.append(el);
  }
  if(sounds.length){const drop=document.createElement('button');drop.className='drop';drop.innerHTML='<span><b>+</b>Arraste áudios aqui<br>ou clique para escolher</span>';drop.onclick=()=>fileIn.click();grid.append(drop)}
  $('#stopKeyLbl').textContent=recording==='stop'?'Pressione…':S.stopKey?S.stopKey.label:'';
  paint();if(playing.size)tick();status();
  for(const s of list)if(!s.buf)decode(s).then(()=>setDur(s,fmt(s.buf.duration))).catch(()=>setDur(s,'formato inválido'));
}

/* ---------- files ---------- */
async function addFiles(files){
  let n=sounds.reduce((m,s)=>Math.max(m,s.order||0),0);
  for(const f of files){if(!/^audio\//.test(f.type)&&!/\.(mp3|wav|ogg|m4a|aac|flac|webm|opus)$/i.test(f.name))continue;
    const s={id:(crypto.randomUUID?crypto.randomUUID():String(Date.now())+Math.random().toString(36).slice(2)),name:f.name.replace(/\.[^.]+$/,''),vol:100,key:null,blob:f,order:++n};
    sounds.push(s);await saveSound(s)}
  render();
}
$('#addBtn').onclick=$('#emptyAdd').onclick=()=>fileIn.click();
fileIn.onchange=()=>{addFiles([...fileIn.files]);fileIn.value=''};
addEventListener('dragover',e=>{e.preventDefault();document.body.classList.add('dragging')});
addEventListener('dragleave',e=>{if(!e.relatedTarget)document.body.classList.remove('dragging')});
addEventListener('drop',e=>{e.preventDefault();document.body.classList.remove('dragging');addFiles([...e.dataTransfer.files])});

/* ---------- controls ---------- */
function bindRange(id){const r=$('#'+id),o=$('#'+id+'O');r.value=S[id];o.textContent=S[id]+'%';r.oninput=()=>{S[id]=+r.value;o.textContent=S[id]+'%';applyGains();saveSettings()}}
$('#q').oninput=e=>{query=e.target.value.trim().toLowerCase();render()};
$('#stopAll').onclick=stopAll;
$('#stopAll').oncontextmenu=e=>{e.preventDefault();startRecording('stop')};
$$('.seg button').forEach(b=>b.onclick=()=>setMode(b.dataset.mode,true));
$('#outSel').onchange=e=>{S.outId=e.target.value;saveSettings();setOut(S.outId)};
$('#micSel').onchange=e=>{S.micId=e.target.value;saveSettings();setMic()};
$('#micOn').onchange=e=>{S.micOn=e.target.checked;saveSettings();resume();setMic()};
$('#monOn').onchange=e=>{S.monOn=e.target.checked;saveSettings();applyGains()};
$('#overlap').onchange=e=>{S.overlap=e.target.checked;saveSettings()};
addEventListener('pointerdown',resume);

/* ---------- dialogs ---------- */
$$('[data-open]').forEach(b=>b.onclick=()=>{const d=$('#'+b.dataset.open);if(d.id==='fb')buildFb();d.showModal()});
$$('[data-close]').forEach(b=>b.onclick=()=>b.closest('dialog').close());
$$('dialog').forEach(d=>d.addEventListener('click',e=>{if(e.target===d)d.close()}));
$$('[data-tab]').forEach(b=>b.onclick=()=>{$$('[data-tab]').forEach(x=>x.setAttribute('aria-selected',x===b));$$('[data-pane]').forEach(p=>p.hidden=p.dataset.pane!==b.dataset.tab)});
let stars=0;const sw=$('#stars');for(let i=1;i<=5;i++){const b=document.createElement('button');b.textContent=i;b.setAttribute('aria-label','Nota '+i);b.onclick=()=>{stars=i;[...sw.children].forEach((c,j)=>c.classList.toggle('on',j<i));buildFb()};sw.append(b)}
['#fbName','#fbText'].forEach(s=>$(s).oninput=buildFb);$('#fbChecks').onchange=buildFb;
function buildFb(){
  const ok=$$('#fbChecks input').map(c=>(c.checked?'[x] ':'[ ] ')+c.value);
  const virt=devs.filter(d=>/voicemeeter|cable/i.test(d.label)).map(d=>d.label);
  const t=['SOUNDLUDU — FEEDBACK (v'+VERSION+')','Testador: '+($('#fbName').value.trim()||'—'),'Nota: '+(stars?stars+'/5':'—'),'Configuração: '+({vm:'Voicemeeter',cable:'VB-Cable',outro:'Outro'}[S.mode]||'—'),'',
    'O que funcionou:',...ok,'','Comentários:',$('#fbText').value.trim()||'—','',
    '--- Diagnóstico ---','Navegador: '+navigator.userAgent.replace(/^Mozilla\/5\.0 /,''),'Modo: '+(helper.on?'app .bat (atalhos globais)':desktop&&desktop.globalShortcut?'app Claude':'navegador'),
    'Saída: '+(labelOf(S.outId)||'padrão'),'Dispositivos virtuais: '+(virt.join(' | ')||'nenhum encontrado'),
    'Mixar microfone: '+(S.micOn?'sim':'não')+' · Monitor: '+(S.monOn?'sim':'não'),'Atalhos: '+globals.size+' globais de '+bindList().length,'Sons carregados: '+sounds.length].join('\n');
  $('#fbOut').value=t;return t}
$('#fbCopy').onclick=async()=>{const t=buildFb();try{await navigator.clipboard.writeText(t);$('#fbMsg').textContent='Copiado! Cole no Discord/WhatsApp.'}catch(e){const o=$('#fbOut');o.focus();o.select();$('#fbMsg').textContent='Selecionei o texto: aperte Ctrl+C.'}};
$('#fbSave').onclick=()=>{const a=document.createElement('a');a.href=URL.createObjectURL(new Blob([buildFb()],{type:'text/plain'}));a.download='feedback-soundludu.txt';document.body.append(a);a.click();a.remove();$('#fbMsg').textContent='Se nada baixou, use Copiar.'};

/* ---------- icon ---------- */
function drawIcon(){return new Promise(res=>{const img=new Image();img.onload=()=>{const c=document.createElement('canvas');c.width=c.height=256;c.getContext('2d').drawImage(img,0,0,256,256);res(c.toDataURL('image/png'))};img.onerror=()=>res(null);img.src=document.querySelector('link[rel=icon]').href})}

/* ---------- updates (app .bat) ---------- */
const newer=(a,b)=>{const x=String(a).split('.').map(n=>parseInt(n)||0),y=String(b).split('.').map(n=>parseInt(n)||0);for(let i=0;i<Math.max(x.length,y.length);i++){if((x[i]||0)!==(y[i]||0))return (x[i]||0)>(y[i]||0)}return false};
let updInfo=null,updSkip='';
async function checkUpdate(){
  if(!helper.on)return;
  try{const r=await fetch('/api/update/check',{cache:'no-store'});if(!r.ok)return;const j=JSON.parse(await r.text());
    if(j&&j.version&&newer(j.version,VERSION)&&j.version!==updSkip){updInfo=j;$('#updTitle').textContent='Nova versão '+j.version+' disponível (você tem a '+VERSION+')';$('#updNotes').textContent=j.notes||'';$('#upd').hidden=false}}catch(e){}
}
$('#updLater').onclick=()=>{updSkip=updInfo&&updInfo.version;$('#upd').hidden=true};
$('#updGo').onclick=async()=>{
  const go=$('#updGo');go.disabled=true;$('#updLater').hidden=true;go.textContent='Baixando…';
  let t='';try{const r=await fetch('/api/update/apply',{method:'POST'});t=(await r.text()).trim()}catch(e){t='erro: '+e.message}
  if(t!=='ok'){go.disabled=false;go.textContent='Tentar de novo';$('#updLater').hidden=false;$('#updNotes').textContent='Não deu certo: '+t;return}
  stopAll();go.textContent='Reiniciando…';$('#updNotes').textContent='Seus sons e atalhos continuam salvos.';
  const t0=Date.now();await new Promise(r=>setTimeout(r,2500));
  for(;;){try{const r=await fetch('/api/ping',{cache:'no-store'});if(r.ok){location.reload();return}}catch(e){}if(Date.now()-t0>60000){$('#updNotes').textContent='Demorou demais. Feche e abra o SoundLudu pelo atalho.';return}await new Promise(r=>setTimeout(r,800))}
};

/* ---------- boot ---------- */
(async()=>{
  const saved=await tx('kv','readonly',st=>st.get('settings'));if(saved)Object.assign(S,saved);
  const rows=await tx('sounds','readonly',st=>st.getAll());if(rows)sounds=rows.sort((a,b)=>(a.order||0)-(b.order||0));
  ['outVol','micVol','monVol'].forEach(bindRange);
  $('#monOn').checked=S.monOn;$('#overlap').checked=S.overlap;$('#micOn').checked=S.micOn;
  if(S.mode)setMode(S.mode,false);
  applyGains();render();
  const h=await detectHelper();
  await listDevices();
  if(h&&!devs.some(d=>d.label))await askPerm();
  if(S.micOn)setMic();
  if(h){syncGlobals();checkUpdate();setInterval(checkUpdate,30*60*1000)}
  if(!sounds.length&&!saved)$('#help').showModal();
})();
(async()=>{
  if(!window.claude||!claude.use)return;
  desktop=await claude.use('desktop').catch(()=>null);
  if(desktop&&desktop.globalShortcut&&desktop.window){drawIcon().then(u=>u&&desktop.app.dock.setIcon(u)).catch(()=>{});
    let st='unavailable';try{st=await desktop.permissions.state('shortcuts')}catch(e){}
    if(st==='prompt'){const b=document.createElement('button');b.textContent='Ativar atalhos globais';b.className='red';b.onclick=async()=>{try{await desktop.permissions.request(['shortcuts'])}catch(e){}b.remove();syncGlobals()};$('footer .sp').after(b)}
    syncGlobals();
  }
})();
}
</script>
</body>
</html>
::END-FILE index.html
::BEGIN-FILE server.ps1
# SoundLudu - servidor local + atalhos globais + atualizacoes
param([switch]$NoOpen)
$ErrorActionPreference = 'Stop'
$dir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$port = 47821
$url  = "http://localhost:$port/"
$log  = Join-Path $dir 'log.txt'
$updateBase = 'https://raw.githubusercontent.com/Luduvicu/soundludu/main/app/'

function Show-Error($msg) {
  try { Add-Content -Path $log -Value ("[{0}] {1}" -f (Get-Date), $msg) } catch {}
  try {
    Add-Type -AssemblyName System.Windows.Forms
    [System.Windows.Forms.MessageBox]::Show($msg, 'SoundLudu', 'OK', 'Error') | Out-Null
  } catch {}
}

function Open-App {
  $prof = Join-Path $dir 'perfil-navegador'
  $candidates = @(
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
  )
  $exe = $candidates | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
  if ($exe) {
    $flags = @(
      "--app=$url",
      "--user-data-dir=`"$prof`"",
      '--no-first-run', '--no-default-browser-check',
      '--window-size=1280,820',
      '--autoplay-policy=no-user-gesture-required',
      '--disable-background-timer-throttling',
      '--disable-renderer-backgrounding',
      '--disable-backgrounding-occluded-windows'
    )
    Start-Process -FilePath $exe -ArgumentList $flags | Out-Null
  } else {
    Start-Process $url | Out-Null
  }
}

# Ja esta rodando? So abre a janela.
try {
  $r = Invoke-WebRequest -Uri ($url + 'api/ping') -UseBasicParsing -TimeoutSec 1
  if ($r.Content -eq 'ok') { if (-not $NoOpen) { Open-App }; exit 0 }
} catch {}

$code = @'
using System;
using System.IO;
using System.Net;
using System.Text;
using System.Threading;
using System.Collections.Generic;
using System.Collections.Concurrent;
using System.Runtime.InteropServices;
using System.Diagnostics;
using System.Security.Cryptography;

namespace SoundLuduTeste {
  public static class Host {
    [StructLayout(LayoutKind.Sequential)]
    struct MSG { public IntPtr hwnd; public uint message; public IntPtr wParam; public IntPtr lParam; public uint time; public int x; public int y; }
    [DllImport("user32.dll")] static extern bool RegisterHotKey(IntPtr hWnd, int id, uint mods, uint vk);
    [DllImport("user32.dll")] static extern bool UnregisterHotKey(IntPtr hWnd, int id);
    [DllImport("user32.dll")] static extern int GetMessage(out MSG m, IntPtr hWnd, uint min, uint max);
    [DllImport("user32.dll")] static extern bool PeekMessage(out MSG m, IntPtr hWnd, uint min, uint max, uint remove);
    [DllImport("user32.dll")] static extern bool PostThreadMessage(uint tid, uint msg, IntPtr w, IntPtr l);
    [DllImport("kernel32.dll")] static extern uint GetCurrentThreadId();

    const uint WM_HOTKEY = 0x0312, WM_APPLY = 0x8001, MOD_NOREPEAT = 0x4000;
    static uint hotTid;
    static readonly ManualResetEvent hotReady = new ManualResetEvent(false);
    static readonly AutoResetEvent applied = new AutoResetEvent(false);
    static readonly object bindLock = new object();
    static string[] pending = new string[0];
    static string[] active = new string[0];
    static string okList = "";
    static readonly BlockingCollection<string> events = new BlockingCollection<string>();
    static long lastSeen = DateTime.UtcNow.Ticks;
    static HttpListener listener;
    static string root, origin, updBase;
    static readonly object updLock = new object();
    static readonly string[] allowed = { "index.html", "server.ps1", "icon.ico", "iniciar.vbs" };

    public static bool Start(string rootDir, int port, string updateBase) {
      try { ServicePointManager.SecurityProtocol |= SecurityProtocolType.Tls12; } catch { }
      updBase = updateBase;
      root = Path.GetFullPath(rootDir);
      origin = "http://localhost:" + port;
      listener = new HttpListener();
      listener.Prefixes.Add(origin + "/");
      try { listener.Start(); } catch { return false; }
      var t = new Thread(HotLoop); t.IsBackground = true; t.Start();
      hotReady.WaitOne(3000);
      return true;
    }

    public static void Serve(int idleExitSeconds) {
      var w = new Thread(() => {
        while (true) {
          Thread.Sleep(2000);
          long idle = (DateTime.UtcNow.Ticks - Interlocked.Read(ref lastSeen)) / TimeSpan.TicksPerSecond;
          if (idle > idleExitSeconds) { Environment.Exit(0); }
        }
      });
      w.IsBackground = true; w.Start();
      while (true) {
        HttpListenerContext ctx;
        try { ctx = listener.GetContext(); } catch { continue; }
        ThreadPool.QueueUserWorkItem(_ => Handle(ctx));
      }
    }

    static void HotLoop() {
      MSG m;
      PeekMessage(out m, IntPtr.Zero, 0, 0, 0);
      hotTid = GetCurrentThreadId();
      hotReady.Set();
      while (GetMessage(out m, IntPtr.Zero, 0, 0) > 0) {
        if (m.message == WM_HOTKEY) {
          int id = m.wParam.ToInt32();
          string[] a = active;
          if (id >= 1 && id <= a.Length) events.Add(a[id - 1]);
        } else if (m.message == WM_APPLY) {
          Apply();
        }
      }
    }

    static void Apply() {
      for (int i = 1; i <= active.Length; i++) UnregisterHotKey(IntPtr.Zero, i);
      var ids = new List<string>(); var ok = new List<string>();
      foreach (var line in pending) {
        var p = line.Trim().Split('|');
        if (p.Length < 3 || p[0].Length == 0) continue;
        uint vk, mods;
        if (!uint.TryParse(p[1], out vk) || !uint.TryParse(p[2], out mods) || vk == 0) continue;
        ids.Add(p[0]);
        if (RegisterHotKey(IntPtr.Zero, ids.Count, (mods & 0xF) | MOD_NOREPEAT, vk)) ok.Add(p[0]);
      }
      active = ids.ToArray();
      okList = string.Join("\n", ok.ToArray());
      applied.Set();
    }

    static byte[] Get(string name) {
      using (var wc = new WebClient()) {
        wc.Headers["User-Agent"] = "SoundLudu";
        return wc.DownloadData(updBase + name + "?t=" + DateTime.UtcNow.Ticks);
      }
    }

    static string Sha(byte[] b) {
      using (var h = SHA256.Create()) return BitConverter.ToString(h.ComputeHash(b)).Replace("-", "").ToLowerInvariant();
    }

    static string ApplyUpdate() {
      lock (updLock) {
        string man = Encoding.UTF8.GetString(Get("manifest.txt"));
        string ver = null; var files = new Dictionary<string, byte[]>();
        foreach (var raw in man.Split('\n')) {
          string line = raw.Trim();
          if (line.Length == 0) continue;
          if (line.StartsWith("version ")) { ver = line.Substring(8).Trim(); continue; }
          var p = line.Split(new[] { ' ' }, 2, StringSplitOptions.RemoveEmptyEntries);
          if (p.Length != 2) continue;
          string name = p[1].Trim();
          if (Array.IndexOf(allowed, name) < 0) continue;
          byte[] data = Get(name);
          if (Sha(data) != p[0].Trim().ToLowerInvariant()) return "erro: download corrompido (" + name + "), tente de novo";
          files[name] = data;
        }
        if (ver == null || !files.ContainsKey("index.html") || !files.ContainsKey("server.ps1")) return "erro: manifesto invalido";
        foreach (var kv in files) {
          string dst = Path.Combine(root, kv.Key);
          if (File.Exists(dst)) File.Copy(dst, dst + ".bak", true);
          File.WriteAllBytes(dst, kv.Value);
        }
        File.WriteAllText(Path.Combine(root, "version.txt"), ver);
        return "ok";
      }
    }

    static void Restart() {
      string ps = Path.Combine(root, "server.ps1").Replace("'", "''");
      var psi = new ProcessStartInfo("powershell.exe",
        "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command \"Start-Sleep -Milliseconds 1500; & '" + ps + "' -NoOpen\"");
      psi.UseShellExecute = false; psi.CreateNoWindow = true;
      Process.Start(psi);
      var t = new Thread(() => { Thread.Sleep(400); Environment.Exit(0); });
      t.Start();
    }

    static void Send(HttpListenerResponse res, string type, string text) {
      byte[] b = Encoding.UTF8.GetBytes(text);
      res.ContentType = type;
      res.AddHeader("Cache-Control", "no-store");
      res.ContentLength64 = b.Length;
      res.OutputStream.Write(b, 0, b.Length);
      res.Close();
    }

    static void Handle(HttpListenerContext ctx) {
      Interlocked.Exchange(ref lastSeen, DateTime.UtcNow.Ticks);
      var req = ctx.Request; var res = ctx.Response;
      try {
        string path = req.Url.AbsolutePath;
        if (path.StartsWith("/api/")) {
          string o = req.Headers["Origin"];
          if (o != null && o != origin) { res.StatusCode = 403; res.Close(); return; }
          if (path == "/api/ping") { Send(res, "text/plain", "ok"); return; }
          if (path == "/api/binds" && req.HttpMethod == "POST") {
            string body;
            using (var r = new StreamReader(req.InputStream, Encoding.UTF8)) body = r.ReadToEnd();
            string result;
            lock (bindLock) {
              pending = body.Split(new[] { '\n' }, StringSplitOptions.RemoveEmptyEntries);
              string ignored; while (events.TryTake(out ignored)) { }
              applied.Reset();
              PostThreadMessage(hotTid, WM_APPLY, IntPtr.Zero, IntPtr.Zero);
              applied.WaitOne(3000);
              result = okList;
            }
            Send(res, "text/plain", result); return;
          }
          if (path == "/api/update/check") {
            string txt;
            try { txt = Encoding.UTF8.GetString(Get("version.json")); }
            catch (Exception e) { res.StatusCode = 502; Send(res, "text/plain", e.Message); return; }
            Send(res, "application/json; charset=utf-8", txt); return;
          }
          if (path == "/api/update/apply" && req.HttpMethod == "POST") {
            string r;
            try { r = ApplyUpdate(); } catch (Exception e) { r = "erro: " + e.Message; }
            Send(res, "text/plain; charset=utf-8", r);
            if (r == "ok") Restart();
            return;
          }
          if (path == "/api/poll") {
            var items = new List<string>(); string id;
            if (events.TryTake(out id, 10000)) { items.Add(id); while (events.TryTake(out id)) items.Add(id); }
            Interlocked.Exchange(ref lastSeen, DateTime.UtcNow.Ticks);
            Send(res, "text/plain", string.Join("\n", items.ToArray())); return;
          }
          res.StatusCode = 404; res.Close(); return;
        }
        string rel = path == "/" ? "index.html" : Uri.UnescapeDataString(path.TrimStart('/'));
        string full = Path.GetFullPath(Path.Combine(root, rel));
        if (!full.StartsWith(root, StringComparison.OrdinalIgnoreCase) || !File.Exists(full)) { res.StatusCode = 404; res.Close(); return; }
        string type = full.EndsWith(".html", StringComparison.OrdinalIgnoreCase) ? "text/html; charset=utf-8" : "application/octet-stream";
        byte[] data = File.ReadAllBytes(full);
        res.ContentType = type;
        res.AddHeader("Cache-Control", "no-store");
        res.ContentLength64 = data.Length;
        res.OutputStream.Write(data, 0, data.Length);
        res.Close();
      } catch {
        try { res.Abort(); } catch { }
      }
    }
  }
}
'@

try {
  Add-Type -TypeDefinition $code -Language CSharp
} catch {
  Show-Error ("Nao consegui iniciar o SoundLudu (erro ao preparar os atalhos).`n`n" + $_.Exception.Message)
  exit 1
}

if (-not [SoundLuduTeste.Host]::Start($dir, $port, $updateBase)) {
  Show-Error "A porta $port ja esta em uso por outro programa. Feche-o e tente de novo."
  exit 1
}

if (-not $NoOpen) { Open-App }
# Fecha sozinho ~60s depois que a janela do app for fechada.
[SoundLuduTeste.Host]::Serve(60)
::END-FILE server.ps1
::BEGIN-FILE iniciar.vbs
' SoundLudu - abre o app sem mostrar janela de console
Set fso = CreateObject("Scripting.FileSystemObject")
d = fso.GetParentFolderName(WScript.ScriptFullName)
CreateObject("WScript.Shell").Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & d & "\server.ps1""", 0, False
::END-FILE iniciar.vbs
::BEGIN-FILE icon.ico.b64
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
/wHulOtatrMFdwAAAABJRU5ErkJggg==
::END-FILE icon.ico.b64
