// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "./libraries/SomniMath.sol";
import "./libraries/StableMath.sol";

/**
 * @title SomniRouter
 * @notice Router contract for SomniSwap DEX with smart routing capabilities
 * @dev Handles swaps, liquidity operations, and multi-hop routing
 */
contract SomniRouter is ReentrancyGuard, Pausable, Ownable {
    using SafeERC20 for IERC20;
    using SomniMath for uint256;

    // Events
    event Swap(
        address indexed user,
        address indexed tokenIn,
        address indexed tokenOut,
        uint256 amountIn,
        uint256 amountOut,
        address[] pairs
    );
    event LiquidityAdded(
        address indexed user,
        address indexed pair,
        uint256 amountA,
        uint256 amountB,
        uint256 liquidity
    );
    event LiquidityRemoved(
        address indexed user,
        address indexed pair,
        uint256 liquidity,
        uint256 amountA,
        uint256 amountB
    );

    // Errors
    error SomniRouter__ExpiredDeadline();
    error SomniRouter__InsufficientOutputAmount();
    error SomniRouter__ExcessiveInputAmount();
    error SomniRouter__InsufficientLiquidity();
    error SomniRouter__InvalidPath();
    error SomniRouter__InsufficientAllowance();
    error SomniRouter__InsufficientBalance();
    error SomniRouter__TransferFailed();
    error SomniRouter__InvalidAmounts();
    error SomniRouter__PairNotExists();

    // State variables
    address public immutable factory;
    address public immutable WETH;

    // Route struct for multi-hop swaps
    struct Route {
        address from;
        address to;
        bool stable;
        address pair;
    }

    modifier ensure(uint256 deadline) {
        if (block.timestamp > deadline) revert SomniRouter__ExpiredDeadline();
        _;
    }

    constructor(address _factory, address _WETH) Ownable(msg.sender) {
        factory = _factory;
        WETH = _WETH;
    }

    receive() external payable {
        assert(msg.sender == WETH); // only accept ETH via fallback from the WETH contract
    }

    // ============ SWAP FUNCTIONS ============

    /**
     * @notice Swap exact tokens for tokens
     * @param amountIn Exact amount of input tokens
     * @param amountOutMin Minimum amount of output tokens
     * @param routes Array of routes for multi-hop swaps
     * @param to Address to receive output tokens
     * @param deadline Transaction deadline
     * @return amounts Array of amounts for each step
     */
    function swapExactTokensForTokens(
        uint256 amountIn,
        uint256 amountOutMin,
        Route[] calldata routes,
        address to,
        uint256 deadline
    ) external nonReentrant whenNotPaused ensure(deadline) returns (uint256[] memory amounts) {
        amounts = getAmountsOut(amountIn, routes);
        if (amounts[amounts.length - 1] < amountOutMin) {
            revert SomniRouter__InsufficientOutputAmount();
        }
        
        IERC20(routes[0].from).safeTransferFrom(
            msg.sender,
            _pairFor(routes[0].from, routes[0].to, routes[0].stable),
            amounts[0]
        );
        _swap(amounts, routes, to);
        
        emit Swap(
            msg.sender,
            routes[0].from,
            routes[routes.length - 1].to,
            amountIn,
            amounts[amounts.length - 1],
            _getPairs(routes)
        );
    }

    /**
     * @notice Swap tokens for exact tokens
     * @param amountOut Exact amount of output tokens desired
     * @param amountInMax Maximum amount of input tokens
     * @param routes Array of routes for multi-hop swaps
     * @param to Address to receive output tokens
     * @param deadline Transaction deadline
     * @return amounts Array of amounts for each step
     */
    function swapTokensForExactTokens(
        uint256 amountOut,
        uint256 amountInMax,
        Route[] calldata routes,
        address to,
        uint256 deadline
    ) external nonReentrant whenNotPaused ensure(deadline) returns (uint256[] memory amounts) {
        amounts = getAmountsIn(amountOut, routes);
        if (amounts[0] > amountInMax) {
            revert SomniRouter__ExcessiveInputAmount();
        }
        
        IERC20(routes[0].from).safeTransferFrom(
            msg.sender,
            _pairFor(routes[0].from, routes[0].to, routes[0].stable),
            amounts[0]
        );
        _swap(amounts, routes, to);
        
        emit Swap(
            msg.sender,
            routes[0].from,
            routes[routes.length - 1].to,
            amounts[0],
            amountOut,
            _getPairs(routes)
        );
    }

    /**
     * @notice Swap exact ETH for tokens
     * @param amountOutMin Minimum amount of output tokens
     * @param routes Array of routes
     * @param to Address to receive output tokens
     * @param deadline Transaction deadline
     * @return amounts Array of amounts for each step
     */
    function swapExactETHForTokens(
        uint256 amountOutMin,
        Route[] calldata routes,
        address to,
        uint256 deadline
    ) external payable nonReentrant whenNotPaused ensure(deadline) returns (uint256[] memory amounts) {
        require(routes[0].from == WETH, "SomniRouter: INVALID_PATH");
        amounts = getAmountsOut(msg.value, routes);
        if (amounts[amounts.length - 1] < amountOutMin) {
            revert SomniRouter__InsufficientOutputAmount();
        }
        
        IWETH(WETH).deposit{value: amounts[0]}();
        assert(IWETH(WETH).transfer(_pairFor(routes[0].from, routes[0].to, routes[0].stable), amounts[0]));
        _swap(amounts, routes, to);
    }

    /**
     * @notice Swap tokens for exact ETH
     * @param amountOut Exact amount of ETH desired
     * @param amountInMax Maximum amount of input tokens
     * @param routes Array of routes
     * @param to Address to receive ETH
     * @param deadline Transaction deadline
     * @return amounts Array of amounts for each step
     */
    function swapTokensForExactETH(
        uint256 amountOut,
        uint256 amountInMax,
        Route[] calldata routes,
        address to,
        uint256 deadline
    ) external nonReentrant whenNotPaused ensure(deadline) returns (uint256[] memory amounts) {
        require(routes[routes.length - 1].to == WETH, "SomniRouter: INVALID_PATH");
        amounts = getAmountsIn(amountOut, routes);
        if (amounts[0] > amountInMax) {
            revert SomniRouter__ExcessiveInputAmount();
        }
        
        IERC20(routes[0].from).safeTransferFrom(
            msg.sender,
            _pairFor(routes[0].from, routes[0].to, routes[0].stable),
            amounts[0]
        );
        _swap(amounts, routes, address(this));
        IWETH(WETH).withdraw(amounts[amounts.length - 1]);
        _safeTransferETH(to, amounts[amounts.length - 1]);
    }

    // ============ LIQUIDITY FUNCTIONS ============

    /**
     * @notice Add liquidity to a pair
     * @param tokenA Address of first token
     * @param tokenB Address of second token
     * @param stable Whether this is a stable pair
     * @param amountADesired Desired amount of tokenA
     * @param amountBDesired Desired amount of tokenB
     * @param amountAMin Minimum amount of tokenA
     * @param amountBMin Minimum amount of tokenB
     * @param to Address to receive LP tokens
     * @param deadline Transaction deadline
     * @return amountA Actual amount of tokenA added
     * @return amountB Actual amount of tokenB added
     * @return liquidity Amount of LP tokens minted
     */
    function addLiquidity(
        address tokenA,
        address tokenB,
        bool stable,
        uint256 amountADesired,
        uint256 amountBDesired,
        uint256 amountAMin,
        uint256 amountBMin,
        address to,
        uint256 deadline
    ) external nonReentrant whenNotPaused ensure(deadline) 
        returns (uint256 amountA, uint256 amountB, uint256 liquidity) 
    {
        (amountA, amountB) = _addLiquidity(
            tokenA,
            tokenB,
            stable,
            amountADesired,
            amountBDesired,
            amountAMin,
            amountBMin
        );
        address pair = _pairFor(tokenA, tokenB, stable);
        IERC20(tokenA).safeTransferFrom(msg.sender, pair, amountA);
        IERC20(tokenB).safeTransferFrom(msg.sender, pair, amountB);
        liquidity = ISomniPair(pair).mint(to);
        
        emit LiquidityAdded(msg.sender, pair, amountA, amountB, liquidity);
    }

    /**
     * @notice Add liquidity with ETH
     * @param token Address of the token to pair with ETH
     * @param stable Whether this is a stable pair
     * @param amountTokenDesired Desired amount of token
     * @param amountTokenMin Minimum amount of token
     * @param amountETHMin Minimum amount of ETH
     * @param to Address to receive LP tokens
     * @param deadline Transaction deadline
     * @return amountToken Actual amount of token added
     * @return amountETH Actual amount of ETH added
     * @return liquidity Amount of LP tokens minted
     */
    function addLiquidityETH(
        address token,
        bool stable,
        uint256 amountTokenDesired,
        uint256 amountTokenMin,
        uint256 amountETHMin,
        address to,
        uint256 deadline
    ) external payable nonReentrant whenNotPaused ensure(deadline)
        returns (uint256 amountToken, uint256 amountETH, uint256 liquidity)
    {
        (amountToken, amountETH) = _addLiquidity(
            token,
            WETH,
            stable,
            amountTokenDesired,
            msg.value,
            amountTokenMin,
            amountETHMin
        );
        address pair = _pairFor(token, WETH, stable);
        IERC20(token).safeTransferFrom(msg.sender, pair, amountToken);
        IWETH(WETH).deposit{value: amountETH}();
        assert(IWETH(WETH).transfer(pair, amountETH));
        liquidity = ISomniPair(pair).mint(to);
        
        // refund dust eth, if any
        if (msg.value > amountETH) _safeTransferETH(msg.sender, msg.value - amountETH);
        
        emit LiquidityAdded(msg.sender, pair, amountToken, amountETH, liquidity);
    }

    /**
     * @notice Remove liquidity from a pair
     * @param tokenA Address of first token
     * @param tokenB Address of second token
     * @param stable Whether this is a stable pair
     * @param liquidity Amount of LP tokens to burn
     * @param amountAMin Minimum amount of tokenA to receive
     * @param amountBMin Minimum amount of tokenB to receive
     * @param to Address to receive tokens
     * @param deadline Transaction deadline
     * @return amountA Amount of tokenA received
     * @return amountB Amount of tokenB received
     */
    function removeLiquidity(
        address tokenA,
        address tokenB,
        bool stable,
        uint256 liquidity,
        uint256 amountAMin,
        uint256 amountBMin,
        address to,
        uint256 deadline
    ) external nonReentrant whenNotPaused ensure(deadline) returns (uint256 amountA, uint256 amountB) {
        address pair = _pairFor(tokenA, tokenB, stable);
        IERC20(pair).safeTransferFrom(msg.sender, pair, liquidity);
        (uint256 amount0, uint256 amount1) = ISomniPair(pair).burn(to);
        (address token0,) = _sortTokens(tokenA, tokenB);
        (amountA, amountB) = tokenA == token0 ? (amount0, amount1) : (amount1, amount0);
        if (amountA < amountAMin) revert SomniRouter__InsufficientOutputAmount();
        if (amountB < amountBMin) revert SomniRouter__InsufficientOutputAmount();
        
        emit LiquidityRemoved(msg.sender, pair, liquidity, amountA, amountB);
    }

    /**
     * @notice Remove liquidity with ETH
     * @param token Address of the token paired with ETH
     * @param stable Whether this is a stable pair
     * @param liquidity Amount of LP tokens to burn
     * @param amountTokenMin Minimum amount of token to receive
     * @param amountETHMin Minimum amount of ETH to receive
     * @param to Address to receive tokens
     * @param deadline Transaction deadline
     * @return amountToken Amount of token received
     * @return amountETH Amount of ETH received
     */
    function removeLiquidityETH(
        address token,
        bool stable,
        uint256 liquidity,
        uint256 amountTokenMin,
        uint256 amountETHMin,
        address to,
        uint256 deadline
    ) external nonReentrant whenNotPaused ensure(deadline) returns (uint256 amountToken, uint256 amountETH) {
        (amountToken, amountETH) = removeLiquidity(
            token,
            WETH,
            stable,
            liquidity,
            amountTokenMin,
            amountETHMin,
            address(this),
            deadline
        );
        IERC20(token).safeTransfer(to, amountToken);
        IWETH(WETH).withdraw(amountETH);
        _safeTransferETH(to, amountETH);
    }

    // ============ VIEW FUNCTIONS ============

    /**
     * @notice Calculate amounts out for a given input amount through routes
     * @param amountIn Input amount
     * @param routes Array of routes
     * @return amounts Array of amounts for each step
     */
    function getAmountsOut(uint256 amountIn, Route[] memory routes) 
        public 
        view 
        returns (uint256[] memory amounts) 
    {
        if (routes.length < 1) revert SomniRouter__InvalidPath();
        amounts = new uint256[](routes.length + 1);
        amounts[0] = amountIn;
        
        for (uint256 i = 0; i < routes.length; i++) {
            address pair = _pairFor(routes[i].from, routes[i].to, routes[i].stable);
            amounts[i + 1] = ISomniPair(pair).getAmountOut(amounts[i], routes[i].from);
        }
    }

    /**
     * @notice Calculate amounts in for a given output amount through routes
     * @param amountOut Output amount desired
     * @param routes Array of routes
     * @return amounts Array of amounts for each step
     */
    function getAmountsIn(uint256 amountOut, Route[] memory routes) 
        public 
        view 
        returns (uint256[] memory amounts) 
    {
        if (routes.length < 1) revert SomniRouter__InvalidPath();
        amounts = new uint256[](routes.length + 1);
        amounts[amounts.length - 1] = amountOut;
        
        for (uint256 i = routes.length; i > 0; i--) {
            address pair = _pairFor(routes[i - 1].from, routes[i - 1].to, routes[i - 1].stable);
            amounts[i - 1] = ISomniPair(pair).getAmountIn(amounts[i], routes[i - 1].to);
        }
    }

    /**
     * @notice Get the best route for a swap between two tokens
     * @param tokenIn Input token
     * @param tokenOut Output token
     * @param amountIn Input amount
     * @return bestRoute Best route found
     * @return bestAmountOut Best output amount
     */
    function getBestRoute(address tokenIn, address tokenOut, uint256 amountIn) 
        external 
        view 
        returns (Route[] memory bestRoute, uint256 bestAmountOut) 
    {
        // Try direct routes (both stable and volatile)
        Route[] memory directVolatile = new Route[](1);
        directVolatile[0] = Route(tokenIn, tokenOut, false, address(0));
        
        Route[] memory directStable = new Route[](1);
        directStable[0] = Route(tokenIn, tokenOut, true, address(0));
        
        uint256 volatileOut = _tryRoute(directVolatile, amountIn);
        uint256 stableOut = _tryRoute(directStable, amountIn);
        
        if (volatileOut >= stableOut && volatileOut > 0) {
            bestRoute = directVolatile;
            bestAmountOut = volatileOut;
        } else if (stableOut > 0) {
            bestRoute = directStable;
            bestAmountOut = stableOut;
        }
        
        // TODO: Add multi-hop routing through WETH or stablecoins
        // For hackathon, we'll keep it simple with direct routes
    }

    // ============ INTERNAL FUNCTIONS ============

    /**
     * @notice Execute swap through multiple pairs
     * @param amounts Array of amounts
     * @param routes Array of routes
     * @param _to Final recipient
     */
    function _swap(uint256[] memory amounts, Route[] memory routes, address _to) internal {
        for (uint256 i = 0; i < routes.length; i++) {
            (address input, address output) = (routes[i].from, routes[i].to);
            (address token0,) = _sortTokens(input, output);
            uint256 amountOut = amounts[i + 1];
            (uint256 amount0Out, uint256 amount1Out) = input == token0 ? 
                (uint256(0), amountOut) : (amountOut, uint256(0));
            address to = i < routes.length - 1 ? 
                _pairFor(routes[i + 1].from, routes[i + 1].to, routes[i + 1].stable) : _to;
            ISomniPair(_pairFor(input, output, routes[i].stable)).swap(
                amount0Out, amount1Out, to, new bytes(0)
            );
        }
    }

    /**
     * @notice Calculate optimal amounts for adding liquidity
     * @param tokenA First token
     * @param tokenB Second token
     * @param stable Whether stable pair
     * @param amountADesired Desired amount A
     * @param amountBDesired Desired amount B
     * @param amountAMin Minimum amount A
     * @param amountBMin Minimum amount B
     * @return amountA Optimal amount A
     * @return amountB Optimal amount B
     */
    function _addLiquidity(
        address tokenA,
        address tokenB,
        bool stable,
        uint256 amountADesired,
        uint256 amountBDesired,
        uint256 amountAMin,
        uint256 amountBMin
    ) internal view returns (uint256 amountA, uint256 amountB) {
        address pair = _pairFor(tokenA, tokenB, stable);
        (uint256 reserveA, uint256 reserveB) = _getReserves(tokenA, tokenB, stable);
        
        if (reserveA == 0 && reserveB == 0) {
            (amountA, amountB) = (amountADesired, amountBDesired);
        } else {
            uint256 amountBOptimal = SomniMath.quote(amountADesired, reserveA, reserveB);
            if (amountBOptimal <= amountBDesired) {
                if (amountBOptimal < amountBMin) revert SomniRouter__InsufficientLiquidity();
                (amountA, amountB) = (amountADesired, amountBOptimal);
            } else {
                uint256 amountAOptimal = SomniMath.quote(amountBDesired, reserveB, reserveA);
                assert(amountAOptimal <= amountADesired);
                if (amountAOptimal < amountAMin) revert SomniRouter__InsufficientLiquidity();
                (amountA, amountB) = (amountAOptimal, amountBDesired);
            }
        }
    }

    /**
     * @notice Get reserves for a token pair
     * @param tokenA First token
     * @param tokenB Second token
     * @param stable Whether stable pair
     * @return reserveA Reserve of token A
     * @return reserveB Reserve of token B
     */
    function _getReserves(address tokenA, address tokenB, bool stable) 
        internal 
        view 
        returns (uint256 reserveA, uint256 reserveB) 
    {
        (address token0,) = _sortTokens(tokenA, tokenB);
        address pair = _pairFor(tokenA, tokenB, stable);
        (uint256 reserve0, uint256 reserve1,) = ISomniPair(pair).getReserves();
        (reserveA, reserveB) = tokenA == token0 ? (reserve0, reserve1) : (reserve1, reserve0);
    }

    /**
     * @notice Sort tokens in ascending order
     * @param tokenA First token
     * @param tokenB Second token
     * @return token0 Lower address token
     * @return token1 Higher address token
     */
    function _sortTokens(address tokenA, address tokenB) 
        internal 
        pure 
        returns (address token0, address token1) 
    {
        require(tokenA != tokenB, "SomniRouter: IDENTICAL_ADDRESSES");
        (token0, token1) = tokenA < tokenB ? (tokenA, tokenB) : (tokenB, tokenA);
        require(token0 != address(0), "SomniRouter: ZERO_ADDRESS");
    }

    /**
     * @notice Calculate pair address
     * @param tokenA First token
     * @param tokenB Second token
     * @param stable Whether stable pair
     * @return pair Pair address
     */
    function _pairFor(address tokenA, address tokenB, bool stable) 
        internal 
        view 
        returns (address pair) 
    {
        pair = ISomniFactory(factory).getPair(tokenA, tokenB, stable);
        if (pair == address(0)) revert SomniRouter__PairNotExists();
    }

    /**
     * @notice Try a route and return output amount (0 if route doesn't exist)
     * @param routes Array of routes
     * @param amountIn Input amount
     * @return amountOut Output amount (0 if route invalid)
     */
    function _tryRoute(Route[] memory routes, uint256 amountIn) internal view returns (uint256 amountOut) {
        try this.getAmountsOut(amountIn, routes) returns (uint256[] memory amounts) {
            amountOut = amounts[amounts.length - 1];
        } catch {
            amountOut = 0;
        }
    }

    /**
     * @notice Get pairs from routes
     * @param routes Array of routes
     * @return pairs Array of pair addresses
     */
    function _getPairs(Route[] memory routes) internal view returns (address[] memory pairs) {
        pairs = new address[](routes.length);
        for (uint256 i = 0; i < routes.length; i++) {
            pairs[i] = _pairFor(routes[i].from, routes[i].to, routes[i].stable);
        }
    }

    /**
     * @notice Safe ETH transfer
     * @param to Recipient address
     * @param value Amount to transfer
     */
    function _safeTransferETH(address to, uint256 value) internal {
        (bool success,) = to.call{value: value}(new bytes(0));
        require(success, "SomniRouter: ETH_TRANSFER_FAILED");
    }

    // ============ ADMIN FUNCTIONS ============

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

// ============ INTERFACES ============

interface ISomniFactory {
    function getPair(address tokenA, address tokenB, bool stable) external view returns (address);
}

interface ISomniPair {
    function getReserves() external view returns (uint112 reserve0, uint112 reserve1, uint32 blockTimestampLast);
    function mint(address to) external returns (uint256 liquidity);
    function burn(address to) external returns (uint256 amount0, uint256 amount1);
    function swap(uint256 amount0Out, uint256 amount1Out, address to, bytes calldata data) external;
    function getAmountOut(uint256 amountIn, address tokenIn) external view returns (uint256 amountOut);
    function getAmountIn(uint256 amountOut, address tokenOut) external view returns (uint256 amountIn);
}

interface IWETH {
    function deposit() external payable;
    function transfer(address to, uint256 value) external returns (bool);
    function withdraw(uint256) external;
}