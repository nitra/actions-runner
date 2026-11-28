# readme

Образ містить `rules` 1.9.2 та інструменти `actionlint`, `rumdl`, `oxfmt` і `v8r`.
Вони доступні в `PATH` для self-hosted runner-а без додаткового встановлення в job.
GitHub-hosted runner `ubuntu-latest` використовує окремий образ GitHub.

```bash
docker build -t nitra/actions-runner .

docker buildx build --platform=linux/amd64,linux/arm64 -t nitra/actions-runner --squash --push .

docker push nitra/actions-runner
```
