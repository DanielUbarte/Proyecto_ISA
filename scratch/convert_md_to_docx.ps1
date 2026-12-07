# Conversor de Markdown a HTML estilizado y DOCX nativo mediante Word COM
$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptDir
$mdPath = Join-Path $projectRoot 'docs\DOCUMENTO_VISION_REQUERIMIENTOS_ARQUITECTURA_PANAMA_HISTORICA.md'
$htmlPath = Join-Path $projectRoot 'scratch\temp_doc.html'
$docxPath = Join-Path $projectRoot 'docs\DOCUMENTO_VISION_REQUERIMIENTOS_ARQUITECTURA_PANAMA_HISTORICA.docx'

Write-Host "Leyendo archivo Markdown: $mdPath"
$lines = [System.IO.File]::ReadAllLines($mdPath, [System.Text.Encoding]::UTF8)

function Escape-Html($text) {
    if ([string]::IsNullOrEmpty($text)) { return '' }
    return [System.Net.WebUtility]::HtmlEncode($text)
}

function Format-Inline($text) {
    if ([string]::IsNullOrEmpty($text)) { return '' }
    # Reemplazo de negritas **text**
    $text = [regex]::Replace($text, '\*\*(.*?)\*\*', '<strong>$1</strong>')
    # Reemplazo de italicas *text*
    $text = [regex]::Replace($text, '(?<!\*)\*(?!\*)(.*?)(?<!\*)\*(?!\*)', '<em>$1</em>')
    # Reemplazo de codigo `code`
    $text = [regex]::Replace($text, '`([^`]+)`', '<code>$1</code>')
    # Reemplazo de enlaces [text](url)
    $text = [regex]::Replace($text, '\[([^\]]+)\]\(([^)]+)\)', '<a href="$2">$1</a>')
    return $text
}

$html = [System.Text.StringBuilder]::new()

[void]$html.AppendLine('<!DOCTYPE html>')
[void]$html.AppendLine('<html lang="es">')
[void]$html.AppendLine('<head>')
[void]$html.AppendLine('<meta charset="UTF-8">')
[void]$html.AppendLine('<title>DOCUMENTO DE VISIÓN, REQUERIMIENTOS Y ARQUITECTURA DE SOFTWARE</title>')
[void]$html.AppendLine('<style>')
[void]$html.AppendLine('  @page { size: letter; margin: 2.5cm 2.5cm 2.5cm 2.5cm; mso-page-orientation: portrait; }')
[void]$html.AppendLine('  body { font-family: "Calibri", "Segoe UI", Arial, sans-serif; font-size: 11pt; line-height: 1.35; color: #1A202C; text-align: justify; }')
[void]$html.AppendLine('  h1 { font-family: "Calibri", Arial, sans-serif; font-size: 17pt; color: #0D3B66; border-bottom: 2px solid #0D3B66; padding-bottom: 4px; margin-top: 22pt; margin-bottom: 8pt; page-break-after: avoid; font-weight: bold; }')
[void]$html.AppendLine('  h2 { font-family: "Calibri", Arial, sans-serif; font-size: 14pt; color: #1E6091; border-bottom: 1px solid #CBD5E0; padding-bottom: 3px; margin-top: 16pt; margin-bottom: 6pt; page-break-after: avoid; font-weight: bold; }')
[void]$html.AppendLine('  h3 { font-family: "Calibri", Arial, sans-serif; font-size: 12pt; color: #2D3748; margin-top: 12pt; margin-bottom: 4pt; page-break-after: avoid; font-weight: bold; }')
[void]$html.AppendLine('  h4 { font-family: "Calibri", Arial, sans-serif; font-size: 11pt; color: #4A5568; margin-top: 10pt; margin-bottom: 3pt; page-break-after: avoid; font-weight: bold; font-style: italic; }')
[void]$html.AppendLine('  p { margin-top: 0; margin-bottom: 6pt; }')
[void]$html.AppendLine('  table { border-collapse: collapse; width: 100%; margin-top: 8pt; margin-bottom: 12pt; font-size: 9.5pt; line-height: 1.25; }')
[void]$html.AppendLine('  th { background-color: #0D3B66; color: #FFFFFF; font-weight: bold; border: 1px solid #0D3B66; padding: 6px 8px; text-align: left; }')
[void]$html.AppendLine('  td { border: 1px solid #CBD5E0; padding: 5px 8px; vertical-align: top; }')
[void]$html.AppendLine('  tr:nth-child(even) td { background-color: #F8FAFC; }')
[void]$html.AppendLine('  pre { background-color: #F1F5F9; border: 1px solid #CBD5E0; border-left: 4px solid #0D3B66; padding: 8px 12px; font-family: "Consolas", "Courier New", monospace; font-size: 8.5pt; line-height: 1.2; overflow-x: auto; white-space: pre-wrap; word-wrap: break-word; margin-top: 6pt; margin-bottom: 8pt; }')
[void]$html.AppendLine('  code { font-family: "Consolas", "Courier New", monospace; font-size: 9.5pt; background-color: #F1F5F9; padding: 1px 4px; border-radius: 3px; }')
[void]$html.AppendLine('  blockquote { border-left: 4px solid #3182CE; background-color: #EBF8FF; margin: 8pt 0; padding: 6pt 12pt; color: #2B6CB0; font-size: 10pt; }')
[void]$html.AppendLine('  ul, ol { margin-top: 0; margin-bottom: 6pt; padding-left: 24px; }')
[void]$html.AppendLine('  li { margin-bottom: 3pt; }')
[void]$html.AppendLine('  hr { border: 0; height: 1px; background-color: #CBD5E0; margin: 16pt 0; }')
[void]$html.AppendLine('  .page-break { page-break-before: always; }')
[void]$html.AppendLine('</style>')
[void]$html.AppendLine('</head>')
[void]$html.AppendLine('<body>')

