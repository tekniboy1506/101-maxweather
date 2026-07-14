# max-weather-app

Small Go HTTP service that wraps Google's Geocoding API: resolves a place
name/address to lat/lng so the rest of the Max Weather platform can look up a
forecast for that location.

## Endpoints

- `GET /geocode?address=<text>` -> `{ "query", "formatted_address", "lat", "lng" }`
- `GET /healthz` -> `200 ok` (liveness/readiness probe)

## Configuration (env vars)

| Var | Required | Default | Notes |
|---|---|---|---|
| `PORT` | no | `8080` | |
| `GOOGLE_API_KEY_SECRET_NAME` | yes | - | Secrets Manager secret ID/ARN holding the raw Google API key (plain text, not JSON). Terraform output: `google_api_key_secret_name`. |
| `AWS_REGION` | yes (in-cluster) | - | Normally set automatically by the EKS Pod Identity webhook alongside the IRSA env vars; only needed manually for local runs. |

The API key is never passed as a plain env var or baked into the image --
it's fetched from Secrets Manager at startup and refreshed hourly, using
credentials from IRSA (the pod's ServiceAccount must be annotated with
`eks.amazonaws.com/role-arn: <terraform output app_role_arn>` and named to
match `app_service_account_name`/`app_namespace`).

## Build

```
docker build -t max-weather-app:local .
```

First build needs network access to resolve Go modules (`go mod tidy` runs
inside the Dockerfile since `go.sum` isn't committed yet). Commit the
resulting `go.sum` after the first successful build.

## Run locally

Requires real AWS credentials that can read the secret (e.g. via `aws sso
login` + `AWS_PROFILE`), since there's no IRSA outside EKS:

```
export GOOGLE_API_KEY_SECRET_NAME=max-weather/production/google-api-key
export AWS_REGION=ap-southeast-1
go run .
curl "http://localhost:8080/geocode?address=Singapore"
```
