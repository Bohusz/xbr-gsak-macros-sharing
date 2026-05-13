# ============================================================
#  GSAK Makra – generátor stránky
#  Spusť: powershell -ExecutionPolicy Bypass -File generate.ps1
# ============================================================

# --- Konfigurace ---
$MacrosDir   = "C:\Users\roztocil\AppData\Roaming\gsak\Macros"
$PhotoSrc    = "G:\Můj disk\Bob\já - profilovky, avatáry, atd\IMG_20250704_152537.jpg"
$OutDir      = "$PSScriptRoot\dist"
$AuthorName  = "Roztočil Bob"
$PageTitle   = "GSAK Makra"
$Description = "Moje GSAK makra ke stažení. GSAK (Geocaching Swiss Army Knife) je program pro správu geocachí."

# --- Příprava výstupní složky ---
if (Test-Path $OutDir) { Remove-Item $OutDir -Recurse -Force }
New-Item -ItemType Directory -Path "$OutDir\macros" -Force | Out-Null

# --- Zkopírovat fotku ---
if (Test-Path $PhotoSrc) {
    Copy-Item $PhotoSrc "$OutDir\photo.jpg"
    Write-Host "✓ Fotka zkopírována"
} else {
    Write-Warning "Fotka nenalezena: $PhotoSrc"
}

# --- Najít a zkopírovat makra ---
$macros = Get-ChildItem $MacrosDir -File |
    Where-Object { $_.Name -match '^(XBR_|BR_)' } |
    Sort-Object Name

foreach ($f in $macros) {
    Copy-Item $f.FullName "$OutDir\macros\$($f.Name)"
}
Write-Host "✓ Zkopírováno $($macros.Count) maker"

# --- Sestavit řádky tabulky ---
$rows = foreach ($f in $macros) {
    $label   = [System.IO.Path]::GetFileNameWithoutExtension($f.Name)
    $sizekb  = [math]::Round($f.Length / 1KB, 1)
    $sizeStr = if ($f.Length -lt 1KB) { "$($f.Length) B" } else { "$sizekb kB" }
    "        <tr><td><a href=""macros/$($f.Name)"" download>$label</a></td><td>$($f.Extension.TrimStart('.'))</td><td>$sizeStr</td><td><a class=""btn"" href=""macros/$($f.Name)"" download>Stáhnout</a></td></tr>"
}
$tableRows = $rows -join "`n"
$generated = (Get-Date).ToString("d. M. yyyy H:mm")
$hasPhoto  = Test-Path "$OutDir\photo.jpg"
$photoHtml = if ($hasPhoto) { '<img src="photo.jpg" alt="Autor" class="photo">' } else { '' }
$macroCount = $macros.Count

# --- Vygenerovat HTML ---
$html = @"
<!DOCTYPE html>
<html lang="cs">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>$PageTitle – $AuthorName</title>
  <style>
    *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      font-family: 'Segoe UI', system-ui, sans-serif;
      background: #f0f4f8;
      color: #1a202c;
      min-height: 100vh;
    }
    header {
      background: linear-gradient(135deg, #2d6a4f 0%, #1b4332 100%);
      color: #fff;
      padding: 2.5rem 2rem;
    }
    .header-inner {
      max-width: 860px;
      margin: 0 auto;
      display: flex;
      align-items: center;
      gap: 2rem;
    }
    .photo {
      width: 110px;
      height: 110px;
      border-radius: 50%;
      object-fit: cover;
      border: 3px solid rgba(255,255,255,.4);
      flex-shrink: 0;
    }
    .header-text h1 { font-size: 2rem; font-weight: 700; }
    .header-text p  { margin-top: .5rem; opacity: .85; font-size: 1rem; line-height: 1.5; }
    main {
      max-width: 860px;
      margin: 2.5rem auto;
      padding: 0 1rem;
    }
    .card {
      background: #fff;
      border-radius: 10px;
      box-shadow: 0 2px 12px rgba(0,0,0,.08);
      padding: 1.5rem 2rem;
    }
    h2 {
      font-size: 1.25rem;
      color: #2d6a4f;
      margin-bottom: 1rem;
      padding-bottom: .5rem;
      border-bottom: 2px solid #d8f3dc;
    }
    table { width: 100%; border-collapse: collapse; font-size: .95rem; }
    th {
      text-align: left;
      padding: .6rem .75rem;
      background: #f8fdf9;
      color: #555;
      font-weight: 600;
      border-bottom: 1px solid #e2e8f0;
    }
    td { padding: .6rem .75rem; border-bottom: 1px solid #f0f4f8; }
    tr:last-child td { border-bottom: none; }
    tr:hover td { background: #f8fdf9; }
    td a { color: #2d6a4f; text-decoration: none; font-weight: 500; }
    td a:hover { text-decoration: underline; }
    .btn {
      display: inline-block;
      background: #2d6a4f;
      color: #fff !important;
      padding: .3rem .85rem;
      border-radius: 5px;
      font-size: .85rem;
      text-decoration: none !important;
    }
    .btn:hover { background: #1b4332; }
    .empty { color: #888; font-style: italic; padding: 1rem 0; }
    footer {
      text-align: center;
      padding: 1.5rem;
      font-size: .8rem;
      color: #888;
    }
    @media (max-width: 600px) {
      .header-inner { flex-direction: column; text-align: center; }
      table { font-size: .85rem; }
      th:nth-child(2), td:nth-child(2) { display: none; }
    }
  </style>
</head>
<body>
  <header>
    <div class="header-inner">
      $photoHtml
      <div class="header-text">
        <h1>$PageTitle</h1>
        <p>$Description</p>
      </div>
    </div>
  </header>
  <main>
    <div class="card">
      <h2>Dostupná makra ($macroCount)</h2>
$(if ($macroCount -gt 0) {
"      <table>
        <thead><tr><th>Název</th><th>Typ</th><th>Velikost</th><th></th></tr></thead>
        <tbody>
$tableRows
        </tbody>
      </table>"
} else {
"      <p class='empty'>Zatím žádná makra nejsou k dispozici.</p>"
})
    </div>
  </main>
  <footer>Vygenerováno $generated &nbsp;|&nbsp; $AuthorName</footer>
</body>
</html>
"@

$html | Set-Content "$OutDir\index.html" -Encoding UTF8
Write-Host "✓ Vygenerováno: $OutDir\index.html"
Write-Host ""
Write-Host "Hotovo! Obsah složky dist/ nahraj na hosting."
