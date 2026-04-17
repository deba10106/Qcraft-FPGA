"""QICK trigger helpers for test stimulus generation."""


class QICKTriggerGen:
    """Generates QICK-compatible trigger signals for TSD Section 18.5 interface."""

    def __init__(self):
        self.cycle_start = False
        self.readout_start = False
        self.readout_end = False

    def start_cycle(self):
        """Assert QEC_CYCLE_START for one clock cycle."""
        self.cycle_start = True
        return self

    def start_readout(self):
        """Assert READOUT_START for one clock cycle."""
        self.readout_start = True
        return self

    def end_readout(self):
        """Assert READOUT_END for one clock cycle."""
        self.readout_end = True
        return self

    def get_and_clear(self):
        """Get all trigger states and clear them (one-shot behavior)."""
        vals = (self.cycle_start, self.readout_start, self.readout_end)
        self.cycle_start = False
        self.readout_start = False
        self.readout_end = False
        return vals


class Scoreboard:
    """Simple scoreboard for comparing DUT outputs against expected values."""

    def __init__(self, name=""):
        self.name = name
        self.passes = 0
        self.failures = 0
        self.errors = []

    def check(self, label, actual, expected, tolerance=0):
        """Compare actual vs expected within tolerance."""
        if isinstance(expected, (list, tuple)):
            for i, (a, e) in enumerate(zip(actual, expected)):
                if abs(a - e) > tolerance:
                    self.failures += 1
                    msg = f"{self.name} {label}[{i}]: got {a}, expected {e} (tol={tolerance})"
                    self.errors.append(msg)
                    return False
        else:
            if abs(actual - expected) > tolerance:
                self.failures += 1
                msg = f"{self.name} {label}: got {actual}, expected {expected} (tol={tolerance})"
                self.errors.append(msg)
                return False
        self.passes += 1
        return True

    def check_exact(self, label, actual, expected):
        """Exact comparison for integers."""
        if actual != expected:
            self.failures += 1
            self.errors.append(
                f"{self.name} {label}: got {actual}, expected {expected}"
            )
            return False
        self.passes += 1
        return True

    def report(self):
        """Print summary."""
        print(f"\n{'=' * 50}")
        print(f"Scoreboard: {self.name}")
        print(f"  Passes:   {self.passes}")
        print(f"  Failures: {self.failures}")
        if self.errors:
            print(f"  Errors:")
            for e in self.errors[:20]:
                print(f"    {e}")
        print(f"{'=' * 50}")
        return self.failures == 0
