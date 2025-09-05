// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title SomniMath
 * @notice Math library with safe arithmetic operations and AMM-specific calculations
 */
library SomniMath {
    error SomniMath__DivisionByZero();
    error SomniMath__SubtractionUnderflow();
    error SomniMath__AdditionOverflow();
    error SomniMath__MultiplicationOverflow();

    uint256 internal constant MAX_UINT256 = type(uint256).max;

    /**
     * @notice Safely adds two numbers
     */
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        if (c < a) revert SomniMath__AdditionOverflow();
        return c;
    }

    /**
     * @notice Safely subtracts two numbers
     */
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        if (b > a) revert SomniMath__SubtractionUnderflow();
        return a - b;
    }

    /**
     * @notice Safely multiplies two numbers
     */
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        if (a == 0) return 0;
        uint256 c = a * b;
        if (c / a != b) revert SomniMath__MultiplicationOverflow();
        return c;
    }

    /**
     * @notice Safely divides two numbers
     */
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        if (b == 0) revert SomniMath__DivisionByZero();
        return a / b;
    }

    /**
     * @notice Returns the minimum of two numbers
     */
    function min(uint256 a, uint256 b) internal pure returns (uint256) {
        return a < b ? a : b;
    }

    /**
     * @notice Returns the maximum of two numbers
     */
    function max(uint256 a, uint256 b) internal pure returns (uint256) {
        return a > b ? a : b;
    }

    /**
     * @notice Calculates square root using Babylonian method
     */
    function sqrt(uint256 y) internal pure returns (uint256 z) {
        if (y > 3) {
            z = y;
            uint256 x = y / 2 + 1;
            while (x < z) {
                z = x;
                x = (y / x + x) / 2;
            }
        } else if (y != 0) {
            z = 1;
        }
    }

    /**
     * @notice Calculates the k invariant for constant product pools
     */
    function calculateK(uint256 reserve0, uint256 reserve1) internal pure returns (uint256) {
        return mul(reserve0, reserve1);
    }

    /**
     * @notice Calculates output amount for volatile pool swaps (x*y=k)
     * @param amountIn Input amount
     * @param reserveIn Input token reserve
     * @param reserveOut Output token reserve
     * @param fee Fee in basis points (e.g., 30 for 0.3%)
     */
    function getAmountOut(
        uint256 amountIn,
        uint256 reserveIn,
        uint256 reserveOut,
        uint256 fee
    ) internal pure returns (uint256 amountOut) {
        if (amountIn == 0) return 0;
        if (reserveIn == 0 || reserveOut == 0) return 0;
        
        uint256 amountInWithFee = mul(amountIn, sub(10000, fee));
        uint256 numerator = mul(amountInWithFee, reserveOut);
        uint256 denominator = add(mul(reserveIn, 10000), amountInWithFee);
        amountOut = div(numerator, denominator);
    }

    /**
     * @notice Calculates input amount for volatile pool swaps (x*y=k)
     * @param amountOut Desired output amount
     * @param reserveIn Input token reserve
     * @param reserveOut Output token reserve
     * @param fee Fee in basis points
     */
    function getAmountIn(
        uint256 amountOut,
        uint256 reserveIn,
        uint256 reserveOut,
        uint256 fee
    ) internal pure returns (uint256 amountIn) {
        if (amountOut == 0) return 0;
        if (reserveIn == 0 || reserveOut == 0) return 0;
        
        uint256 numerator = mul(mul(reserveIn, amountOut), 10000);
        uint256 denominator = mul(sub(reserveOut, amountOut), sub(10000, fee));
        amountIn = add(div(numerator, denominator), 1);
    }

    /**
     * @notice Calculates optimal LP amounts to prevent front-running
     */
    function quote(uint256 amountA, uint256 reserveA, uint256 reserveB) 
        internal 
        pure 
        returns (uint256 amountB) 
    {
        if (amountA == 0) return 0;
        if (reserveA == 0 || reserveB == 0) return 0;
        amountB = div(mul(amountA, reserveB), reserveA);
    }
}