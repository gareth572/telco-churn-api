# Envoie des appels valides et invalides vers l'API pendant environ une minute
$base = "http://localhost:8081"
$contracts = @("Month-to-month", "One%20year", "Two%20year")
$end = (Get-Date).AddSeconds(60)

while ((Get-Date) -lt $end) {
    # Appel valide : doit renvoyer 200
    $contract = $contracts | Get-Random
    try { Invoke-WebRequest -UseBasicParsing "$base/churn?contract=$contract" | Out-Null } catch {}

    # Appel invalide : doit renvoyer 404
    try { Invoke-WebRequest -UseBasicParsing "$base/churn?contract=Gold" | Out-Null } catch {}

    Start-Sleep -Milliseconds 700
}
Write-Host "Scénario de trafic terminé."