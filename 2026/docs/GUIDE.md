# Local walkthrough

Deploy.run initializes the contracts. LocalDemo.run also performs the interactions below. The broadcast sender owns the initial balances and roles. Amounts use base units unless scaled by ether.

~~~solidity

        DemoAsset coin = new DemoAsset();
        Pass pass = new Pass(actor);
        EpochStake pool = new EpochStake(pass, coin, 1000, 2);
        coin.faucet(address(pool), 2000);
        pass.setApprovalForAll(address(pool), true);
        pool.stake(1);
        
~~~

## Interface notes

@notice The sponsor funds a fixed reward per NFT for one epoch. Staking reserves the entire remaining obligation immediately. Early exit returns the NFT without rewards and restores that reservation.
@notice Local demonstration asset. Anyone can mint, so never use it as live collateral.
contract DemoAsset is ERC20 {
@notice Create test balances in base units.

- function faucet(address to, uint256 n) external {
contract Pass is ERC721 {
@notice Single-epoch escrow for a trusted NFT collection and a standard reward asset.
contract EpochStake {
@notice Reserve one full entitlement before accepting custody.

- function stake(uint256 id) external {
@notice Use emergency mode to bypass the reward transfer even after expiry.

- function exit(uint256 id, bool emergency) external {

## Reproduce measurements

Run forge snapshot to refresh .gas-snapshot. Compare numbers only with the same compiler, optimizer and test inputs. Use forge test -vvvv for per-call event and balance traces.
