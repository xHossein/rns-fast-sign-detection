from typing import Tuple


class RNS:
    """RNS encoder/decoder for the three-moduli set {2^(n+1)-1, 2^n-1, 2^n}."""

    def __init__(self, n: int) -> None:
        if not isinstance(n, int) or isinstance(n, bool) or n < 2:
            raise ValueError(f"Parameter n must be an integer >= 2, got {n!r}")

        self.n = n
        self.m1 = (1 << (n + 1)) - 1
        self.m2 = (1 << n) - 1
        self.m3 = 1 << n
        self.moduli: Tuple[int, int, int] = (self.m1, self.m2, self.m3)
        self.dynamic_range = self.m1 * self.m2 * self.m3
        self.half_range = self.dynamic_range // 2

        # Precompute CRT constants once.
        self._big_m1 = self.m2 * self.m3
        self._big_m2 = self.m1 * self.m3
        self._big_m3 = self.m1 * self.m2
        self._inv1 = pow(self._big_m1, -1, self.m1)
        self._inv2 = pow(self._big_m2, -1, self.m2)
        self._inv3 = pow(self._big_m3, -1, self.m3)

    def validate_residues(self, x1: int, x2: int, x3: int) -> None:
        """Raise ValueError if any residue is outside [0, m_i)."""
        if not (0 <= x1 < self.m1 and 0 <= x2 < self.m2 and 0 <= x3 < self.m3):
            raise ValueError(
                f"Residues {(x1, x2, x3)} out of bounds for moduli {self.moduli}"
            )

    def encode(self, value: int) -> Tuple[int, int, int]:
        """Convert an integer to its RNS residues (x1, x2, x3).

        Signed values in [-M // 2, M // 2) map so negatives occupy [M // 2, M).
        """
        residue_rep = value % self.dynamic_range
        return (residue_rep % self.m1, residue_rep % self.m2, residue_rep % self.m3)

    def decode(self, x1: int, x2: int, x3: int, signed: bool = True) -> int:
        """Reconstruct integer X from RNS residues (x1, x2, x3) using CRT."""
        self.validate_residues(x1, x2, x3)
        x_unsigned = (
            x1 * self._big_m1 * self._inv1
            + x2 * self._big_m2 * self._inv2
            + x3 * self._big_m3 * self._inv3
        ) % self.dynamic_range

        if signed and x_unsigned >= self.half_range:
            return x_unsigned - self.dynamic_range
        return x_unsigned
