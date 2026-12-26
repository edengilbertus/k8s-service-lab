# Facilitator guide

This page contains the answers. Students should use the [hints](hints.md).

## What students learn

- How a Service finds pods, and how to check what it found.
- The difference between `port` and `targetPort`.
- Why an app in a container must not listen only on `127.0.0.1`.
- Why a ready pod can still be unreachable.
- How to follow a request one layer at a time when the error never changes.

Students should already be able to use `kubectl get`, `logs` and `edit`.

## Before the session

1. Run the whole lab yourself on the setup your students will use.
2. Choose GitHub Codespaces or students' own machines. For their own machines
   they need Docker, kind, `kubectl` and `make`. The scripts use Bash, so
   Windows users should use WSL or Codespaces.
3. Ask students to run `make setup` before they arrive. It downloads container
   images, which is slow when a whole room shares one connection.
4. Codespaces uses each student's own GitHub allowance. Ask them to check that
   they can open one.

## Suggested plan

These times are a starting point and have not been tested with a group.

| Time | Activity |
|---|---|
| 5 min | Show the problem: pods ready, request fails |
| 5 min | Draw the path: client, Service, endpoint, pod, app |
| 30 min | Students work alone or in pairs |
| 15 min | Go through the faults and the readiness probe |
| 5 min | Students write down the checks they would run next time |

## The faults

| | Fault | Evidence | Fix |
|---|---|---|---|
| 1 | Selector is `app: greeter` | EndpointSlice has no endpoints | Selector `app: greeter-api` |
| 2 | `targetPort` is `80` | App log shows port `8080` | `targetPort: 8080` |
| 3 | App listens on `127.0.0.1` | `port-forward` works, Service does not | `LISTEN_ADDR=0.0.0.0:8080` |

All three give the same error: `Could not connect to server`. Say this out loud
if students start undoing correct fixes.

## Where students may get stuck

- **"My fix did nothing."** Ask which layer they changed and how they could check
  that layer alone. `make verify` shows how far the request gets.
- **The request times out after the last fix.** The rollout has only just
  finished. Wait about five seconds and try again.
- **`kubectl exec` into the API pod fails.** The image has no shell on purpose.
  Use the `client` pod for requests.
- **"The probe passes, so the app must be fine."** Ask where the probe runs and
  which address it calls.
- **Commands reach the wrong cluster.** `make setup` creates the context
  `kind-service-lab`. Switch to it with
  `kubectl config use-context kind-service-lab`.

## Questions for the discussion

1. Why did Kubernetes not report the selector mismatch as an error?
2. What would have happened with an `httpGet` readiness probe?
3. Which of your own services could have this problem without anyone noticing?

## Reset and clean up

- `make reset` puts all three faults back.
- `make solution` deploys the fixed version for a demo.
- `make cleanup` deletes the `service-lab` cluster and nothing else.

If you run the lab, please open an issue and say where people got stuck.
