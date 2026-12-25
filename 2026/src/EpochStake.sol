// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
/// @notice The sponsor funds a fixed reward per NFT for one epoch. Staking reserves the entire remaining obligation immediately. Early exit returns the NFT without rewards and restores that reservation.
/// @notice Local demonstration asset. Anyone can mint, so never use it as live collateral.

contract DemoAsset is ERC20 {
    constructor() ERC20("Demo", "DEMO") {}
    /// @notice Create test balances in base units.

    function faucet(address to, uint256 n) external {
        _mint(to, n);
    }
}

contract Pass is ERC721 {
    constructor(address to) ERC721("Pass", "PASS") {
        _mint(to, 1);
        _mint(to, 2);
    }
}
/// @notice Single-epoch escrow for a trusted NFT collection and a standard reward asset.

contract EpochStake {
    using SafeERC20 for IERC20;

    IERC721 public immutable collection;
    IERC20 public immutable reward;
    uint256 public immutable end;
    uint256 public immutable rate;
    mapping(uint256 => address) public depositor;
    mapping(uint256 => uint256) public due;
    uint256 public reserved;

    event Locked(uint256 indexed id, address indexed account, uint256 due);
    event Released(uint256 indexed id, uint256 paid);

    constructor(IERC721 nft, IERC20 token, uint256 duration, uint256 perSecond) {
        require(duration > 0 && perSecond > 0);
        collection = nft;
        reward = token;
        end = block.timestamp + duration;
        rate = perSecond;
    }
    /// @notice Reserve one full entitlement before accepting custody.

    function stake(uint256 id) external {
        require(block.timestamp < end && depositor[id] == address(0));
        uint256 amount = (end - block.timestamp) * rate;
        reserved += amount;
        require(reserved <= reward.balanceOf(address(this)));
        depositor[id] = msg.sender;
        due[id] = amount;
        collection.transferFrom(msg.sender, address(this), id);
        emit Locked(id, msg.sender, amount);
    }
    /// @notice Use emergency mode to bypass the reward transfer even after expiry.

    function exit(uint256 id, bool emergency) external {
        require(depositor[id] == msg.sender);
        uint256 amount = due[id];
        reserved -= amount;
        delete due[id];
        delete depositor[id];
        collection.transferFrom(address(this), msg.sender, id);
        if (!emergency) {
            require(block.timestamp >= end);
            reward.safeTransfer(msg.sender, amount);
        }
        emit Released(id, emergency ? 0 : amount);
    }
}
