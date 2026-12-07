# Script maestro para construir la documentación académica de Panamá Histórica
# Genera docs/DOCUMENTO_VISION_REQUERIMIENTOS_ARQUITECTURA_PANAMA_HISTORICA.md
# y compila docs/DOCUMENTO_VISION_REQUERIMIENTOS_ARQUITECTURA_PANAMA_HISTORICA.docx

$ErrorActionPreference = "Stop"
$docsDir = "c:\Users\Daniel Ubarte\Documents\Proyecto_ISA\docs"
$mdPath = Join-Path $docsDir "DOCUMENTO_VISION_REQUERIMIENTOS_ARQUITECTURA_PANAMA_HISTORICA.md"
$htmlPath = Join-Path $docsDir "temp_doc.html"
$docxPath = Join-Path $docsDir "DOCUMENTO_VISION_REQUERIMIENTOS_ARQUITECTURA_PANAMA_HISTORICA.docx"

if (-not (Test-Path $docsDir)) { New-Item -ItemType Directory -Path $docsDir -Force | Out-Null }
if (Test-Path $mdPath) { Remove-Item $mdPath -Force }
if (Test-Path $htmlPath) { Remove-Item $htmlPath -Force }
if (Test-Path $docxPath) { Remove-Item $docxPath -Force }

function Append-MD([string]$text) {
    [System.IO.File]::AppendAllText($mdPath, $text + "`r`n`r`n", [System.Text.Encoding]::UTF8)
}

function Append-HTML([string]$text) {
    [System.IO.File]::AppendAllText($htmlPath, $text + "`r`n", [System.Text.Encoding]::UTF8)
}

Write-Host "Inicializando archivos de documentación..."
