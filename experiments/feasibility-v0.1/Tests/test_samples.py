"""Executable tests for the Natura 1.0 feasibility experiment.

Every test states whether it compares against the *documented expected output*
or against the *actual behaviour of the experimental translation*. Where those
differ, the difference is asserted explicitly and reported, never hidden.
"""

import csv
import importlib.util
import sys
from pathlib import Path

import pytest

GEN = Path(__file__).resolve().parent.parent / "Generated_Code"


def load(module_name: str, filename: str):
    spec = importlib.util.spec_from_file_location(module_name, GEN / filename)
    module = importlib.util.module_from_spec(spec)
    sys.modules[module_name] = module
    spec.loader.exec_module(module)
    return module


p001 = load("p001", "p001_basic_calculator.py")
p002 = load("p002", "p002_age_classification.py")
p003 = load("p003", "p003_user_filtering.py")
p004 = load("p004", "p004_score_statistics.py")
p005 = load("p005", "p005_discount_function.py")
p006 = load("p006", "p006_csv_processing.py")
p007 = load("p007", "p007_missing_data.py")
p009 = load("p009", "p009_multi_step_processing.py")
p010 = load("p010", "p010_user_management.py")


# --- P-001 -----------------------------------------------------------------

def test_p001_actual_value():
    # 120 * 3 * 0.9 == 324.0 in IEEE-754 double precision.
    assert p001.run() == "324.0"


@pytest.mark.xfail(reason="Materials expect '324'; Python renders 324.0. "
                          "Numeric rendering is unspecified (TEST_GAP).",
                   strict=True)
def test_p001_documented_expected_output():
    assert p001.run() == "324"


# --- P-002 -----------------------------------------------------------------

def test_p002_matches_expected():
    assert p002.run() == "Adult"


# --- P-003 -----------------------------------------------------------------

def test_p003_matches_expected_records():
    result = p003.run()
    assert [r["name"] for r in result] == ["David", "Alice", "Charlie"]
    assert [r["age"] for r in result] == [19, 22, 30]


def test_p003_bob_filtered_out():
    assert all(r["name"] != "Bob" for r in p003.run())


# --- P-004 -----------------------------------------------------------------

def test_p004_actual_value():
    assert p004.run() == pytest.approx(87.2)


def test_p004_documented_expected_output_string():
    # Materials expect "87.2"; Python str(87.2) == "87.2", so this passes.
    assert str(p004.run()) == "87.2"


# --- P-005 -----------------------------------------------------------------

def test_p005_actual_value():
    assert p005.run() == pytest.approx(180.0)


def test_p005_documented_expected_output_string():
    # Materials expect "180"; Python str(180.0) == "180.0".
    assert str(p005.run()) == "180.0"


@pytest.mark.xfail(reason="Materials expect '180'; Python renders 180.0. "
                          "Numeric rendering is unspecified (TEST_GAP).",
                   strict=True)
def test_p005_documented_expected_output_exact():
    assert str(p005.run()) == "180"


# --- P-006 -----------------------------------------------------------------

def test_p006_end_to_end(tmp_path):
    src = tmp_path / "users.csv"
    src.write_text(
        "name,age\nAlice,22\nBob,16\nCharlie,30\nDavid,19\n",
        encoding="utf-8",
    )
    dst = tmp_path / "adults.csv"

    rows = p006.run(str(src), str(dst))

    assert [r["name"] for r in rows] == ["Charlie", "Alice", "David"]
    assert [r["age"] for r in rows] == [30, 22, 19]

    with dst.open(newline="", encoding="utf-8") as fh:
        written = list(csv.DictReader(fh))
    assert [r["name"] for r in written] == ["Charlie", "Alice", "David"]
    assert [r["age"] for r in written] == ["30", "22", "19"]


# --- P-007 -----------------------------------------------------------------

def test_p007_matches_expected():
    assert p007.run() == ["[REDACTED]", "Missing email"]


# --- P-008 -----------------------------------------------------------------

def test_p008_not_translatable():
    with pytest.raises(NotImplementedError):
        load("p008", "p008_api_data_retrieval.py")


# --- P-009 -----------------------------------------------------------------

def test_p009_end_to_end(tmp_path):
    src = tmp_path / "orders.csv"
    src.write_text(
        "orderId,customerId,status,amount\n"
        "1,c1,completed,100\n"
        "2,c2,completed,250\n"
        "3,c1,completed,50\n"
        "4,c3,pending,999\n"
        "5,c2,completed,50\n"
        "6,c4,completed,10\n"
        "7,c5,completed,20\n"
        "8,c6,completed,30\n"
        "9,c7,completed,40\n",
        encoding="utf-8",
    )

    result = p009.run(str(src))

    # c2 = 300, c1 = 150, c7 = 40, c6 = 30, c5 = 20  (c4 excluded: pending)
    assert [r["customerId"] for r in result] == ["c2", "c1", "c7", "c6", "c5"]
    assert [r["total_amount"] for r in result] == [300.0, 150.0, 40.0, 30.0, 20.0]


# --- P-010 -----------------------------------------------------------------

def test_p010_matches_expected():
    assert p010.run() == ["Welcome, Alice"]
