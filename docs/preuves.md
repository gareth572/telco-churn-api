# Preuves de fonctionnement

Ces réponses ont été obtenues sur la pile lancée avec `docker compose up --build -d`, avec l'échantillon synthétique `data/telco_sample.csv`.

## Santé du service

Commande : `curl.exe http://127.0.0.1:8081/health`

```json
{"status":"ok"}
```

## Taux de résiliation par contrat

Commande : `curl.exe "http://127.0.0.1:8081/churn?contract=Month-to-month"`

```json
{"contract":"Month-to-month","customers":15,"churned":7,"churn_rate":0.4667}
```

Commande : `curl.exe "http://127.0.0.1:8081/churn?contract=One%20year"`

```json
{"contract":"One year","customers":17,"churned":4,"churn_rate":0.2353}
```

## Gestion d'une erreur

Commande : `curl.exe "http://127.0.0.1:8081/churn?contract=Gold"`

```json
{"detail":"contrat inconnu : Gold"}
```

Le contrat `Gold` n'existe pas dans le jeu de données : l'API renvoie donc une erreur `404` lisible, au lieu de planter.

## Interprétation

- Sur l'échantillon, les contrats mensuels (`Month-to-month`) ont un taux de résiliation d'environ 47 %, contre environ 24 % pour les contrats annuels (`One year`). Le taux de résiliation est donc plus élevé pour les contrats sans engagement.
- L'échantillon est synthétique (50 clients générés), donc ces chiffres servent à vérifier le fonctionnement de l'API, pas à tirer une conclusion commerciale.

## Cible Prometheus

La cible `api` est collectée par Prometheus (page `Status > Targets`, voir `prometheus-targets.png`) :

```
scrapePool  health  scrapeUrl
----------  ------  ---------
api         up      http://api:8000/metrics
```
## Tableau de bord Grafana

Le tableau de bord « Telco API - Observabilité » affiche le trafic, les erreurs et la latence p95 pendant le rejeu de trafic (voir `grafana-dashboard.png`).