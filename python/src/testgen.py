import argparse
import csv
from pathlib import Path
from random import Random
from typing import List, Optional, Tuple

from .rns import RNS


def generate_testcases(
    n: int = 16,
    count: int = 100,
    seed: Optional[int] = 42,
) -> List[Tuple[int, int]]:
    """Generate (decimal_value, expected_sign) pairs uniformly in [-M/2, M/2)."""
    if count <= 0:
        raise ValueError(f"count must be positive, got {count}")

    m_half = RNS(n).half_range
    rng = Random(seed)
    rows: List[Tuple[int, int]] = []
    for _ in range(count):
        val = rng.randint(-m_half, m_half - 1)
        sign = 1 if val < 0 else 0
        rows.append((val, sign))
    return rows


def write_testcases_csv(path: Path, rows: List[Tuple[int, int]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", newline="", encoding="utf-8") as fh:
        writer = csv.writer(fh)
        writer.writerows(rows)


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Generate signed RNS test vectors as CSV."
    )
    parser.add_argument("--n", type=int, default=16, help="Bit-width parameter n >= 2")
    parser.add_argument("--count", type=int, default=100, help="Number of vectors")
    parser.add_argument("--seed", type=int, default=42, help="PRNG seed")
    parser.add_argument(
        "--out",
        type=Path,
        default=Path(__file__).resolve().parents[2] / "tb" / "testcase.csv",
        help="Output CSV path",
    )
    args = parser.parse_args()

    rows = generate_testcases(n=args.n, count=args.count, seed=args.seed)
    write_testcases_csv(args.out, rows)
    print(f"Wrote {len(rows)} test vectors (n={args.n}) to {args.out}")


if __name__ == "__main__":
    main()
