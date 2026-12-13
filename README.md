# Jenkins Calculator
 
A small Python web service used to practise a complete CI/CD pipeline with Jenkins and Docker.
 
Every pull request is tested automatically and can only be merged when the Jenkins check is green.
Every merge to `main` is packaged as a Docker image, pushed to Docker Hub and deployed.
 
## Pipeline
 
```mermaid
flowchart LR
    A[Checkout] --> B[Install + Test<br/>python:3.12.16-slim agent]
    B --> C[Build image<br/>tag = commit SHA]
    C --> D[Smoke test<br/>GET /health]
    D --> E{branch = main?}
    E -- no --> F[Report pr-merge check to GitHub]
    E -- yes --> G[Push to Docker Hub]
    G --> H[Deploy on port 5050]
```
 
| Stage | What it does | Runs on |
| --- | --- | --- |
| Install | Creates a virtualenv and installs `requirements-dev.txt` | every build, in a `python:3.12.16-slim` Docker agent |
| Test | Runs pytest and writes a JUnit report | every build, in the same agent |
| Build image | Builds the app image, tagged with the commit SHA | every build |
| Smoke test image | Starts the image and checks `/health` (up to 10 tries) | every build |
| Push image | Pushes `rig97/jenkins-calculator:<sha>` and `:latest` to Docker Hub | `main` only |
| Deploy | Replaces the `calculator` container with the new image | `main` only |
 
After every build the pipeline publishes the test report and removes its images, containers and workspace.
 
The `main` branch is protected: changes go through pull requests, and the Jenkins `pr-merge` check must pass before merging.
 
## Project structure
 
```
jenkins-calculator/
├── app/
│   ├── calculator.py        # add, subtract, multiply, divide
│   └── web.py               # Flask web service
├── tests/                   # pytest tests for the functions and the API
├── Dockerfile               # app image (gunicorn, non-root user)
├── Jenkinsfile              # CI/CD pipeline
├── requirements.txt         # runtime dependencies
├── requirements-dev.txt     # runtime + test dependencies
└── jenkins-setup/
    ├── Dockerfile           # Jenkins image with the Docker CLI
    └── run-jenkins.sh       # starts the Jenkins container
```
 
## API
 
| Endpoint | Example response |
| --- | --- |
| `GET /` | `{"app": "jenkins-calculator", "version": "<commit SHA>"}` |
| `GET /health` | `{"status": "ok"}` |
| `GET /add?a=2&b=3` | `{"result": 5.0}` |
| `GET /subtract`, `/multiply`, `/divide` | same parameters as `/add` |
 
Invalid input or division by zero returns `400`; an unknown operation returns `404`.
 
## Run locally
 
Tests:
 
```bash
python3 -m venv venv
venv/bin/pip install -r requirements-dev.txt
venv/bin/pytest
```
 
The app in Docker:
 
```bash
docker build --build-arg APP_VERSION=local -t jenkins-calculator:local .
docker run --rm -p 5050:5000 jenkins-calculator:local
```
 
Then open http://localhost:5050.
 
Or run the latest published image:
 
```bash
docker run --rm -p 5050:5000 rig97/jenkins-calculator:latest
```
 
## Jenkins setup
 
Requires Docker Desktop.
 
1. Build and start Jenkins:
 
   ```bash
   docker build -t my-jenkins ./jenkins-setup
   ./jenkins-setup/run-jenkins.sh
   ```
 
   Jenkins runs at http://localhost:8081. Its data is kept in the `jenkins_home` volume, and the Docker socket is mounted so the pipeline can start containers.
 
2. Make sure these plugins are installed: **Docker Pipeline** and **GitHub Branch Source**.
 
3. Add two credentials (Manage Jenkins → Credentials), both of kind *Username with password*:
 
   | ID | Content |
   | --- | --- |
   | `github-token` | GitHub username + fine-grained token (contents and pull requests read, commit statuses read/write) |
   | `dockerhub-creds` | Docker Hub username + access token (read & write) |
 
4. Create a **Multibranch Pipeline** job with a GitHub branch source pointing to this repository, using the `github-token` credential.
 
## Rollback
 
Every image is tagged with its commit SHA, so any previous version can be restored:
 
- **Standard:** revert the pull request on GitHub (or `git revert -m 1 <merge-sha>`) and merge the revert. The pipeline tests and deploys it like any other change.
- **Emergency:** run the previous image directly, then follow up with a revert so Git matches what is running:
 
  ```bash
  docker rm -f calculator
  docker run -d --name calculator --restart unless-stopped -p 5050:5000 rig97/jenkins-calculator:<previous-sha>
  ```
 