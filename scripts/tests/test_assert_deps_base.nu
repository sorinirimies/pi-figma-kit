#!/usr/bin/env nu
use std/assert
use runner.nu *
use ../ci/assert_deps_base.nu [assert_base]

def "test dependency artifact: rejects changed or missing base" [] {
    let sha = "0123456789abcdef0123456789abcdef01234567"
    assert_base $sha $sha
    assert error { assert_base $sha "1123456789abcdef0123456789abcdef01234567" }
    assert error { assert_base "" $sha }
    assert error { assert_base "garbage" "garbage" }
}

def "test dependency artifact: checks base before replacing manifests" [] {
    let wf = open .github/workflows/deps-update.yml
    assert equal $wf.jobs.update.outputs.base '${{ steps.checkout.outputs.commit }}'
    assert equal $wf.jobs.verify.steps.0.with.ref '${{ needs.update.outputs.base }}'
    let steps = $wf.jobs.release.steps
    let guard = $steps | enumerate | where {|x| ($x.item.run? | default "") | str contains "assert_deps_base.nu" } | get 0.index
    let download = $steps | enumerate | where {|x| ($x.item.uses? | default "") | str starts-with "actions/download-artifact@" } | get 0.index
    assert ($guard < $download)
}

def main [] { run-tests }
