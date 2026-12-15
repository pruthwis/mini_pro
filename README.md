# Flaky Test Diagnoser (local MVP)

A compact local web application that repeatedly runs a Maven/JUnit project, parses
Surefire XML, detects inconsistent tests, and shows likely causes with source-line
evidence and suggested fixes. It does **not** modify the analysed project.

## Requirements
- Python 3.10+ (3.11 recommended)
- Java JDK 17+
- Apache Maven 3.8+
- Internet for the first Maven dependency download (after that, cached dependencies may work offline)

## Windows setup
1. Install **JDK 17** and **Maven**. Open a NEW terminal after installation.
2. Verify:
   ```powershell
   java -version
   mvn -version
   python --version
   ```
   `mvn -version` must show that Maven is using JDK 17 or newer.
3. Extract this ZIP to a simple folder, for example `C:\FlakyTestDiagnoser`.
4. Open PowerShell in that folder:
   ```powershell
   py -m venv .venv
   .\.venv\Scripts\Activate.ps1
   pip install -r requirements.txt
   ```
   If PowerShell blocks activation, run:
   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   .\.venv\Scripts\Activate.ps1
   ```
5. Start the website:
   ```powershell
   uvicorn app.main:app --reload
   ```
6. Open http://127.0.0.1:8000 in your browser.
7. For the included demo, copy the **absolute path** of `demo-java` and paste it into
   the Project folder field. Choose 12 runs and click **Run diagnosis**.

## Ubuntu / WSL setup
```bash
sudo apt update
sudo apt install -y openjdk-17-jdk maven python3 python3-venv python3-pip
java -version
mvn -version
cd /path/to/extracted/flaky-test-diagnoser
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```
Open http://127.0.0.1:8000 in the Windows browser. For best performance, keep the project
inside the WSL Linux filesystem (for example `~/projects`) rather than `/mnt/c`.

## Analyse your own project
- It must be a Maven project with `pom.xml`, Java tests, JUnit 4 or JUnit 5 and Maven Surefire.
- Paste its absolute folder path into the dashboard.
- Start with 5-10 runs. Repeated tests can take time.
- The tool copies Surefire XML into `runs/run_001`, `runs/run_002`, etc. under its own
  `workspace` folder. It does not edit your source files.
- If the project uses a database, network service or destructive integration tests, use a
  safe test copy. This tool executes tests for real.

## What the report means
- **Flaky candidate**: the same test passed in at least one run and failed in at least one run.
- **Consistently failing**: failed every observed run; this is not labelled flaky.
- **No failure observed**: no failures in the sampled runs; this does not prove the test is stable.
- Failure rate = failed runs / observed runs.
- Flip rate = adjacent status changes / (observed runs - 1).
- Likely cause is a heuristic hypothesis based on test-source patterns and exception text.
  The shown line number is evidence, not proof of root cause. Review it before editing code.

## Demo cases
The demo contains intentionally unreliable tests:
- `RandomPriceTest`: random-value assertion can fail intermittently.
- `SharedCounterTest`: static shared state can depend on test order.
- `TimeoutTest`: fixed sleep + short timeout is timing-sensitive.
The actual outcomes depend on machine scheduling and random draws. A particular run may
not reproduce every planted issue.

## Common errors
- `mvn is not recognized`: install Maven, add Maven's `bin` directory to PATH, reopen terminal.
- `JAVA_HOME is not set` / wrong Java: set `JAVA_HOME` to the JDK folder (not its `bin`)
  and add `%JAVA_HOME%\\bin` to PATH; verify with `mvn -version`.
- `pom.xml not found`: enter the project root folder, not `src` or `src/test`.
- `No tests found`: confirm test files are under `src/test/java`, use supported JUnit and
  Surefire; check test naming conventions.
- `Port 8000 is in use`: run `uvicorn app.main:app --reload --port 8001` and open port 8001.
- `pip` errors: activate the virtual environment and use `python -m pip install -r requirements.txt`.
- Maven dependency download errors: check internet/proxy and retry `mvn test` in the demo folder.
- Permission / path errors: use an absolute path with no unusual characters; do not analyse
  the extracted ZIP while it is still compressed.

## Important limitations
This MVP uses local rules and a small built-in knowledge base; it does not call a hosted LLM,
does not embed documents in ChromaDB, and does not claim a verified root cause. The full
research blueprint proposes a separate RAG assistant, vector retrieval, citation validation,
developer feedback and evaluation. Those are deliberate next-stage enhancements. The analyser
is read-only with respect to the target project.
