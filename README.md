# Kubernetes Service troubleshooting lab

> **Status:** still being tested. Not ready for workshops yet.

The pods are healthy and ready, but nothing can reach the API through its
Service. Find out why, and fix it.

You need basic `kubectl` knowledge. You do not need a cloud account.

## Start

Open the repo in GitHub Codespaces, or use your own machine with Docker,
[kind](https://kind.sigs.k8s.io/), `kubectl` and `make`. Then run:

```sh
make setup
```

This creates a local cluster called `service-lab` and deploys the broken app.

## Your task

Make this request succeed from inside the cluster:

```sh
kubectl exec client -- curl -sS --max-time 3 http://greeter-api/api/greeting
```

- Change the Service and Deployment only. You do not need to edit Go code or rebuild the image.
- There is more than one fault. The error may look the same after a correct fix.
- `manifests/solution/` and `scripts/test-lab.sh` contain the answers.

## Commands

| Command | What it does |
|---|---|
| `make verify` | Checks your fix and names the layer that still fails |
| `make reset` | Puts the faults back |
| `make cleanup` | Deletes the lab cluster |
