# CNet4Edge2Cloud

**Contract Net task allocation for the edge-to-cloud continuum.**

A small, containerised testbed for comparing how tasks get placed on a pool of workers
spread between the edge and the cloud. A manager receives jobs and hands them to
contractors using one of four strategies — including the
[Contract Net Protocol](https://en.wikipedia.org/wiki/Contract_Net_Protocol), where
workers *bid* for each task and the manager awards a contract to the best offer.
Locust generates the load so the strategies can be compared under the same traffic.

```text
               ┌──────────────┐   call for proposals    ┌──────────────┐
  Locust ───►  │   Manager    │ ──────────────────────► │ Contractor 1 │
  (load)       │  (Flask API) │ ◄────── bids ────────── │ Contractor 2 │
               │              │ ─────── contract ─────► │ Contractor 3 │
               └──────────────┘                         └──────────────┘
                 RAND · FIFO · RR · CNET                 execute tasks, return results
```

## ✨ What's inside

| Folder | Role |
|---|---|
| [`ContractNetPro/`](ContractNetPro) | Manager and contractors (Flask), JSON schemas for CFP / bid / contract, Locust scenario |
| `TrafficLightService/`, `NoiseService/`, `AirQualityService/`, `VideoDetectService/` | Four mock smart-city microservices, one Docker image each |
| [`Docker-compose.yml`](Docker-compose.yml) | Runs the four services plus a Locust web UI |
| [`locustfile.py`](locustfile.py) | Load scenario hitting the four services |

### Scheduling strategies

| Mode | How a task is placed |
|---|---|
| `RAND` | A random registered contractor |
| `FIFO` | First available contractor, in registration order |
| `RR` | Round-robin over contractors |
| `CNET` | Contract Net: call for proposals → contractors bid → manager awards the task to the lowest bid |

## 🚀 Quick start

### 1. Smart-city microservices + load test (Docker)

```sh
docker compose -f Docker-compose.yml up --build
```

- Services on ports `5001`–`5004`
- Locust UI on <http://localhost:8089> (target host e.g. `http://traffic_light_service:5000`)

### 2. Contract Net manager and contractors (Python)

```sh
cd ContractNetPro
pip install -r requirements.txt locust

# manager (pick the strategy: RAND, FIFO, RR or CNET)
python Manager.py --port 5001 --deployment-type CNET

# three contractors, each registering with the manager
python Contractor.py --port 5002 --manager 127.0.0.1:5001
python Contractor.py --port 5003 --manager 127.0.0.1:5001
python Contractor.py --port 5004 --manager 127.0.0.1:5001

# load: Locust posts calls for proposals to the manager
locust -f locust/locustfile.py --host http://127.0.0.1:5001
```

Or start everything in the background with one script (logs in `ContractNetPro/logs/`):

```sh
./ContractNetPro/start_services.sh CNET   # or RAND, FIFO, RR
./ContractNetPro/kill_services.sh         # stop manager and contractors
```

Run the same Locust scenario once per strategy and compare response times and
failures in the Locust report.

## 🧰 Stack

Python · Flask · Docker / Docker Compose · Locust · JSON Schema · Qodana (code quality CI)

## ⚠️ Lab use only

Contractors run the shell commands they receive (`ps`, `df -h`, `uptime`…), which is what
makes them realistic workers — and also why they must never be exposed outside an
isolated test network.

## 📄 Status

Research prototype (2024), part of my work on task placement in edge-to-cloud
systems. Issues and ideas welcome.
