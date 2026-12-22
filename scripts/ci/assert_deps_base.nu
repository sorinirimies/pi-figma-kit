#!/usr/bin/env nu
# Refuse to apply dependency artifacts generated against a different main commit.
export def assert_base [expected: string, actual: string] {
    if not ($expected =~ '^[0-9a-f]{40}$') or $expected != $actual {
        error make --unspanned { msg: "main advanced since the dependency update started; discard the stale artifact and retry" }
    }
}

def main [expected: string] {
    assert_base $expected (^git rev-parse HEAD | str trim)
}
