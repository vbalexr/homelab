# ci-java

Images for the CI jobs of Java services, so a job does not download its tools on every run.

| Image | Dockerfile | Used for |
|---|---|---|
| `ghcr.io/vbalexr/ci-graalvm` | `graalvm.dockerfile` | native compile: GraalVM, git, Node, Maven |
| `ghcr.io/vbalexr/ci-jdk` | `jdk.dockerfile` | tests: Temurin JDK, git, Node, Maven, psql, openssl, crane |

## Updates

`.github/workflows/build-ci-java-images.yml` rebuilds both every Monday at 03:00 UTC, on a change here, and by hand.
Each build has no cache and pulls the base image again, so OS patches arrive. It takes the newest version of:

| Tool | Follows | Raise by hand |
|---|---|---|
| GraalVM | newest `25.x.y-ol9` | Java major |
| Temurin | the `25-jdk` tag | Java major |
| Node | newest 24.x | Node major |
| Maven | newest 3.9.x | Maven minor and major |
| crane | newest release | |

An image is pushed only after its smoke test passes, as `latest` and as a UTC date tag. Jobs use `latest`; to go back,
point a job at an earlier date tag.

## Local build

```bash
podman build -f containers/ci-java/graalvm.dockerfile -t ci-graalvm containers/ci-java/
podman build -f containers/ci-java/jdk.dockerfile -t ci-jdk containers/ci-java/
```
