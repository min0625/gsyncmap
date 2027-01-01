NEW_FROM_REV ?= HEAD

.PHONY: fix
fix:
	go mod tidy
	golangci-lint run --new-from-rev=$(NEW_FROM_REV) --fix ./...

.PHONY: lint
lint:
	golangci-lint config verify
	golangci-lint run --new-from-rev=$(NEW_FROM_REV) ./...

.PHONY: test
test:
	go test -race -failfast ./...

# Run the tests with the minimum Go version from go.mod. Ignore go.work: it can list
# several modules, each with its own version, or ask for a newer Go.
.PHONY: test-min-go
test-min-go:
	GOWORK=off GOTOOLCHAIN=go$(shell GOWORK=off go list -m -f '{{.GoVersion}}') $(MAKE) --no-print-directory test

.PHONY: cover
cover:
	go test -race -covermode=atomic -coverprofile=coverage.out ./...
	go tool cover -func=coverage.out

.PHONY: cover-html
cover-html: cover
	go tool cover -html=coverage.out -o coverage.html

.PHONY: check-tidy
check-tidy:
	go mod tidy -diff

# NEW_FROM_REV given on the command line reaches the `make lint` hook through MAKEFLAGS.
.PHONY: check
check:
	prek run --all-files --show-diff-on-failure
