# Hints

Open one hint at a time, and try something on the cluster before you open the
next. The last hint in each section gives the answer.

There is more than one fault. After each fix, run `make verify` to see which
layer still fails.

## The Service has no endpoints

<details>
<summary>Hint 1: where to look</summary>

A Service does not know about your Deployment. It looks for pods in another way.
What does this show?

```sh
kubectl get endpointslices -l kubernetes.io/service-name=greeter-api
```

</details>

<details>
<summary>Hint 2: what to compare</summary>

Compare the Service's selector with the labels on the pods:

```sh
kubectl get service greeter-api -o jsonpath='{.spec.selector}{"\n"}'
kubectl get pods --show-labels
```

</details>

<details>
<summary>Answer</summary>

The Service selects `app: greeter`, but the pods are labelled `app: greeter-api`.
Run `kubectl edit service greeter-api` and change the selector to
`app: greeter-api`.

</details>

## There are endpoints, but the API does not answer

<details>
<summary>Hint 1: where to look</summary>

Endpoints show that the Service found ready pods. They do not show that anything
is listening on the port the Service uses. Which port does traffic go to in the
pod?

```sh
kubectl get service greeter-api -o jsonpath='{.spec.ports}{"\n"}'
```

</details>

<details>
<summary>Hint 2: what to compare</summary>

Compare `targetPort` with the port in the app's own log:

```sh
kubectl logs deployment/greeter-api
```

</details>

<details>
<summary>Answer</summary>

`targetPort` is `80`, but the app listens on `8080`. Run
`kubectl edit service greeter-api` and set `targetPort: 8080`. Leave `port: 80`
as it is, because that is the port clients call.

</details>

## The selector and port are right, but the API still does not answer

<details>
<summary>Hint 1: where to look</summary>

Skip the Service and connect to a pod. Run the second command in another
terminal:

```sh
kubectl port-forward deployment/greeter-api 18080:8080
curl http://127.0.0.1:18080/api/greeting
```

This works. What is different about the path this request takes?

</details>

<details>
<summary>Hint 2: what to compare</summary>

Read the app's log again. This time look at the address, not the port. Who can
connect to that address?

</details>

<details>
<summary>Answer</summary>

The app listens on `127.0.0.1`, so it accepts connections only from inside its
own pod. `port-forward` connects from inside the pod's network, but the Service
sends traffic to the pod's IP address.

```sh
kubectl set env deployment/greeter-api LISTEN_ADDR=0.0.0.0:8080
kubectl rollout status deployment/greeter-api
```

Wait about five seconds before you test. A request sent straight after the
rollout can time out.

</details>

## Last question: why were the pods ready the whole time?

<details>
<summary>Answer</summary>

Look at the readiness probe:

```sh
kubectl get deployment greeter-api -o jsonpath='{.spec.template.spec.containers[0].readinessProbe}{"\n"}'
```

It is an `exec` probe. It runs inside the container and calls the app on
`127.0.0.1`, which is a path no real client uses. An `httpGet` probe calls the
pod's IP address, so it would have failed and kept the pods out of the Service.

A probe only proves what it tests.

</details>
