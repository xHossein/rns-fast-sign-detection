import csv
from src import RNS, detect_sign_software
from src.testgen import generate_testcases


def main() -> None:

    # Example 1: Single testcase
    n_demo = 4
    value = -12
    rns_demo = RNS(n_demo)
    residues = rns_demo.encode(value)
    detected_sign = detect_sign_software(*residues, n=n_demo)

    print(f"Moduli (n={n_demo}): {rns_demo.moduli}, M = {rns_demo.dynamic_range}")
    print(f"Value = {value} -> RNS = {residues} -> CRT decode = {rns_demo.decode(*residues)}")
    print(f"Detected sign bit: {detected_sign} (1 = negative, 0 = non-negative)")

    # Example 2: Generate and evaluate 100,000 random signed test vectors for n = 16
    n_bench = 16
    total_tests = 100_000
    rns_bench = RNS(n_bench)
    testcases = generate_testcases(n=n_bench, count=total_tests, seed=42)

    correct = 0
    for dec_val, expected_sign in testcases:
        res = rns_bench.encode(dec_val)
        if detect_sign_software(*res, n=n_bench) == expected_sign:
            correct += 1

    accuracy = (correct / total_tests) * 100.0
    print(f"\nGenerated {total_tests:,} tests (n={n_bench}): {correct:,}/{total_tests:,} ({accuracy:.2f}%)")
    assert correct == total_tests

if __name__ == "__main__":
    main()
