.PHONY: build clean fmt validate

build:
	cd lambda && GOOS=linux GOARCH=amd64 CGO_ENABLED=0 go build -o bootstrap main.go

clean:
	rm -f lambda/bootstrap terraform/lambda_function.zip

plan:
	cd terraform && terraform plan

fmt:
	cd terraform && terraform fmt

validate: build
	cd terraform && terraform validate

apply: build
	cd terraform && AWS_PROFILE=sandbox terraform apply -auto-approve

all: clean build fmt validate
