// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./SomniMath.sol";

/**
 * @title StableMath
 * @notice Math library for stable swap calculations using amplified invariant
 * @dev Based on Curve's StableSwap invariant with amplification parameter A
 */
library StableMath {
    using SomniMath for uint256;

    error StableMath__InvalidAmplification();
    error StableMath__ConvergenceFailure();
    error StableMath__InvalidReserves();

    uint256 internal constant A_PRECISION = 100;
    uint256 internal constant MAX_A = 10**6 * A_PRECISION;
    uint256 internal constant MAX_ITERATIONS = 255;
    uint256 internal constant CONVERGENCE_THRESHOLD = 1;

    /**
     * @notice Calculates the StableSwap invariant D
     * @param reserves Array of token reserves
     * @param amplification Amplification parameter A
     * @return D The invariant value
     */
    function calculateInvariant(
        uint256[] memory reserves,
        uint256 amplification
    ) internal pure returns (uint256 D) {
        if (amplification == 0 || amplification > MAX_A) {
            revert StableMath__InvalidAmplification();
        }

        uint256 numTokens = reserves.length;
        if (numTokens < 2) revert StableMath__InvalidReserves();

        uint256 sum = 0;
        for (uint256 i = 0; i < numTokens; i++) {
            sum = sum.add(reserves[i]);
        }

        if (sum == 0) return 0;

        D = sum;
        uint256 Ann = amplification.mul(numTokens);

        for (uint256 i = 0; i < MAX_ITERATIONS; i++) {
            uint256 D_P = D;
            for (uint256 j = 0; j < numTokens; j++) {
                D_P = D_P.mul(D).div(reserves[j].mul(numTokens));
            }
            
            uint256 Dprev = D;
            uint256 numerator = D.mul(Ann.mul(sum).add(D_P.mul(numTokens)));
            uint256 denominator = D.mul(Ann.sub(1)).add(D_P.mul(numTokens + 1));
            D = numerator.div(denominator);

            if (D > Dprev) {
                if (D.sub(Dprev) <= CONVERGENCE_THRESHOLD) break;
            } else {
                if (Dprev.sub(D) <= CONVERGENCE_THRESHOLD) break;
            }
        }
    }

    /**
     * @notice Calculates output amount for stable swap
     * @param i Input token index
     * @param j Output token index  
     * @param dx Input amount
     * @param reserves Current reserves
     * @param amplification Amplification parameter
     * @param fee Fee in basis points
     * @return dy Output amount
     */
    function getStableAmountOut(
        uint256 i,
        uint256 j,
        uint256 dx,
        uint256[] memory reserves,
        uint256 amplification,
        uint256 fee
    ) internal pure returns (uint256 dy) {
        if (i == j) return 0;
        if (dx == 0) return 0;

        uint256 numTokens = reserves.length;
        if (i >= numTokens || j >= numTokens) return 0;

        // Apply fee to input
        uint256 dxWithFee = dx.mul(uint256(10000).sub(fee)).div(10000);
        
        // Calculate new reserve after adding input
        uint256[] memory newReserves = new uint256[](numTokens);
        for (uint256 k = 0; k < numTokens; k++) {
            newReserves[k] = reserves[k];
        }
        newReserves[i] = newReserves[i].add(dxWithFee);

        // Get invariant
        uint256 D = calculateInvariant(reserves, amplification);
        
        // Calculate new balance of output token
        uint256 newY = getY(j, newReserves, amplification, D);
        dy = reserves[j].sub(newY);
    }

    /**
     * @notice Calculates the new balance of token j given new reserves and invariant
     * @param j Token index
     * @param reserves New reserves
     * @param amplification Amplification parameter
     * @param D Target invariant
     * @return y New balance for token j
     */
    function getY(
        uint256 j,
        uint256[] memory reserves,
        uint256 amplification,
        uint256 D
    ) internal pure returns (uint256 y) {
        uint256 numTokens = reserves.length;
        uint256 Ann = amplification.mul(numTokens);
        
        uint256 c = D;
        uint256 S = 0;
        
        for (uint256 i = 0; i < numTokens; i++) {
            if (i != j) {
                S = S.add(reserves[i]);
                c = c.mul(D).div(reserves[i].mul(numTokens));
            }
        }
        
        c = c.mul(D).div(Ann.mul(numTokens));
        uint256 b = S.add(D.div(Ann));
        
        y = D;
        for (uint256 i = 0; i < MAX_ITERATIONS; i++) {
            uint256 yPrev = y;
            y = y.mul(y).add(c).div(y.mul(2).add(b).sub(D));
            
            if (y > yPrev) {
                if (y.sub(yPrev) <= CONVERGENCE_THRESHOLD) break;
            } else {
                if (yPrev.sub(y) <= CONVERGENCE_THRESHOLD) break;
            }
        }
    }

    /**
     * @notice Calculates LP tokens to mint for stable pool
     * @param amounts Array of deposit amounts
     * @param reserves Current reserves
     * @param totalSupply Current LP token supply
     * @param amplification Amplification parameter
     * @param fee Deposit fee in basis points
     * @return lpAmount LP tokens to mint
     */
    function calculateStableLPTokens(
        uint256[] memory amounts,
        uint256[] memory reserves,
        uint256 totalSupply,
        uint256 amplification,
        uint256 fee
    ) internal pure returns (uint256 lpAmount) {
        uint256 numTokens = amounts.length;
        
        // Calculate invariant before deposit
        uint256 D0 = calculateInvariant(reserves, amplification);
        
        // Calculate new reserves after deposit
        uint256[] memory newReserves = new uint256[](numTokens);
        for (uint256 i = 0; i < numTokens; i++) {
            newReserves[i] = reserves[i].add(amounts[i]);
        }
        
        // Calculate invariant after deposit
        uint256 D1 = calculateInvariant(newReserves, amplification);
        
        if (totalSupply == 0) {
            return D1;
        }
        
        // Calculate LP tokens proportional to invariant increase
        lpAmount = totalSupply.mul(D1.sub(D0)).div(D0);
        
        // Apply deposit fee if configured
        if (fee > 0) {
            lpAmount = lpAmount.mul(uint256(10000).sub(fee)).div(10000);
        }
    }

    /**
     * @notice Validates amplification parameter
     */
    function isValidAmplification(uint256 amplification) internal pure returns (bool) {
        return amplification > 0 && amplification <= MAX_A;
    }
}