# Schematic

Schematic is a **native-first learning and visualization platform** focused on data structures, algorithms, and systematic problem solving.

This repository is a **monorepo** containing all first-party components required to build, run, and ship the product across platforms.

The project is under active development and is **not intended for public reuse**.

---

## Repository Structure

```
schematic/
├── backend/        # Vapor-based backend (Swift)
├── ios/            # iOS app (planned)
├── ipad/           # iPadOS app (planned)
├── .github/        # CI / automation
└── README.md
```

### backend/

The backend is implemented in **Swift using Vapor** and serves as:

* API layer
* real-time communication backend
* execution and state engine for algorithm-related features

The backend is designed to be:

* deterministic
* strongly typed
* shared-model friendly with Apple clients

---

## Development Status

* Backend: bootstrapped, CI-enabled
* iOS app: planned
* iPadOS app: planned
* Real-time features: in progress

This repository is **private** and optimized for rapid iteration rather than external contributions.

---

## Tooling & Workflow

* Monorepo structure
* Pull-request–based workflow (even for solo development)
* CI required before merge (when branch rules are enabled)
* No nested Git repositories or submodules
* No secrets committed to source

The backend CI validates:

* successful build
* test suite execution

---

## Running the Backend (Local)

From the repository root:

```bash
cd backend
swift build
swift test
swift run
```

The server starts on the default Vapor port unless configured otherwise.

---

## Configuration

* Environment-specific configuration is handled via environment variables
* `.env` files are intentionally ignored
* Secrets must never be hardcoded

---

## License

This project is **proprietary**.

All rights reserved.
Source code is not licensed for redistribution or reuse.

---

## Internal Notes

* Do not introduce nested Git repositories
* Do not bypass the pull request workflow
* Keep CI deterministic and boring
* Prefer correctness and clarity over clever abstractions

