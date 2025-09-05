// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";
import "./libraries/StableMath.sol";
import "./libraries/SomniMath.sol";

/**
 * @title SomniPairStable
 * @notice Stable pair implementation using amplified invariant for low slippage
 * @dev Based on Curve's StableSwap with optimizations for Somnia
 */
contract SomniPairStable is ERC20, ReentrancyGuard, Pausable {
    using SafeERC20 for IERC20;
    using SomniMath for uint256;
    using StableMath for uint256[];

    // Events
    event Mint(address indexed sender, uint256 amount0, uint256 amount1);
    event Burn(address indexed sender, uint256 amount0, uint256 amount1, address indexed to);
    event Swap(
        address indexed sender,
        uint256 amount0In,
        uint256 amount1In,
        uint256 amount0Out,
        uint256 amount1Out,
        address indexed to
    );
    event Sync(uint112 reserve0, uint112 reserve1);
    event FeeSet(uint256 fee);
    event AmplificationSet(uint256 amplification);

    // Errors
    error SomniPairStable__InsufficientLiquidity();
    error SomniPairStable__InsufficientOutputAmount();
    error SomniPairStable__InsufficientInputAmount();
    error SomniPairStable__InvalidTo();
    error SomniPairStable__InsufficientLiquidityMinted();
    error SomniPairStable__InsufficientLiquidityBurned();
    error SomniPairStable__InvariantViolation();
    error SomniPairStable__AlreadyInitialized();
    error SomniPairStable__Unauthorized();
    error SomniPairStable__InvalidFee();
    error SomniPairStable__InvalidAmplification();

    // Constants
    uint256 private constant MINIMUM_LIQUIDITY = 10**3;
    uint256 private constant MAX_FEE = 1000; // 10%
    uint256 private constant MAX_AMPLIFICATION = 10000;
    uint256 private constant MIN_AMPLIFICATION = 1;

    // State variables
    address public factory;
    address public token0;
    address public token1;
    bool public isStable; // Always true for stable pairs
    uint256 public fee; // Fee in basis points
    uint256 public amplification; // Amplification parameter A

    uint112 private reserve0;
    uint112 private reserve1;
    uint32 private blockTimestampLast;

    uint256 public price0CumulativeLast;
    uint256 public price1CumulativeLast;
    uint256 public dLast; // Last invariant D

    // UQ112x112 encoding
    uint224 constant Q112 = 2**112;

    modifier onlyFactory() {
        if (msg.sender != factory) revert SomniPairStable__Unauthorized();
        _;
    }

    constructor() ERC20("SomniSwap Stable LP", "sSLP") {
        factory = msg.sender;
    }

    /**
     * @notice Initialize the pair with token addresses and parameters
     * @param _token0 Address of token0
     * @param _token1 Address of token1
     * @param _isStable Whether this is a stable pair (always true for stable)
     * @param _fee Fee in basis points
     * @param _amplification Amplification parameter A
     */
    function initialize(
        address _token0,
        address _token1,
        bool _isStable,
        uint256 _fee,
        uint256 _amplification
    ) external onlyFactory {
        if (token0 != address(0)) revert SomniPairStable__AlreadyInitialized();
        if (_fee > MAX_FEE) revert SomniPairStable__InvalidFee();
        if (!StableMath.isValidAmplification(_amplification)) {
            revert SomniPairStable__InvalidAmplification();
        }

        token0 = _token0;
        token1 = _token1;
        isStable = true; // Always true for stable pairs
        fee = _fee;
        amplification = _amplification;
    }

    /**
     * @notice Get current reserves and last block timestamp
     * @return _reserve0 Reserve of token0
     * @return _reserve1 Reserve of token1  
     * @return _blockTimestampLast Last block timestamp when reserves were updated
     */
    function getReserves() public view returns (uint112 _reserve0, uint112 _reserve1, uint32 _blockTimestampLast) {
        _reserve0 = reserve0;
        _reserve1 = reserve1;
        _blockTimestampLast = blockTimestampLast;
    }

    /**
     * @notice Update reserves and price accumulators
     * @param balance0 Current balance of token0
     * @param balance1 Current balance of token1
     * @param _reserve0 Previous reserve of token0
     * @param _reserve1 Previous reserve of token1
     */
    function _update(uint256 balance0, uint256 balance1, uint112 _reserve0, uint112 _reserve1) private {
        require(balance0 <= type(uint112).max && balance1 <= type(uint112).max, "SomniPairStable: OVERFLOW");
        
        uint32 blockTimestamp = uint32(block.timestamp % 2**32);
        uint32 timeElapsed = blockTimestamp - blockTimestampLast; // overflow is desired
        
        if (timeElapsed > 0 && _reserve0 != 0 && _reserve1 != 0) {
            // Price accumulation for TWAP
            price0CumulativeLast += uint256((uint224(_reserve1) * Q112) / _reserve0) * timeElapsed;
            price1CumulativeLast += uint256((uint224(_reserve0) * Q112) / _reserve1) * timeElapsed;
        }
        
        reserve0 = uint112(balance0);
        reserve1 = uint112(balance1);
        blockTimestampLast = blockTimestamp;
        
        emit Sync(reserve0, reserve1);
    }

    /**
     * @notice Mint LP tokens when providing liquidity
     * @param to Address to receive LP tokens
     * @return liquidity Amount of LP tokens minted
     */
    function mint(address to) external nonReentrant whenNotPaused returns (uint256 liquidity) {
        (uint112 _reserve0, uint112 _reserve1,) = getReserves();
        uint256 balance0 = IERC20(token0).balanceOf(address(this));
        uint256 balance1 = IERC20(token1).balanceOf(address(this));
        uint256 amount0 = balance0.sub(_reserve0);
        uint256 amount1 = balance1.sub(_reserve1);

        bool feeOn = _mintFee(_reserve0, _reserve1);
        uint256 _totalSupply = totalSupply(); // Gas savings
        
        if (_totalSupply == 0) {
            // For first liquidity addition, calculate initial D
            uint256[] memory amounts = new uint256[](2);
            amounts[0] = amount0;
            amounts[1] = amount1;
            uint256[] memory reserves = new uint256[](2);
            reserves[0] = amount0;
            reserves[1] = amount1;
            
            liquidity = StableMath.calculateInvariant(reserves, amplification).sub(MINIMUM_LIQUIDITY);
            _mint(address(0x000000000000000000000000000000000000dEaD), MINIMUM_LIQUIDITY);
        } else {
            // Calculate LP tokens based on stable math
            uint256[] memory amounts = new uint256[](2);
            amounts[0] = amount0;
            amounts[1] = amount1;
            uint256[] memory reserves = new uint256[](2);
            reserves[0] = _reserve0;
            reserves[1] = _reserve1;
            
            liquidity = StableMath.calculateStableLPTokens(
                amounts,
                reserves,
                _totalSupply,
                amplification,
                0 // No deposit fee for mint
            );
        }
        
        if (liquidity == 0) revert SomniPairStable__InsufficientLiquidityMinted();
        _mint(to, liquidity);

        _update(balance0, balance1, _reserve0, _reserve1);
        if (feeOn) {
            uint256[] memory newReserves = new uint256[](2);
            newReserves[0] = reserve0;
            newReserves[1] = reserve1;
            dLast = StableMath.calculateInvariant(newReserves, amplification);
        }
        
        emit Mint(msg.sender, amount0, amount1);
    }

    /**
     * @notice Burn LP tokens to remove liquidity
     * @param to Address to receive underlying tokens
     * @return amount0 Amount of token0 returned
     * @return amount1 Amount of token1 returned
     */
    function burn(address to) external nonReentrant whenNotPaused returns (uint256 amount0, uint256 amount1) {
        (uint112 _reserve0, uint112 _reserve1,) = getReserves();
        address _token0 = token0;
        address _token1 = token1;
        uint256 balance0 = IERC20(_token0).balanceOf(address(this));
        uint256 balance1 = IERC20(_token1).balanceOf(address(this));
        uint256 liquidity = balanceOf(address(this));

        bool feeOn = _mintFee(_reserve0, _reserve1);
        uint256 _totalSupply = totalSupply(); // Gas savings
        
        amount0 = liquidity.mul(balance0).div(_totalSupply); // using balances ensures pro-rata distribution
        amount1 = liquidity.mul(balance1).div(_totalSupply); // using balances ensures pro-rata distribution
        
        if (amount0 == 0 || amount1 == 0) revert SomniPairStable__InsufficientLiquidityBurned();
        _burn(address(this), liquidity);
        
        IERC20(_token0).safeTransfer(to, amount0);
        IERC20(_token1).safeTransfer(to, amount1);
        
        balance0 = IERC20(_token0).balanceOf(address(this));
        balance1 = IERC20(_token1).balanceOf(address(this));

        _update(balance0, balance1, _reserve0, _reserve1);
        if (feeOn) {
            uint256[] memory newReserves = new uint256[](2);
            newReserves[0] = reserve0;
            newReserves[1] = reserve1;
            dLast = StableMath.calculateInvariant(newReserves, amplification);
        }
        
        emit Burn(msg.sender, amount0, amount1, to);
    }

    /**
     * @notice Swap tokens using stable curve
     * @param amount0Out Amount of token0 to receive
     * @param amount1Out Amount of token1 to receive  
     * @param to Address to receive output tokens
     * @param data Data for flashloan callback (if any)
     */
    function swap(uint256 amount0Out, uint256 amount1Out, address to, bytes calldata data) 
        external 
        nonReentrant 
        whenNotPaused 
    {
        if (amount0Out == 0 && amount1Out == 0) revert SomniPairStable__InsufficientOutputAmount();
        (uint112 _reserve0, uint112 _reserve1,) = getReserves();
        if (amount0Out >= _reserve0 || amount1Out >= _reserve1) revert SomniPairStable__InsufficientLiquidity();

        uint256 balance0;
        uint256 balance1;
        {
            // scope for _token{0,1}, avoids stack too deep errors
            address _token0 = token0;
            address _token1 = token1;
            if (to == _token0 || to == _token1) revert SomniPairStable__InvalidTo();
            
            if (amount0Out > 0) IERC20(_token0).safeTransfer(to, amount0Out);
            if (amount1Out > 0) IERC20(_token1).safeTransfer(to, amount1Out);
            if (data.length > 0) ISomniCallee(to).somniCall(msg.sender, amount0Out, amount1Out, data);
            
            balance0 = IERC20(_token0).balanceOf(address(this));
            balance1 = IERC20(_token1).balanceOf(address(this));
        }
        
        uint256 amount0In = balance0 > _reserve0 - amount0Out ? balance0 - (_reserve0 - amount0Out) : 0;
        uint256 amount1In = balance1 > _reserve1 - amount1Out ? balance1 - (_reserve1 - amount1Out) : 0;
        if (amount0In == 0 && amount1In == 0) revert SomniPairStable__InsufficientInputAmount();
        
        // Validate stable swap invariant
        {
            uint256[] memory oldReserves = new uint256[](2);
            oldReserves[0] = _reserve0;
            oldReserves[1] = _reserve1;
            uint256 oldD = StableMath.calculateInvariant(oldReserves, amplification);
            
            // Calculate new reserves after applying fees
            uint256 newBalance0 = balance0;
            uint256 newBalance1 = balance1;
            
            if (amount0In > 0) {
                newBalance0 = newBalance0.sub(amount0In.mul(fee).div(10000));
            }
            if (amount1In > 0) {
                newBalance1 = newBalance1.sub(amount1In.mul(fee).div(10000));
            }
            
            uint256[] memory newReserves = new uint256[](2);
            newReserves[0] = newBalance0;
            newReserves[1] = newBalance1;
            uint256 newD = StableMath.calculateInvariant(newReserves, amplification);
            
            if (newD < oldD) revert SomniPairStable__InvariantViolation();
        }

        _update(balance0, balance1, _reserve0, _reserve1);
        emit Swap(msg.sender, amount0In, amount1In, amount0Out, amount1Out, to);
    }

    /**
     * @notice Force balances to match reserves
     * @param to Address to receive excess tokens
     */
    function skim(address to) external nonReentrant {
        address _token0 = token0;
        address _token1 = token1;
        IERC20(_token0).safeTransfer(to, IERC20(_token0).balanceOf(address(this)).sub(reserve0));
        IERC20(_token1).safeTransfer(to, IERC20(_token1).balanceOf(address(this)).sub(reserve1));
    }

    /**
     * @notice Force reserves to match balances
     */
    function sync() external nonReentrant {
        _update(
            IERC20(token0).balanceOf(address(this)),
            IERC20(token1).balanceOf(address(this)),
            reserve0,
            reserve1
        );
    }

    /**
     * @notice Mint protocol fees if enabled
     * @param _reserve0 Reserve of token0
     * @param _reserve1 Reserve of token1
     * @return feeOn Whether protocol fees are enabled
     */
    function _mintFee(uint112 _reserve0, uint112 _reserve1) private returns (bool feeOn) {
        address feeTo = ISomniFactory(factory).feeTo();
        feeOn = feeTo != address(0);
        uint256 _dLast = dLast;
        
        if (feeOn) {
            if (_dLast != 0) {
                uint256[] memory reserves = new uint256[](2);
                reserves[0] = _reserve0;
                reserves[1] = _reserve1;
                uint256 currentD = StableMath.calculateInvariant(reserves, amplification);
                
                if (currentD > _dLast) {
                    uint256 numerator = totalSupply().mul(currentD.sub(_dLast));
                    uint256 denominator = currentD.mul(5).add(_dLast);
                    uint256 liquidity = numerator.div(denominator);
                    if (liquidity > 0) _mint(feeTo, liquidity);
                }
            }
        } else if (_dLast != 0) {
            dLast = 0;
        }
    }

    /**
     * @notice Set fee for this pair (only factory can call)
     * @param _fee New fee in basis points
     */
    function setFee(uint256 _fee) external onlyFactory {
        if (_fee > MAX_FEE) revert SomniPairStable__InvalidFee();
        fee = _fee;
        emit FeeSet(_fee);
    }

    /**
     * @notice Set amplification parameter (only factory can call)
     * @param _amplification New amplification parameter
     */
    function setAmplification(uint256 _amplification) external onlyFactory {
        if (!StableMath.isValidAmplification(_amplification)) {
            revert SomniPairStable__InvalidAmplification();
        }
        amplification = _amplification;
        emit AmplificationSet(_amplification);
    }

    /**
     * @notice Get quote for exact input amount using stable math
     * @param amountIn Input amount
     * @param tokenIn Input token address
     * @return amountOut Output amount
     */
    function getAmountOut(uint256 amountIn, address tokenIn) external view returns (uint256 amountOut) {
        (uint112 _reserve0, uint112 _reserve1,) = getReserves();
        
        uint256[] memory reserves = new uint256[](2);
        reserves[0] = _reserve0;
        reserves[1] = _reserve1;
        
        if (tokenIn == token0) {
            amountOut = StableMath.getStableAmountOut(0, 1, amountIn, reserves, amplification, fee);
        } else if (tokenIn == token1) {
            amountOut = StableMath.getStableAmountOut(1, 0, amountIn, reserves, amplification, fee);
        } else {
            amountOut = 0;
        }
    }

    /**
     * @notice Get quote for exact output amount using stable math
     * @param amountOut Desired output amount
     * @param tokenOut Output token address
     * @return amountIn Required input amount (approximation)
     */
    function getAmountIn(uint256 amountOut, address tokenOut) external view returns (uint256 amountIn) {
        (uint112 _reserve0, uint112 _reserve1,) = getReserves();
        
        // For stable pairs, we need to solve for input amount iteratively
        // This is a simplified approximation - in production, use binary search
        uint256 estimatedIn = amountOut; // Start with 1:1 estimate
        
        for (uint256 i = 0; i < 10; i++) {
            uint256 out = this.getAmountOut(estimatedIn, tokenOut == token0 ? token1 : token0);
            if (out >= amountOut) {
                amountIn = estimatedIn;
                break;
            }
            estimatedIn = estimatedIn.mul(amountOut).div(out);
        }
        
        // Add small buffer for slippage
        amountIn = amountIn.mul(1001).div(1000);
    }

    /**
     * @notice Emergency pause (only factory)
     */
    function pause() external onlyFactory {
        _pause();
    }

    /**
     * @notice Unpause (only factory)
     */
    function unpause() external onlyFactory {
        _unpause();
    }
}

/**
 * @title ISomniFactory
 * @notice Interface for SomniFactory
 */
interface ISomniFactory {
    function feeTo() external view returns (address);
    function protocolFee() external view returns (uint256);
}

/**
 * @title ISomniCallee
 * @notice Interface for flash loan callbacks
 */
interface ISomniCallee {
    function somniCall(address sender, uint256 amount0, uint256 amount1, bytes calldata data) external;
}