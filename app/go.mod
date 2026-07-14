// NOTE: exact dependency versions below are a reasonable starting point, not
// verified against a real `go mod tidy` run (no Go toolchain / module proxy
// access was available in the environment this was authored in). The
// Dockerfile runs `go mod tidy` during the build, which will re-resolve and
// correct these automatically (and generate go.sum) the first time it builds
// with network access -- just commit the resulting go.sum afterwards.
module github.com/aspireapp/max-weather-app

go 1.22

require (
	github.com/aws/aws-sdk-go-v2/config v1.27.27
	github.com/aws/aws-sdk-go-v2/service/secretsmanager v1.32.3
)
