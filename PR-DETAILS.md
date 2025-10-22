# Pull Request Details

Concise, delightful title: Menu Archaeology and Ordering Probability

## Summary
This PR introduces two Clarity contracts that power the Takeout Menu Collection Justification System:
- menu-hoarding-archaeology: Catalogs menus, tracks restaurant closure info, and assesses historical value.
- ordering-same-thing-probability: Records orders and computes the probability you’ll order your usual.

## Changes
- Add menu-hoarding-archaeology.clar with registration, verification, metadata, and analytics.
- Add ordering-same-thing-probability.clar with order logging, popularity stats, and probability calculations.
- Update Clarinet.toml with contract entries.
- Scaffold tests for both contracts.

## How to Test
- Run clarinet check to validate syntax and types.
- Optional: Extend tests in tests/*.test.ts to validate read-only and public functions.

## Notes
- No cross-contract calls or traits used.
- Contracts use only core Clarity features and simple data structures.
- Unchecked data warnings are acceptable here due to controlled input contexts.
