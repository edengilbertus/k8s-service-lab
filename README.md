# Kubernetes Service troubleshooting lab

> **Status:** tested automatically on a real cluster. Not yet run with a group, so
> feedback is welcome.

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
- After you change the Deployment, wait about five seconds before you test. A request sent straight after a rollout can time out.
- `manifests/solution/`, `scripts/test-lab.sh` and the facilitator guide contain the answers.

Stuck? Open the [hints](docs/hints.md) one at a time.

## Commands

| Command | What it does |
|---|---|
| `make verify` | Checks your fix and names the layer that still fails |
| `make reset` | Puts the faults back |
| `make cleanup` | Deletes the lab cluster |

## Run it with a group

The [facilitator guide](docs/facilitator-guide.md) has a session plan, the
answers and the places where students may get stuck.

## License

[Apache 2.0](LICENSE)
