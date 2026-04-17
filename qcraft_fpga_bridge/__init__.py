"""
qcraft-fpga-bridge: FastAPI service simulating FPGA RTL (Module 1 + Module 2) via Verilator for integration testing.

Deploys on c6i.4xlarge alongside DigitalTwinQPU. Provides:
- QEC session management (syndrome ↔ correction loop)
- Module 1 decoder (syndrome → correction)
- Module 2 TDAQEC cooling (syndrome → cooling params)
- Policy push endpoints for RL weight updates
- Telemetry streaming back to Qcraft-cloud configuration-service
"""

from __future__ import annotations

__version__ = "0.1.0"
