# Génère 50 clients synthétiques au schéma de Telco Customer Churn (aucune donnée réelle)
$rand = New-Object System.Random 42   # graine fixe : résultat identique à chaque exécution

function Pick($items) { $items[$rand.Next(0, $items.Count)] }
function YesNo { if ($rand.NextDouble() -lt 0.5) { "Yes" } else { "No" } }

$rows = @()
for ($i = 1; $i -le 50; $i++) {
    $tenure  = $rand.Next(0, 73)
    $phone   = YesNo
    $internet = Pick @("DSL", "Fiber optic", "No")
    $contract = Pick @("Month-to-month", "One year", "Two year")
    $monthly = [math]::Round(18 + $rand.NextDouble() * 100, 2)
    $total   = [math]::Round($monthly * [math]::Max($tenure, 1), 2)
    $churnProb = if ($contract -eq "Month-to-month") { 0.45 } else { 0.10 }
    $churn   = if ($rand.NextDouble() -lt $churnProb) { "Yes" } else { "No" }
    $monthlyText = $monthly.ToString('0.00', [System.Globalization.CultureInfo]::InvariantCulture)
    $totalText   = $total.ToString('0.00', [System.Globalization.CultureInfo]::InvariantCulture)

    if ($internet -eq "No") {
        $addons = @("No internet service", "No internet service", "No internet service",
                    "No internet service", "No internet service", "No internet service")
    } else {
        $addons = 1..6 | ForEach-Object { YesNo }
    }

    $rows += [pscustomobject]@{
        customerID       = "SYN-{0:D4}" -f $i
        gender           = Pick @("Female", "Male")
        SeniorCitizen    = $rand.Next(0, 2)
        Partner          = YesNo
        Dependents       = YesNo
        tenure           = $tenure
        PhoneService     = $phone
        MultipleLines    = if ($phone -eq "Yes") { Pick @("No", "Yes") } else { "No phone service" }
        InternetService  = $internet
        OnlineSecurity   = $addons[0]
        OnlineBackup     = $addons[1]
        DeviceProtection = $addons[2]
        TechSupport      = $addons[3]
        StreamingTV      = $addons[4]
        StreamingMovies  = $addons[5]
        Contract         = $contract
        PaperlessBilling = YesNo
        PaymentMethod    = Pick @("Electronic check", "Mailed check", "Bank transfer (automatic)", "Credit card (automatic)")
        MonthlyCharges   = $monthlyText
        TotalCharges     = $totalText
        Churn            = $churn
    }
}

$rows | Export-Csv data\telco_sample.csv -NoTypeInformation -Encoding UTF8
Write-Host "Échantillon synthétique généré : 50 clients."