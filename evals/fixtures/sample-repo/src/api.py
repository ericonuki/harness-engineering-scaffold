"""Tiny module used by the doc-code-sync eval fixtures."""


def greet(name: str) -> str:
    """Return a greeting for the named person."""
    return f"Hello, {name}!"


def farewell(name: str) -> str:
    """Return a parting line for the named person."""
    return f"Goodbye, {name}."
