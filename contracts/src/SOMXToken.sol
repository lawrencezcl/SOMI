// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";

/**
 * @title SOMXToken
 * @notice Native governance and reward token for SomniSwap
 * @dev ERC20 token with controlled minting for farming rewards
 */
contract SOMXToken is ERC20, Ownable, Pausable {
    
    // Events
    event MinterAdded(address indexed minter);
    event MinterRemoved(address indexed minter);
    event TokensBurned(address indexed from, uint256 amount);

    // Errors
    error SOMXToken__NotMinter();
    error SOMXToken__ExceedsMaxSupply();
    error SOMXToken__ZeroAddress();

    // Constants
    uint256 public constant MAX_SUPPLY = 100_000_000 * 10**18; // 100M tokens
    
    // State variables
    mapping(address => bool) public minters;
    
    constructor() ERC20("SomniSwap Token", "SOMX") Ownable(msg.sender) {
        // Initial distribution (for demo purposes)
        
        // 20% Community airdrop (testnet quests)
        _mint(msg.sender, 20_000_000 * 10**18);
        
        // 15% Treasury (protocol dev)
        _mint(msg.sender, 15_000_000 * 10**18);
        
        // 5% Team (time-locked in practice)
        _mint(msg.sender, 5_000_000 * 10**18);
        
        // 60% will be minted through farming rewards via MasterChef
    }

    /**
     * @notice Mint new tokens (only minters can call)
     * @param to Address to mint tokens to
     * @param amount Amount of tokens to mint
     */
    function mint(address to, uint256 amount) external {
        if (!minters[msg.sender]) revert SOMXToken__NotMinter();
        if (totalSupply() + amount > MAX_SUPPLY) revert SOMXToken__ExceedsMaxSupply();
        
        _mint(to, amount);
    }

    /**
     * @notice Burn tokens
     * @param amount Amount of tokens to burn
     */
    function burn(uint256 amount) external {
        _burn(msg.sender, amount);
        emit TokensBurned(msg.sender, amount);
    }

    /**
     * @notice Burn tokens from a specific address (requires allowance)
     * @param from Address to burn tokens from
     * @param amount Amount of tokens to burn
     */
    function burnFrom(address from, uint256 amount) external {
        _spendAllowance(from, msg.sender, amount);
        _burn(from, amount);
        emit TokensBurned(from, amount);
    }

    /**
     * @notice Add a new minter
     * @param minter Address to add as minter
     */
    function addMinter(address minter) external onlyOwner {
        if (minter == address(0)) revert SOMXToken__ZeroAddress();
        minters[minter] = true;
        emit MinterAdded(minter);
    }

    /**
     * @notice Remove a minter
     * @param minter Address to remove as minter
     */
    function removeMinter(address minter) external onlyOwner {
        minters[minter] = false;
        emit MinterRemoved(minter);
    }

    /**
     * @notice Check if address is a minter
     * @param account Address to check
     * @return Whether the address is a minter
     */
    function isMinter(address account) external view returns (bool) {
        return minters[account];
    }

    /**
     * @notice Pause token transfers
     */
    function pause() external onlyOwner {
        _pause();
    }

    /**
     * @notice Unpause token transfers
     */
    function unpause() external onlyOwner {
        _unpause();
    }

    /**
     * @notice Override transfer to include pause functionality
     */
    function _update(address from, address to, uint256 value) internal override whenNotPaused {
        super._update(from, to, value);
    }
}