$inCodeBlock = $false
$codeBlockLang = ''
$codeBlockContent = [System.Text.StringBuilder]::new()

$inTable = $false
$tableRows = [System.Collections.Generic.List[string]]::new()

$inList = $false
$listType = '' # 'ul' or 'ol'

$i = 0
$totalLines = $lines.Length

while ($i -lt $totalLines) {
    $line = $lines[$i]
    $trimmed = $line.Trim()

    # Manejo de bloques de código
    if ($trimmed.StartsWith('```')) {
        if ($inCodeBlock) {
            # Cerrar bloque de código
            $inCodeBlock = $false
            $escapedCode = [System.Net.WebUtility]::HtmlEncode($codeBlockContent.ToString())
            [void]$html.AppendLine('<pre><code>' + $escapedCode + '</code></pre>')
            $codeBlockContent.Clear()
        } else {
            if ($inTable) {
                # cerrar tabla si hubiera
            }
            if ($inList) {
                [void]$html.AppendLine('</' + $listType + '>')
                $inList = $false
            }
            $inCodeBlock = $true
            $codeBlockLang = $trimmed.Substring(3).Trim()
            $codeBlockContent.Clear()
        }
        $i++
        continue
    }

    if ($inCodeBlock) {
        [void]$codeBlockContent.AppendLine($line)
        $i++
        continue
    }

    # Manejo de tablas
    if ($trimmed.StartsWith('|') -and $trimmed.EndsWith('|')) {
        if (-not $inTable) {
            if ($inList) {
                [void]$html.AppendLine('</' + $listType + '>')
                $inList = $false
            }
            $inTable = $true
            $tableRows.Clear()
        }
        $tableRows.Add($trimmed)
        $i++
        continue
    } else {
        if ($inTable) {
            # Renderizar tabla acumulada
            [void]$html.AppendLine('<table>')
            $isHeader = $true
            for ($r = 0; $r -lt $tableRows.Count; $r++) {
                $rowStr = $tableRows[$r]
                # Verificar si es separador |---|---|
                if ($rowStr -match '^\|[\s\-:|]+\|$') {
                    $isHeader = $false
                    continue
                }
                # Extraer celdas
                $rawCells = $rowStr.Split('|')
                $cells = @()
                for ($c = 1; $c -lt ($rawCells.Length - 1); $c++) {
                    $cells += $rawCells[$c].Trim()
                }

                if ($isHeader) {
                    [void]$html.AppendLine('  <thead><tr>')
                    foreach ($cell in $cells) {
                        $formattedCell = Format-Inline (Escape-Html $cell)
                        [void]$html.AppendLine("    <th>$formattedCell</th>")
                    }
                    [void]$html.AppendLine('  </tr></thead><tbody>')
                    $isHeader = $false
                } else {
                    [void]$html.AppendLine('  <tr>')
                    foreach ($cell in $cells) {
                        $formattedCell = Format-Inline (Escape-Html $cell)
                        [void]$html.AppendLine("    <td>$formattedCell</td>")
                    }
                    [void]$html.AppendLine('  </tr>')
                }
            }
            [void]$html.AppendLine('</tbody></table>')
            $inTable = $false
            $tableRows.Clear()
        }
    }

    # Manejo de listas desordenadas
    if ($trimmed -match '^[-*]\s+(.*)$') {
        $itemContent = $matches[1]
        if (-not $inList -or $listType -ne 'ul') {
            if ($inList) { [void]$html.AppendLine('</' + $listType + '>') }
            [void]$html.AppendLine('<ul>')
            $inList = $true
            $listType = 'ul'
        }
        $formattedItem = Format-Inline (Escape-Html $itemContent)
        [void]$html.AppendLine("  <li>$formattedItem</li>")
        $i++
        continue
    }

    # Manejo de listas ordenadas
    if ($trimmed -match '^\d+\.\s+(.*)$') {
        $itemContent = $matches[1]
        if (-not $inList -or $listType -ne 'ol') {
            if ($inList) { [void]$html.AppendLine('</' + $listType + '>') }
            [void]$html.AppendLine('<ol>')
            $inList = $true
            $listType = 'ol'
        }
        $formattedItem = Format-Inline (Escape-Html $itemContent)
        [void]$html.AppendLine("  <li>$formattedItem</li>")
        $i++
        continue
    }

    if ($inList) {
        [void]$html.AppendLine('</' + $listType + '>')
        $inList = $false
    }

    # Línea en blanco
    if ([string]::IsNullOrWhiteSpace($trimmed)) {
        $i++
        continue
    }

    # Separador horizontal
    if ($trimmed -eq '---') {
        [void]$html.AppendLine('<hr/>')
        $i++
        continue
    }

    # Blockquote
    if ($trimmed.StartsWith('> ')) {
        $quoteText = $trimmed.Substring(2).Trim()
        $formattedQuote = Format-Inline (Escape-Html $quoteText)
        [void]$html.AppendLine("<blockquote>$formattedQuote</blockquote>")
        $i++
        continue
    }

    # Encabezados
    if ($trimmed.StartsWith('#### ')) {
        $hText = $trimmed.Substring(5).Trim()
        $formatted = Format-Inline (Escape-Html $hText)
        [void]$html.AppendLine("<h4>$formatted</h4>")
        $i++
        continue
    }
    if ($trimmed.StartsWith('### ')) {
        $hText = $trimmed.Substring(4).Trim()
        $formatted = Format-Inline (Escape-Html $hText)
        [void]$html.AppendLine("<h3>$formatted</h3>")
        $i++
        continue
    }
    if ($trimmed.StartsWith('## ')) {
        $hText = $trimmed.Substring(3).Trim()
        $formatted = Format-Inline (Escape-Html $hText)
        [void]$html.AppendLine("<h2>$formatted</h2>")
        $i++
        continue
    }
    if ($trimmed.StartsWith('# ')) {
        $hText = $trimmed.Substring(2).Trim()
        $formatted = Format-Inline (Escape-Html $hText)
        [void]$html.AppendLine('<div class="page-break"></div>')
        [void]$html.AppendLine("<h1>$formatted</h1>")
        $i++
        continue
    }

    # Párrafo normal
    $formattedPara = Format-Inline (Escape-Html $trimmed)
    [void]$html.AppendLine("<p>$formattedPara</p>")
    $i++
}

