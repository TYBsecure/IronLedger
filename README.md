# IronLedger

An Inventory and Sales tracker built with Java 21 and Maven using object-oriented design principles.

## Features

* Add and manage stock items
* Record sales and calculate totals
* Reorder alerts when stock drops below threshold
* Restock existing items
* Data saved automatically to `inventory.csv` on exit

## Run with Docker

Pull and run the published image from GitHub Container Registry using a named volume so your CSV data persists between runs:

```bash
docker run -it --rm -v ironledger-data:/data ghcr.io/tybsecure/ironledger:latest
```

To build and run from source locally:

```bash
docker build -t ironledger:dev .
docker run -it --rm -v ironledger-data:/data ironledger:dev
```

## Run Locally with Maven

Requires Java 21 and Maven:

```bash
mvn test
mvn package
java -jar target/ironledger.jar
```

## Design Decisions

* **Multi-stage Docker build:** Compiles the JAR in a Maven image (`maven:3.9-eclipse-temurin-21`) and copies only `ironledger.jar` into a smaller runtime image (`eclipse-temurin:21-jre`).
* **Non-root container user:** Runs the application as `appuser` instead of `root` and stores data in `/data` for clean volume mounting.
* **Automated CI/CD pipeline:** Every pull request and push to `main` runs `mvn -B verify` via GitHub Actions. Pushes to `main` also build and publish the image to `ghcr.io/tybsecure/ironledger`.

## Problems Encountered and Fixed

* **Data disappeared when restarting the container:** Running `docker run -it --rm ironledger:dev` without `-v` wiped `inventory.csv` when the container stopped. Mounting `-v ironledger-data:/data` fixed this by storing the CSV outside the container lifecycle.
* **GHCR push rejected with `denied`:** Docker's default provenance attestations caused GitHub Container Registry to reject the manifest after pushing layers. Adding `--provenance=false` to `docker build` in `.github/workflows/ci.yml` resolved the push error.