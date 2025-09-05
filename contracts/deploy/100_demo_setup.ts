import { HardhatRuntimeEnvironment } from "hardhat/types";
import { DeployFunction } from "hardhat-deploy/types";

const func: DeployFunction = async function (hre: HardhatRuntimeEnvironment) {
  const { deployments, getNamedAccounts, ethers } = hre;
  const { get } = deployments;
  const { deployer } = await getNamedAccounts();

  // Only setup demo on localhost
  if (hre.network.name !== "localhost") {
    return;
  }

  console.log("\n🎭 Setting up demo pools and liquidity...");
  
  try {
    // Get deployed contracts
    const factory = await ethers.getContractAt("SomniFactory", (await get("SomniFactory")).address);
    const router = await ethers.getContractAt("SomniRouter", (await get("SomniRouter")).address);
    const somx = await ethers.getContractAt("SOMXToken", (await get("SOMXToken")).address);
    const masterChef = await ethers.getContractAt("MasterChef", (await get("MasterChef")).address);
    
    // Get mock tokens
    const usdc = await ethers.getContractAt("MockERC20", (await get("MockUSDC")).address);
    const usdt = await ethers.getContractAt("MockERC20", (await get("MockUSDT")).address);
    const weth = await ethers.getContractAt("MockERC20", (await get("MockWETH")).address);

    console.log("📋 Contract Addresses:");
    console.log(`Factory: ${await factory.getAddress()}`);
    console.log(`Router: ${await router.getAddress()}`);
    console.log(`SOMX: ${await somx.getAddress()}`);
    console.log(`MasterChef: ${await masterChef.getAddress()}`);
    console.log(`USDC: ${await usdc.getAddress()}`);
    console.log(`USDT: ${await usdt.getAddress()}`);
    console.log(`WETH: ${await weth.getAddress()}`);

    // Create pools
    console.log("\n🏗️  Creating demo pools...");
    
    // Create SOMX/WETH volatile pool
    try {
      const tx1 = await factory.createPair(await somx.getAddress(), await weth.getAddress(), false, 0);
      await tx1.wait();
      console.log("✅ Created SOMX/WETH volatile pool");
    } catch (error: any) {
      if (error.message.includes("PairExists")) {
        console.log("⚠️  SOMX/WETH pool already exists");
      } else {
        throw error;
      }
    }

    // Create USDC/USDT stable pool
    try {
      const tx2 = await factory.createPair(await usdc.getAddress(), await usdt.getAddress(), true, 100);
      await tx2.wait();
      console.log("✅ Created USDC/USDT stable pool");
    } catch (error: any) {
      if (error.message.includes("PairExists")) {
        console.log("⚠️  USDC/USDT pool already exists");
      } else {
        throw error;
      }
    }

    // Create SOMX/USDC volatile pool
    try {
      const tx3 = await factory.createPair(await somx.getAddress(), await usdc.getAddress(), false, 0);
      await tx3.wait();
      console.log("✅ Created SOMX/USDC volatile pool");
    } catch (error: any) {
      if (error.message.includes("PairExists")) {
        console.log("⚠️  SOMX/USDC pool already exists");
      } else {
        throw error;
      }
    }

    // Add farms for the pools
    console.log("\n🌾 Adding farms to MasterChef...");
    
    const somxWethPair = await factory.getPair(await somx.getAddress(), await weth.getAddress(), false);
    const usdcUsdtPair = await factory.getPair(await usdc.getAddress(), await usdt.getAddress(), true);
    const somxUsdcPair = await factory.getPair(await somx.getAddress(), await usdc.getAddress(), false);

    try {
      // Add SOMX/WETH farm (40% allocation)
      const tx4 = await masterChef.add(400, somxWethPair, false);
      await tx4.wait();
      console.log("✅ Added SOMX/WETH farm (40% allocation)");

      // Add USDC/USDT farm (30% allocation)
      const tx5 = await masterChef.add(300, usdcUsdtPair, false);
      await tx5.wait();
      console.log("✅ Added USDC/USDT farm (30% allocation)");

      // Add SOMX/USDC farm (30% allocation)
      const tx6 = await masterChef.add(300, somxUsdcPair, false);
      await tx6.wait();
      console.log("✅ Added SOMX/USDC farm (30% allocation)");
    } catch (error: any) {
      console.log("⚠️  Farms may already be added:", error.message);
    }

    // Mint some tokens to deployer for testing
    console.log("\n💰 Minting test tokens to deployer...");
    const mintAmount = ethers.parseEther("10000");
    
    await usdc.mint(deployer, ethers.parseUnits("50000", 6)); // 50K USDC
    await usdt.mint(deployer, ethers.parseUnits("50000", 6)); // 50K USDT
    await weth.mint(deployer, mintAmount); // 10K WETH
    
    console.log("✅ Minted test tokens to deployer");

    console.log("\n📊 Pool Summary:");
    const pairCount = await factory.allPairsLength();
    console.log(`Total Pools: ${pairCount}`);
    
    for (let i = 0; i < Number(pairCount); i++) {
      const pairAddress = await factory.allPairs(i);
      console.log(`Pool ${i + 1}: ${pairAddress}`);
    }

    console.log("\n✅ Demo setup completed!");
    console.log("\n🎯 Test the DEX:");
    console.log("1. Import the following private key into MetaMask:");
    console.log("   0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80");
    console.log("2. Add localhost network (RPC: http://localhost:8545, Chain ID: 31337)");
    console.log("3. Use the faucet functions on mock tokens to get test tokens");
    console.log("4. Start swapping, providing liquidity, and farming!");

  } catch (error) {
    console.log("❌ Error during demo setup:", error);
  }
};

export default func;
func.tags = ["DemoSetup"];
func.id = "demo_setup";
func.dependencies = ["SOMXToken", "Factory", "Router", "MasterChef", "MockTokens"];
func.runAtTheEnd = true;