# ABOUTME: Test for the Python fixture package.
# ABOUTME: Run by the shared Python workflow through pytest.
from sample import double


def test_doubles_a_number():
    assert double(21) == 42
