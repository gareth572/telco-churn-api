import csv
import os
import time
from collections import Counter

from fastapi import FastAPI, HTTPException, Query, Request
from fastapi.responses import Response
from prometheus_client import CONTENT_TYPE_LATEST, Histogram, generate_latest
import prometheus_client

DATA_PATH = os.getenv("DATA_PATH", "data/telco_sample.csv")

application = FastAPI(title="Telco churn API")


def load_customers(path: str) -> list[dict]:
    """Lit le CSV et ne garde que les champs utiles (pas d'identifiant client)."""
    customers = []
    with open(path, newline="", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            customers.append({
                "contract": row["Contract"],
                "churn": row["Churn"] == "Yes",
            })
    return customers


def build_stats(customers: list[dict]) -> dict[str, dict[str, int]]:
    """Compte les clients et les résiliations par type de contrat."""
    total = Counter(c["contract"] for c in customers)
    churned = Counter(c["contract"] for c in customers if c["churn"])
    return {
        contract: {"customers": total[contract], "churned": churned[contract]}
        for contract in total
    }


STATS = build_stats(load_customers(DATA_PATH))


@application.get("/health", tags=["service"])
def healthcheck() -> dict[str, str]:
    return {"status": "ok"}


@application.get("/segments")
def segments() -> list[str]:
    return sorted(STATS)


@application.get("/churn")
def churn(contract: str = Query(..., min_length=1, max_length=50)) -> dict:
    if contract not in STATS:
        raise HTTPException(status_code=404, detail=f"contrat inconnu : {contract}")
    stats = STATS[contract]
    rate = round(stats["churned"] / stats["customers"], 4) if stats["customers"] else 0.0
    return {
        "contract": contract,
        "customers": stats["customers"],
        "churned": stats["churned"],
        "churn_rate": rate,
    }


# Métriques Prometheus
HTTP_REQUESTS = prometheus_client.Counter("http_requests_total", "Nombre de requêtes HTTP", ["status"])
HTTP_DURATION = Histogram("http_request_duration_seconds", "Durée des requêtes HTTP en secondes")


@application.middleware("http")
async def measure(request: Request, call_next):
    # Les scrapes de /metrics ne sont pas comptés comme trafic métier
    if request.url.path in ("/metrics", "/health"):
        return await call_next(request)

    start = time.perf_counter()
    response = await call_next(request)
    HTTP_DURATION.observe(time.perf_counter() - start)
    HTTP_REQUESTS.labels(status=str(response.status_code)).inc()
    return response


@application.get("/metrics", include_in_schema=False)
def metrics() -> Response:
    return Response(generate_latest(), media_type=CONTENT_TYPE_LATEST)