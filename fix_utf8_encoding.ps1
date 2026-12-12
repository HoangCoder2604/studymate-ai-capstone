# Script khoi phuc loi ma hoa font (Mojibake UTF-8 <-> Windows-1252)
# Chay tai thu muc goc: E:\Visual Studio 2017\Templates\ItemTemplates\JavaScript\sass\js\studymate_ai

$files = @(
    "lib\features\ai_tools\ai_tools_screens.dart",
    "lib\features\ai_tools\ai_tutor_chat_screen.dart",
    "lib\features\flashcard\flashcard_screens.dart",
    "lib\features\focus\focus_screens.dart",
    "lib\features\home\home_screen.dart",
    "lib\features\subjects\subjects_screen.dart",
    "lib\features\tutorial\tutorial_overlay.dart"
)

$utf8Strict = New-Object System.Text.UTF8Encoding($false, $true)
$cp1252 = [System.Text.Encoding]::GetEncoding(1252)

foreach ($file in $files) {
    if (Test-Path $file) {
        $text = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)
        try {
            $rawBytes = $cp1252.GetBytes($text)
            $fixedText = $utf8Strict.GetString($rawBytes)
            [System.IO.File]::WriteAllText($file, $fixedText, (New-Object System.Text.UTF8Encoding($false)))
            Write-Host "Da sua loi font: $file" -ForegroundColor Green
        } catch {
            Write-Host "Bo qua (file da chuan UTF-8): $file" -ForegroundColor Yellow
        }
    }
}
