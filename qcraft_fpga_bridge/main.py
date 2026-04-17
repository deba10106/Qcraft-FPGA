"""Entry point for qcraft-fpga-bridge service."""

from __future__ import annotations

import logging
import os

import uvicorn

from .app import app

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s %(name)s %(levelname)s %(message)s"
)

if __name__ == "__main__":
    port = int(os.environ.get("FPGA_BRIDGE_PORT", "8444"))
    host = os.environ.get("FPGA_BRIDGE_HOST", "0.0.0.0")
    uvicorn.run(app, host=host, port=port)
