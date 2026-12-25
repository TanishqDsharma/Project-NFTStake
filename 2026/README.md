# EpochStake

The sponsor funds a fixed reward per NFT for one epoch. Staking reserves the entire remaining obligation immediately. Early exit returns the NFT without rewards and restores that reservation.

**Unaudited educational build. Use a disposable Anvil chain only.**

## Run locally

Use Bash with Git, Make and Foundry. The CI target is Foundry 1.11.0 and solc 0.8.39. Run these commands from the directory containing this README.

```sh
make deps
make check
make demo
forge test --gas-report
forge coverage
```

Run `anvil` in a second terminal on its default port. Use `make local` to send the demonstration transactions from its first unlocked account. The demo creates a fresh deployment on each run. Never point it at a public endpoint.

## Architecture

```mermaid
flowchart LR
  User --> EpochStake
  EpochStake --> Accounting["Seconds remaining"]
  Accounting --> Result["Reserved rewards"]
```

At two units per second a stake with 1,000 seconds left reserves 2,000 units. An emergency exit releases that capacity.

## Verification

The workflow test executes the scripted scenario and checks resulting balances or state transitions. The fuzz suite runs 1,000 cases. The invariant suite checks the following property after randomized calls.

```solidity
pool.reserved()<=coin.balanceOf(address(pool))
```

See [the walkthrough](docs/GUIDE.md) for call order and the generated interface reference. [Review trust assumptions](SECURITY.md) before adapting any contract.
