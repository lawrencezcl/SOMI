// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";
import "./libraries/SomniMath.sol";

/**
 * @title SomniPairVolatile
 * @notice Volatile pair implementation using constant product (x*y=k) formula
 * @dev Based on Uniswap V2 with optimizations for Somnia
 */
contract SomniPairVolatile is ERC20, ReentrancyGuard, Pausable {
    using SafeERC20 for IERC20;
    using SomniMath for uint256;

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

    // Errors
    error SomniPairVolatile__InsufficientLiquidity();
    error SomniPairVolatile__InsufficientOutputAmount();
    error SomniPairVolatile__InsufficientInputAmount();
    error SomniPairVolatile__InvalidTo();
    error SomniPairVolatile__InsufficientLiquidityMinted();
    error SomniPairVolatile__InsufficientLiquidityBurned();
    error SomniPairVolatile__K();
    error SomniPairVolatile__AlreadyInitialized();
    error SomniPairVolatile__Unauthorized();
    error SomniPairVolatile__InvalidFee();

    // Constants
    uint256 private constant MINIMUM_LIQUIDITY = 10**3;
    uint256 private constant MAX_FEE = 1000; // 10%

    // State variables
    address public factory;
    address public token0;
    address public token1;
    bool public isStable; // Always false for volatile pairs
    uint256 public fee; // Fee in basis points
    uint256 public amplification; // Not used in volatile pairs, kept for interface compatibility

    uint112 private reserve0;
    uint112 private reserve1;
    uint32 private blockTimestampLast;

    uint256 public price0CumulativeLast;
    uint256 public price1CumulativeLast;
    uint256 public kLast; // reserve0 * reserve1, as of immediately after the most recent liquidity event

    // UQ112x112 encoding
    uint224 constant Q112 = 2**112;

    modifier onlyFactory() {
        if (msg.sender != factory) revert SomniPairVolatile__Unauthorized();
        _;
    }

    constructor() ERC20("SomniSwap LP", "SLP") {
        factory = msg.sender;
    }

    /**
     * @notice Initialize the pair with token addresses and parameters
     * @param _token0 Address of token0
     * @param _token1 Address of token1
     * @param _isStable Whether this is a stable pair (always false for volatile)
     * @param _fee Fee in basis points
     * @param _amplification Amplification parameter (not used for volatile)
     */
    function initialize(
        address _token0,
        address _token1,
        bool _isStable,
        uint256 _fee,
        uint256 _amplification
    ) external onlyFactory {
        if (token0 != address(0)) revert SomniPairVolatile__AlreadyInitialized();
        if (_fee > MAX_FEE) revert SomniPairVolatile__InvalidFee();

        token0 = _token0;
        token1 = _token1;
        isStable = false; // Always false for volatile pairs
        fee = _fee;
        amplification = 0; // Not used for volatile pairs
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
        require(balance0 <= type(uint112).max && balance1 <= type(uint112).max, "SomniPairVolatile: OVERFLOW");
        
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
            liquidity = SomniMath.sqrt(amount0.mul(amount1)).sub(MINIMUM_LIQUIDITY);
            _mint(address(0x000000000000000000000000000000000000dEaD), MINIMUM_LIQUIDITY); // permanently lock the first MINIMUM_LIQUIDITY tokens
        } else {
            liquidity = SomniMath.min(
                amount0.mul(_totalSupply).div(_reserve0),
                amount1.mul(_totalSupply).div(_reserve1)
            );
        }
        
        if (liquidity == 0) revert SomniPairVolatile__InsufficientLiquidityMinted();
        _mint(to, liquidity);

        _update(balance0, balance1, _reserve0, _reserve1);
        if (feeOn) kLast = uint256(reserve0).mul(reserve1); // reserve0 and reserve1 are up-to-date
        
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
        
        if (amount0 == 0 || amount1 == 0) revert SomniPairVolatile__InsufficientLiquidityBurned();
        _burn(address(this), liquidity);
        
        IERC20(_token0).safeTransfer(to, amount0);
        IERC20(_token1).safeTransfer(to, amount1);
        
        balance0 = IERC20(_token0).balanceOf(address(this));
        balance1 = IERC20(_token1).balanceOf(address(this));

        _update(balance0, balance1, _reserve0, _reserve1);
        if (feeOn) kLast = uint256(reserve0).mul(reserve1); // reserve0 and reserve1 are up-to-date
        
        emit Burn(msg.sender, amount0, amount1, to);
    }

    /**
     * @notice Swap tokens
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
        if (amount0Out == 0 && amount1Out == 0) revert SomniPairVolatile__InsufficientOutputAmount();
        (uint112 _reserve0, uint112 _reserve1,) = getReserves();
        if (amount0Out >= _reserve0 || amount1Out >= _reserve1) revert SomniPairVolatile__InsufficientLiquidity();

        uint256 balance0;
        uint256 balance1;
        {
            // scope for _token{0,1}, avoids stack too deep errors
            address _token0 = token0;
            address _token1 = token1;
            if (to == _token0 || to == _token1) revert SomniPairVolatile__InvalidTo();
            
            if (amount0Out > 0) IERC20(_token0).safeTransfer(to, amount0Out);
            if (amount1Out > 0) IERC20(_token1).safeTransfer(to, amount1Out);
            if (data.length > 0) ISomniCallee(to).somniCall(msg.sender, amount0Out, amount1Out, data);
            
            balance0 = IERC20(_token0).balanceOf(address(this));
            balance1 = IERC20(_token1).balanceOf(address(this));
        }
        
        uint256 amount0In = balance0 > _reserve0 - amount0Out ? balance0 - (_reserve0 - amount0Out) : 0;
        uint256 amount1In = balance1 > _reserve1 - amount1Out ? balance1 - (_reserve1 - amount1Out) : 0;
        if (amount0In == 0 && amount1In == 0) revert SomniPairVolatile__InsufficientInputAmount();
        
        {
            // scope for reserve{0,1}Adjusted, avoids stack too deep errors
            uint256 balance0Adjusted = balance0.mul(10000).sub(amount0In.mul(fee));
            uint256 balance1Adjusted = balance1.mul(10000).sub(amount1In.mul(fee));
            if (balance0Adjusted.mul(balance1Adjusted) < uint256(_reserve0).mul(_reserve1).mul(10000**2)) {
                revert SomniPairVolatile__K();
            }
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
        uint256 _kLast = kLast;
        
        if (feeOn) {
            if (_kLast != 0) {
                uint256 rootK = SomniMath.sqrt(uint256(_reserve0).mul(_reserve1));
                uint256 rootKLast = SomniMath.sqrt(_kLast);
                if (rootK > rootKLast) {
                    uint256 numerator = totalSupply().mul(rootK.sub(rootKLast));
                    uint256 denominator = rootK.mul(5).add(rootKLast);
                    uint256 liquidity = numerator.div(denominator);
                    if (liquidity > 0) _mint(feeTo, liquidity);
                }
            }
        } else if (_kLast != 0) {
            kLast = 0;
        }
    }

    /**
     * @notice Set fee for this pair (only factory can call)
     * @param _fee New fee in basis points
     */
    function setFee(uint256 _fee) external onlyFactory {
        if (_fee > MAX_FEE) revert SomniPairVolatile__InvalidFee();
        fee = _fee;
        emit FeeSet(_fee);
    }

    /**
     * @notice Get quote for exact input amount
     * @param amountIn Input amount
     * @param tokenIn Input token address
     * @return amountOut Output amount
     */
    function getAmountOut(uint256 amountIn, address tokenIn) external view returns (uint256 amountOut) {
        (uint112 _reserve0, uint112 _reserve1,) = getReserves();
        
        if (tokenIn == token0) {
            amountOut = SomniMath.getAmountOut(amountIn, _reserve0, _reserve1, fee);
        } else if (tokenIn == token1) {
            amountOut = SomniMath.getAmountOut(amountIn, _reserve1, _reserve0, fee);
        } else {
            amountOut = 0;
        }
    }

    /**
     * @notice Get quote for exact output amount
     * @param amountOut Desired output amount
     * @param tokenOut Output token address
     * @return amountIn Required input amount
     */
    function getAmountIn(uint256 amountOut, address tokenOut) external view returns (uint256 amountIn) {
        (uint112 _reserve0, uint112 _reserve1,) = getReserves();
        
        if (tokenOut == token0) {
            amountIn = SomniMath.getAmountIn(amountOut, _reserve1, _reserve0, fee);
        } else if (tokenOut == token1) {
            amountIn = SomniMath.getAmountIn(amountOut, _reserve0, _reserve1, fee);
        } else {
            amountIn = type(uint256).max;
        }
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