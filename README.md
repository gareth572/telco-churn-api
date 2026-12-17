# Telco Churn API

API FastAPI qui calcule le taux de résiliation par type de contrat, avec métriques Prometheus et tableau de bord Grafana. Projet final du cours Cloud Computing M1 (ESEO).

## Service et architecture

- **API** (FastAPI, port hôte 8081) : `/health`, `/segments`, `/churn?contract=...`, `/metrics`.
- **Prometheus** (port 9090) : collecte `/metrics` de l'API toutes les 5 secondes.
- **Grafana** (port 3000) : tableau de bord « Telco API - Observabilité », relié à Prometheus.

Tout tourne en local avec Docker Compose, et les ports sont liés à `127.0.0.1`.

## Préparation

1. Installer Docker Desktop.
2. Télécharger le jeu complet Telco Customer Churn depuis Kaggle (voir `docs/data_source.md`) et le placer dans `data/telco_full.csv`. Ce fichier n'est pas versionné.
3. Pour régénérer l'échantillon versionné : `.\scripts\make_synthetic_sample.ps1`.

## Démarrage et validation

```powershell
docker compose up --build -d
curl.exe http://127.0.0.1:8081/health
curl.exe "http://127.0.0.1:8081/churn?contract=Month-to-month"
```

Attendu : `/health` répond `ok`, et `/churn` renvoie le nombre de clients, de résiliations et le taux.

## Monitoring

- Prometheus : http://127.0.0.1:9090 (onglet Status > Targets : la cible `api` doit être `UP`).
- Grafana : http://127.0.0.1:3000 (identifiant `admin`, mot de passe `admin` par défaut ; à changer hors usage local, via la variable `GRAFANA_ADMIN_PASSWORD`).
- Tableau de bord : `monitoring/dashboard.json` (importable dans Grafana).

## Rejeu de trafic

```powershell
.\scripts\traffic.ps1
```

Le script envoie des requêtes pendant 60 secondes pour alimenter les graphiques.

## Arrêt

```powershell
docker compose down
```

## Version remise

- Tag : `v1.0.0`
- Commit : `<hash du commit>`

## Structure du dépôt

- `app/` : code de l'API
- `data/` : échantillon versionné (`telco_sample.csv`) ; le fichier complet est ignoré
- `docs/` : source des données et preuves de fonctionnement
- `monitoring/` : configuration Prometheus, provisioning Grafana, tableau de bord exporté
- `scripts/` : génération de l'échantillon et rejeu de trafic