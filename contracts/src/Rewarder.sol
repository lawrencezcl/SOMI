// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title Rewarder
 * @notice Simple reward distributor for secondary token incentives
 */
contract Rewarder is Ownable {
    using SafeERC20 for IERC20;

    IERC20 public immutable rewardToken;

    constructor(IERC20 _rewardToken) Ownable(msg.sender) {
        rewardToken = _rewardToken;
    }

    /**
     * @notice Fund the rewarder with reward tokens
     * @param amount Amount of tokens to deposit
     */
    function fund(uint256 amount) external {
        rewardToken.safeTransferFrom(msg.sender, address(this), amount);
    }

    /**
     * @notice Distribute rewards to a user
     * @param to Recipient of the rewards
     * @param amount Amount of reward tokens to distribute
     */
    function onReward(address to, uint256 amount) external onlyOwner {
        rewardToken.safeTransfer(to, amount);
    }
}
