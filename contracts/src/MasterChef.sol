// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";
import "./SOMXToken.sol";

/**
 * @title MasterChef
 * @notice Yield farming contract for SomniSwap LP tokens
 * @dev Distributes SOMX rewards to LP token stakers
 */
contract MasterChef is Ownable, ReentrancyGuard, Pausable {
    using SafeERC20 for IERC20;

    // Events
    event PoolAdded(uint256 indexed pid, address indexed lpToken, uint256 allocPoint);
    event PoolUpdated(uint256 indexed pid, uint256 allocPoint);
    event Deposit(address indexed user, uint256 indexed pid, uint256 amount);
    event Withdraw(address indexed user, uint256 indexed pid, uint256 amount);
    event EmergencyWithdraw(address indexed user, uint256 indexed pid, uint256 amount);
    event Harvest(address indexed user, uint256 indexed pid, uint256 amount);
    event SomxPerBlockUpdated(uint256 somxPerBlock);

    // Errors
    error MasterChef__InvalidPool();
    error MasterChef__InsufficientBalance();
    error MasterChef__ZeroAmount();
    error MasterChef__ZeroAddress();
    error MasterChef__PoolExists();

    // Info of each user
    struct UserInfo {
        uint256 amount;         // How many LP tokens the user has provided
        uint256 rewardDebt;     // Reward debt. See explanation below
        uint256 pendingRewards; // Pending rewards not yet harvested
        //
        // We do some fancy math here. Basically, any point in time, the amount of SOMXs
        // entitled to a user but is pending to be distributed is:
        //
        //   pending reward = (user.amount * pool.accSomxPerShare) - user.rewardDebt
        //
        // Whenever a user deposits or withdraws LP tokens to a pool. Here's what happens:
        //   1. The pool's `accSomxPerShare` (and `lastRewardBlock`) gets updated.
        //   2. User receives the pending reward sent to his/her address.
        //   3. User's `amount` gets updated.
        //   4. User's `rewardDebt` gets updated.
    }

    // Info of each pool
    struct PoolInfo {
        IERC20 lpToken;           // Address of LP token contract
        uint256 allocPoint;       // How many allocation points assigned to this pool. SOMXs to distribute per block
        uint256 lastRewardBlock;  // Last block number that SOMXs distribution occurs
        uint256 accSomxPerShare;  // Accumulated SOMXs per share, times 1e12. See below
        uint256 totalStaked;      // Total amount of LP tokens staked in this pool
        bool isActive;            // Whether the pool is active
    }

    // The SOMX TOKEN!
    SOMXToken public immutable somx;
    
    // SOMX tokens created per block
    uint256 public somxPerBlock;
    
    // Bonus multiplier for early SOMX makers
    uint256 public constant BONUS_MULTIPLIER = 1;
    
    // Info of each pool
    PoolInfo[] public poolInfo;
    
    // Info of each user that stakes LP tokens
    mapping(uint256 => mapping(address => UserInfo)) public userInfo;
    
    // Total allocation points. Must be the sum of all allocation points in all pools
    uint256 public totalAllocPoint = 0;
    
    // The block number when SOMX mining starts
    uint256 public startBlock;
    
    // Mapping to check if LP token is already added
    mapping(address => bool) public lpTokenExists;

    constructor(
        SOMXToken _somx,
        uint256 _somxPerBlock,
        uint256 _startBlock
    ) Ownable(msg.sender) {
        somx = _somx;
        somxPerBlock = _somxPerBlock;
        startBlock = _startBlock;
    }

    /**
     * @notice Returns the number of pools
     */
    function poolLength() external view returns (uint256) {
        return poolInfo.length;
    }

    /**
     * @notice Add a new lp to the pool. Can only be called by the owner
     * @param _allocPoint Allocation points for this pool
     * @param _lpToken LP token address
     * @param _withUpdate Whether to update all pools
     */
    function add(uint256 _allocPoint, IERC20 _lpToken, bool _withUpdate) external onlyOwner {
        if (address(_lpToken) == address(0)) revert MasterChef__ZeroAddress();
        if (lpTokenExists[address(_lpToken)]) revert MasterChef__PoolExists();
        
        if (_withUpdate) {
            massUpdatePools();
        }
        
        uint256 lastRewardBlock = block.number > startBlock ? block.number : startBlock;
        totalAllocPoint += _allocPoint;
        
        poolInfo.push(PoolInfo({
            lpToken: _lpToken,
            allocPoint: _allocPoint,
            lastRewardBlock: lastRewardBlock,
            accSomxPerShare: 0,
            totalStaked: 0,
            isActive: true
        }));
        
        lpTokenExists[address(_lpToken)] = true;
        
        emit PoolAdded(poolInfo.length - 1, address(_lpToken), _allocPoint);
    }

    /**
     * @notice Update the given pool's SOMX allocation point
     * @param _pid Pool ID
     * @param _allocPoint New allocation points
     * @param _withUpdate Whether to update all pools
     */
    function set(uint256 _pid, uint256 _allocPoint, bool _withUpdate) external onlyOwner {
        if (_pid >= poolInfo.length) revert MasterChef__InvalidPool();
        
        if (_withUpdate) {
            massUpdatePools();
        }
        
        totalAllocPoint = totalAllocPoint - poolInfo[_pid].allocPoint + _allocPoint;
        poolInfo[_pid].allocPoint = _allocPoint;
        
        emit PoolUpdated(_pid, _allocPoint);
    }

    /**
     * @notice Update SOMX per block emission rate
     * @param _somxPerBlock New SOMX per block
     */
    function setSomxPerBlock(uint256 _somxPerBlock) external onlyOwner {
        massUpdatePools();
        somxPerBlock = _somxPerBlock;
        emit SomxPerBlockUpdated(_somxPerBlock);
    }

    /**
     * @notice Return reward multiplier over the given _from to _to block
     * @param _from From block
     * @param _to To block
     * @return Multiplier
     */
    function getMultiplier(uint256 _from, uint256 _to) public pure returns (uint256) {
        return (_to - _from) * BONUS_MULTIPLIER;
    }

    /**
     * @notice View function to see pending SOMXs on frontend
     * @param _pid Pool ID
     * @param _user User address
     * @return Pending SOMX rewards
     */
    function pendingSomx(uint256 _pid, address _user) external view returns (uint256) {
        if (_pid >= poolInfo.length) return 0;
        
        PoolInfo storage pool = poolInfo[_pid];
        UserInfo storage user = userInfo[_pid][_user];
        uint256 accSomxPerShare = pool.accSomxPerShare;
        uint256 lpSupply = pool.totalStaked;
        
        if (block.number > pool.lastRewardBlock && lpSupply != 0) {
            uint256 multiplier = getMultiplier(pool.lastRewardBlock, block.number);
            uint256 somxReward = (multiplier * somxPerBlock * pool.allocPoint) / totalAllocPoint;
            accSomxPerShare += (somxReward * 1e12) / lpSupply;
        }
        
        return (user.amount * accSomxPerShare) / 1e12 - user.rewardDebt + user.pendingRewards;
    }

    /**
     * @notice Update reward variables for all pools
     */
    function massUpdatePools() public {
        uint256 length = poolInfo.length;
        for (uint256 pid = 0; pid < length; ++pid) {
            updatePool(pid);
        }
    }

    /**
     * @notice Update reward variables of the given pool to be up-to-date
     * @param _pid Pool ID
     */
    function updatePool(uint256 _pid) public {
        if (_pid >= poolInfo.length) revert MasterChef__InvalidPool();
        
        PoolInfo storage pool = poolInfo[_pid];
        if (block.number <= pool.lastRewardBlock) {
            return;
        }
        
        uint256 lpSupply = pool.totalStaked;
        if (lpSupply == 0 || pool.allocPoint == 0) {
            pool.lastRewardBlock = block.number;
            return;
        }
        
        uint256 multiplier = getMultiplier(pool.lastRewardBlock, block.number);
        uint256 somxReward = (multiplier * somxPerBlock * pool.allocPoint) / totalAllocPoint;
        
        // Mint SOMX rewards
        somx.mint(address(this), somxReward);
        
        pool.accSomxPerShare += (somxReward * 1e12) / lpSupply;
        pool.lastRewardBlock = block.number;
    }

    /**
     * @notice Deposit LP tokens to MasterChef for SOMX allocation
     * @param _pid Pool ID
     * @param _amount Amount to deposit
     */
    function deposit(uint256 _pid, uint256 _amount) external nonReentrant whenNotPaused {
        if (_pid >= poolInfo.length) revert MasterChef__InvalidPool();
        if (_amount == 0) revert MasterChef__ZeroAmount();
        
        PoolInfo storage pool = poolInfo[_pid];
        UserInfo storage user = userInfo[_pid][msg.sender];
        
        updatePool(_pid);
        
        if (user.amount > 0) {
            uint256 pending = (user.amount * pool.accSomxPerShare) / 1e12 - user.rewardDebt;
            if (pending > 0) {
                user.pendingRewards += pending;
            }
        }
        
        if (_amount > 0) {
            pool.lpToken.safeTransferFrom(address(msg.sender), address(this), _amount);
            user.amount += _amount;
            pool.totalStaked += _amount;
        }
        
        user.rewardDebt = (user.amount * pool.accSomxPerShare) / 1e12;
        
        emit Deposit(msg.sender, _pid, _amount);
    }

    /**
     * @notice Withdraw LP tokens from MasterChef
     * @param _pid Pool ID
     * @param _amount Amount to withdraw
     */
    function withdraw(uint256 _pid, uint256 _amount) external nonReentrant {
        if (_pid >= poolInfo.length) revert MasterChef__InvalidPool();
        
        PoolInfo storage pool = poolInfo[_pid];
        UserInfo storage user = userInfo[_pid][msg.sender];
        
        if (user.amount < _amount) revert MasterChef__InsufficientBalance();
        
        updatePool(_pid);
        
        uint256 pending = (user.amount * pool.accSomxPerShare) / 1e12 - user.rewardDebt;
        if (pending > 0) {
            user.pendingRewards += pending;
        }
        
        if (_amount > 0) {
            user.amount -= _amount;
            pool.totalStaked -= _amount;
            pool.lpToken.safeTransfer(address(msg.sender), _amount);
        }
        
        user.rewardDebt = (user.amount * pool.accSomxPerShare) / 1e12;
        
        emit Withdraw(msg.sender, _pid, _amount);
    }

    /**
     * @notice Harvest SOMX rewards
     * @param _pid Pool ID
     */
    function harvest(uint256 _pid) external nonReentrant {
        if (_pid >= poolInfo.length) revert MasterChef__InvalidPool();
        
        PoolInfo storage pool = poolInfo[_pid];
        UserInfo storage user = userInfo[_pid][msg.sender];
        
        updatePool(_pid);
        
        uint256 pending = (user.amount * pool.accSomxPerShare) / 1e12 - user.rewardDebt + user.pendingRewards;
        
        if (pending > 0) {
            user.pendingRewards = 0;
            _safeSomxTransfer(msg.sender, pending);
            emit Harvest(msg.sender, _pid, pending);
        }
        
        user.rewardDebt = (user.amount * pool.accSomxPerShare) / 1e12;
    }

    /**
     * @notice Withdraw without caring about rewards. EMERGENCY ONLY
     * @param _pid Pool ID
     */
    function emergencyWithdraw(uint256 _pid) external nonReentrant {
        if (_pid >= poolInfo.length) revert MasterChef__InvalidPool();
        
        PoolInfo storage pool = poolInfo[_pid];
        UserInfo storage user = userInfo[_pid][msg.sender];
        
        uint256 amount = user.amount;
        user.amount = 0;
        user.rewardDebt = 0;
        user.pendingRewards = 0;
        pool.totalStaked -= amount;
        
        pool.lpToken.safeTransfer(address(msg.sender), amount);
        
        emit EmergencyWithdraw(msg.sender, _pid, amount);
    }

    /**
     * @notice Safe SOMX transfer function, just in case if rounding error causes pool to not have enough SOMXs
     * @param _to Transfer to address
     * @param _amount Amount to transfer
     */
    function _safeSomxTransfer(address _to, uint256 _amount) internal {
        uint256 somxBal = somx.balanceOf(address(this));
        if (_amount > somxBal) {
            somx.transfer(_to, somxBal);
        } else {
            somx.transfer(_to, _amount);
        }
    }

    /**
     * @notice Get user info for a pool
     * @param _pid Pool ID
     * @param _user User address
     * @return amount Amount of LP tokens
     * @return rewardDebt Reward debt
     * @return pendingRewards Pending rewards
     */
    function getUserInfo(uint256 _pid, address _user) 
        external 
        view 
        returns (uint256 amount, uint256 rewardDebt, uint256 pendingRewards) 
    {
        UserInfo storage user = userInfo[_pid][_user];
        return (user.amount, user.rewardDebt, user.pendingRewards);
    }

    /**
     * @notice Get pool APR (approximate)
     * @param _pid Pool ID
     * @return APR in basis points (e.g., 1000 = 10%)
     */
    function getPoolAPR(uint256 _pid) external view returns (uint256) {
        if (_pid >= poolInfo.length) return 0;
        
        PoolInfo storage pool = poolInfo[_pid];
        if (pool.totalStaked == 0 || totalAllocPoint == 0) return 0;
        
        // Simplified APR calculation
        // Real implementation would need LP token price oracle
        uint256 blocksPerYear = 365 * 24 * 60 * 60 / 2; // Assuming 2-second block time
        uint256 yearlyRewards = blocksPerYear * somxPerBlock * pool.allocPoint / totalAllocPoint;
        
        // This is a simplified calculation - in production you'd need proper price oracles
        return (yearlyRewards * 10000) / pool.totalStaked; // Returns in basis points
    }

    /**
     * @notice Toggle pool active status
     * @param _pid Pool ID
     * @param _isActive New active status
     */
    function setPoolActive(uint256 _pid, bool _isActive) external onlyOwner {
        if (_pid >= poolInfo.length) revert MasterChef__InvalidPool();
        poolInfo[_pid].isActive = _isActive;
    }

    /**
     * @notice Emergency pause
     */
    function pause() external onlyOwner {
        _pause();
    }

    /**
     * @notice Unpause
     */
    function unpause() external onlyOwner {
        _unpause();
    }
}