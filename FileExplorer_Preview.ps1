Write-Host "Iniciando o script..." -ForegroundColor Yellow

Write-Host "Configuring registry to prevent future file blocking..." -ForegroundColor Yellow
$regPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments" # Create the registry key if it doesn't exist
if (-not (Test-Path $regPath)) {
	   New-Item -Path $regPath -Force | Out-Null
	   Write-Host "  - Created registry key" -ForegroundColor Green
}
New-ItemProperty -Path $regPath -Name "SaveZoneInformation" -PropertyType DWord -Value 1 -Force | Out-Null # Set the SaveZoneInformation value

Write-Host "Segunda parte -> Unblock dos arquivos atuais em Downloads"
$foldersToUnblock += "$env:USERPROFILE\Downloads"

foreach ($folder in $foldersToUnblock) {
    Write-Host "  - Unblocking files in: $folder" -ForegroundColor Cyan
    try {
        $files = Get-ChildItem -Path $folder -Recurse -ErrorAction SilentlyContinue
		$totalFiles = $files.Count
		$unblocked = 0
		Write-Host "    Found $totalFiles files to check..." -ForegroundColor White
		foreach ($file in $files) {
            try {
				Unblock-File -Path $file.FullName -ErrorAction SilentlyContinue
				$unblocked++
			} catch {
				Write-Host "Error! Unable to unblock files..."
			}
	  	}
      	Write-Host "    Processed $unblocked files successfully!" -ForegroundColor Green
    } catch {
		Write-Host "Error!..."
	}
}									   
