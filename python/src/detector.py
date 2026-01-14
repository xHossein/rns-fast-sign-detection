from .rns import RNS


def detect_sign_software(x1: int, x2: int, x3: int, n: int) -> int:
    """Detect the RNS sign bit using exact integer arithmetic on Eq. (17) from paper.

    Returns 1 if the represented value is negative (in [M/2, M)), else 0.
    """
    rns = RNS(n)
    rns.validate_residues(x1, x2, x3)

    total = -2 * x1 + x2 + x3 + ((x2 - x1) // rns.m2)
    val = total % rns.m3
    return (val >> (n - 1)) & 1