# Cerrar elementos pendientes si los hay
if ($inCodeBlock) {
    $escapedCode = [System.Net.WebUtility]::HtmlEncode($codeBlockContent.ToString())
    [void]$html.AppendLine('<pre><code>' + $escapedCode + '</code></pre>')
}
if ($inTable) {
    [void]$html.AppendLine('<table><tbody>')
    foreach ($r in $tableRows) {
        $rawCells = $r.Split('|')
        $cells = @()
        for ($c = 1; $c -lt ($rawCells.Length - 1); $c++) {
            $cells += $rawCells[$c].Trim()
        }
        [void]$html.AppendLine('<tr>')
        foreach ($c in $cells) { 
            $fc = Format-Inline (Escape-Html $c)
            [void]$html.AppendLine("<td>$fc</td>") 
        }
        [void]$html.AppendLine('</tr>')
    }
    [void]$html.AppendLine('</tbody></table>')
}
if ($inList) {
    [void]$html.AppendLine('</' + $listType + '>')
}

[void]$html.AppendLine('</body></html>')

Write-Host "Escribiendo HTML intermedio en: $htmlPath"
[System.IO.File]::WriteAllText($htmlPath, $html.ToString(), [System.Text.Encoding]::UTF8)
$htmlSize = (Get-Item $htmlPath).Length
Write-Host "HTML generado exitosamente ($htmlSize bytes)."

# Ahora convertir HTML a DOCX usando Word COM
Write-Host "Iniciando Microsoft Word vía COM..."
$word = New-Object -ComObject Word.Application
$word.Visible = $false
$word.DisplayAlerts = 0

try {
    Write-Host "Abriendo archivo HTML en Word..."
    $doc = $word.Documents.Open($htmlPath, [ref]$false, [ref]$true)
    
    # Configurar márgenes de página
    $doc.PageSetup.TopMargin = 72
    $doc.PageSetup.BottomMargin = 72
    $doc.PageSetup.LeftMargin = 72
    $doc.PageSetup.RightMargin = 72
    
    Write-Host "Guardando documento como DOCX nativo en: $docxPath"
    $doc.SaveAs2([ref]$docxPath, [ref]16)
    $doc.Close()
    Write-Host "Documento DOCX generado exitosamente."
} catch {
    Write-Error "Error durante la conversión a DOCX: $_"
} finally {
    $word.Quit()
    [System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null
    [System.GC]::Collect()
    [System.GC]::WaitForPendingFinalizers()
}

Write-Host "Proceso completado con éxito."
