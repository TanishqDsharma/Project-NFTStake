# Funding an epoch

Deploy with an NFT collection, reward token, duration in seconds and per-second reward in token base units. Transfer the reward budget to escrow. A depositor approves escrow for the NFT, then calls stake. There is no global denominator or shared emission curve.

The entitlement is fixed at entry. A later entrant may fail if existing reservations exhaust the budget. exit(id, false) becomes available at the end timestamp. Emergency mode is final and pays zero even after maturity. There is no automatic renewal.

## Local walkthrough

Deploy.run initializes the contracts. LocalDemo.run also performs the interactions below. The broadcast sender owns the initial balances and roles. Amounts use base units unless scaled by ether.

~~~solidity

        DemoAsset coin = new DemoAsset();
        Pass pass = new Pass(actor);
        EpochStake pool = new EpochStake(pass, coin, 1000, 2);
        coin.faucet(address(pool), 2000);
        pass.setApprovalForAll(address(pool), true);
        pool.stake(1);

~~~

## Contract reference

### `faucet`

Create test balances in base units.

~~~solidity
function faucet(address to, uint256 n) external
~~~

### `stake`

Reserve one full entitlement before accepting custody.

~~~solidity
function stake(uint256 id) external
~~~

### `exit`

Use emergency mode to bypass the reward transfer even after expiry.

~~~solidity
function exit(uint256 id, bool emergency) external
~~~

## Reproduce verification

Use `forge test --match-contract Boundaries -vvvv` for edge cases and `forge test --match-contract Suite` for the complete workflow, fuzz cases and invariants. Run `forge coverage` and inspect the row for `src/EpochStake.sol`. The combined total also includes dependency code. A passing invariant only checks the property written in the test over the generated calls.

Local verification used Forge 1.3.5 and Solidity 0.8.30 with the Cancun EVM and 200 optimizer runs. The configuration targets Solidity 0.8.39. Regenerate gas measurements with `forge snapshot` when changing the compiler.

## Continuous integration configuration

The following workflow is provided for review. It is inactive until installed at `.github/workflows/portfolio.yml` in the repository root.

~~~yaml
name: Portfolio checks
on: [push, pull_request]
permissions:
  contents: read
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          submodules: false
      - uses: foundry-rs/foundry-toolchain@v1
        with:
          version: v1.11.0
      - run: |
          if [ -d 2026 ]; then cd 2026; fi
          make deps check demo
          forge test --gas-report
          forge coverage
~~~
