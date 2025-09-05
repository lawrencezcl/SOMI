// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../src/SomniFactory.sol";
import "../src/SomniPairVolatile.sol";
import "../src/SomniPairStable.sol";
import "../src/SomniRouter.sol";
import "../src/SOMXToken.sol";
import "../src/MasterChef.sol";

contract SomniSwapTest is Test {
    SomniFactory factory;
    SomniPairVolatile volatilePairImpl;
    SomniPairStable stablePairImpl;
    SomniRouter router;
    SOMXToken somx;
    MasterChef masterChef;

    address owner = address(1);
    address user1 = address(2);
    address user2 = address(3);
    address weth = address(4);

    function setUp() public {
        vm.startPrank(owner);

        // Deploy implementations
        volatilePairImpl = new SomniPairVolatile();
        stablePairImpl = new SomniPairStable();

        // Deploy factory
        factory = new SomniFactory(address(volatilePairImpl), address(stablePairImpl));

        // Deploy router
        router = new SomniRouter(address(factory), weth);

        // Deploy SOMX token
        somx = new SOMXToken();

        // Deploy MasterChef
        masterChef = new MasterChef(somx, 10 ether, block.number + 100);

        // Add MasterChef as minter
        somx.addMinter(address(masterChef));

        vm.stopPrank();
    }

    function testFactoryDeployment() public {
        assertEq(factory.volatilePairImplementation(), address(volatilePairImpl));
        assertEq(factory.stablePairImplementation(), address(stablePairImpl));
        assertEq(factory.allPairsLength(), 0);
    }

    function testTokenDeployment() public {
        assertEq(somx.name(), "SomniSwap Token");
        assertEq(somx.symbol(), "SOMX");
        assertEq(somx.decimals(), 18);
        assertEq(somx.totalSupply(), 40_000_000 * 10**18); // Initial distribution
    }

    function testCreateVolatilePair() public {
        vm.startPrank(owner);

        address token0 = address(0x1000);
        address token1 = address(0x2000);

        address pair = factory.createPair(token0, token1, false, 0);
        
        assertEq(factory.allPairsLength(), 1);
        assertEq(factory.getPair(token0, token1, false), pair);
        assertEq(factory.getPair(token1, token0, false), pair);

        vm.stopPrank();
    }

    function testCreateStablePair() public {
        vm.startPrank(owner);

        address token0 = address(0x1000);
        address token1 = address(0x2000);
        uint256 amplification = 100;

        address pair = factory.createPair(token0, token1, true, amplification);
        
        assertEq(factory.allPairsLength(), 1);
        assertEq(factory.getPair(token0, token1, true), pair);
        assertEq(factory.getPair(token1, token0, true), pair);

        // Check pair parameters
        ISomniPair pairContract = ISomniPair(pair);
        assertEq(pairContract.isStable(), true);
        assertEq(pairContract.amplification(), amplification);

        vm.stopPrank();
    }

    function testCannotCreateDuplicatePair() public {
        vm.startPrank(owner);

        address token0 = address(0x1000);
        address token1 = address(0x2000);

        // Create first pair
        factory.createPair(token0, token1, false, 0);

        // Try to create duplicate - should revert
        vm.expectRevert(SomniFactory.SomniFactory__PairExists.selector);
        factory.createPair(token0, token1, false, 0);

        vm.stopPrank();
    }

    function testMasterChefInitialization() public {
        assertEq(address(masterChef.somx()), address(somx));
        assertEq(masterChef.somxPerBlock(), 10 ether);
        assertEq(masterChef.poolLength(), 0);
    }

    function testSOMXMinting() public {
        vm.startPrank(address(masterChef));

        uint256 balanceBefore = somx.balanceOf(user1);
        somx.mint(user1, 1000 ether);
        uint256 balanceAfter = somx.balanceOf(user1);

        assertEq(balanceAfter - balanceBefore, 1000 ether);

        vm.stopPrank();
    }

    function testNonMinterCannotMint() public {
        vm.startPrank(user1);

        vm.expectRevert(SOMXToken.SOMXToken__NotMinter.selector);
        somx.mint(user1, 1000 ether);

        vm.stopPrank();
    }

    function testRouterInitialization() public {
        assertEq(router.factory(), address(factory));
        assertEq(router.WETH(), weth);
    }

    function testPredictPairAddress() public {
        address token0 = address(0x1000);
        address token1 = address(0x2000);

        address predictedAddress = factory.predictPairAddress(token0, token1, false);
        address actualAddress = factory.createPair(token0, token1, false, 0);

        assertEq(predictedAddress, actualAddress);
    }
}