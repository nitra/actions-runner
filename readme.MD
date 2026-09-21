# readme

```bash
docker build -t nitra/actions-runner .

docker buildx build --platform=linux/amd64,linux/arm64 -t nitra/actions-runner --squash --push .

docker push nitra/actions-runner
```
