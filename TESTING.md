# Verification results

Date: 2026-12-07

Target: CentOS 10 VM in VirtualBox on macOS.

The supplied project archive records the command `python3 tests/test_monitor.py --live` and the result **36 checks passed; live Linux checks: enabled**.

- Bash syntax: all six scripts passed.
- Required dependencies: available.
- Real execution: resources, processes, network, health check, report generation passed.
- Report sections verified.
- All eight dashboard options passed in an integration test.
- Missing report/log, invalid menu input and EOF handled.
- Paths containing spaces and execution from /tmp passed.
- Report command failure preserves the previous report.
- Synthetic disk/RAM fixtures: 79/79, 80/79, 79/80 and 81/81 passed with exact warning counts and log append.
- Synthetic rounding: 79.6 becomes 80 and warns.
- Zero memory total and malformed disk measurements correctly fail.

Boundary tests use temporary copies and substitute df/free output. They are not evidence of real resource exhaustion. No stress test was performed.

The first transfer included macOS metadata files and failed syntax discovery on a metadata file. A clean archive replaced that installation before the passing run.

GitHub publication is separate from these runtime checks; rerun tests after cloning.
