import { ethers } from "hardhat";
import { expect } from "chai";

async function testLocalDeployment() {
  console.log("🧪 Testing SomniSwap Local Deployment");
  console.log("=====================================");

  const [deployer] = await ethers.getSigners();
  console.log(`Testing with deployer: ${deployer.address}`);
  console.log(`Deployer balance: ${ethers.formatEther(await deployer.provider.getBalance(deployer.address))} ETH`);

  try {
    // Get deployed contracts
    const factoryAddress = process.env.FACTORY_ADDRESS || "";
    const routerAddress = process.env.ROUTER_ADDRESS || "";
    const somxAddress = process.env.SOMX_ADDRESS || "";
    const masterChefAddress = process.env.MASTERCHEF_ADDRESS || "";

    if (!factoryAddress) {
      console.log("❌ Factory address not found. Please deploy contracts first.");
      return;
    }

    console.log("\n📋 Testing Contract Deployments:");
    
    // Test Factory
    const factory = await ethers.getContractAt("SomniFactory", factoryAddress);
    const pairCount = await factory.allPairsLength();
    console.log(`✅ Factory: ${factoryAddress} (${pairCount} pools)`);

    // Test Router
    const router = await ethers.getContractAt("SomniRouter", routerAddress);
    const routerFactory = await router.factory();
    expect(routerFactory).to.equal(factoryAddress);
    console.log(`✅ Router: ${routerAddress}`);

    // Test SOMX Token
    const somx = await ethers.getContractAt("SOMXToken", somxAddress);
    const somxName = await somx.name();
    const somxSymbol = await somx.symbol();
    const somxSupply = await somx.totalSupply();
    console.log(`✅ SOMX Token: ${somxAddress} (${somxName}, ${somxSymbol}, Supply: ${ethers.formatEther(somxSupply)})`);

    // Test MasterChef
    const masterChef = await ethers.getContractAt("MasterChef", masterChefAddress);
    const somxPerBlock = await masterChef.somxPerBlock();
    const poolLength = await masterChef.poolLength();
    console.log(`✅ MasterChef: ${masterChefAddress} (${ethers.formatEther(somxPerBlock)} SOMX/block, ${poolLength} farms)`);

    console.log("\n🏊 Testing Pool Operations:");
    
    // List all pools
    for (let i = 0; i < Number(pairCount); i++) {
      const pairAddress = await factory.allPairs(i);
      const pair = await ethers.getContractAt("SomniPairVolatile", pairAddress);
      
      const token0 = await pair.token0();
      const token1 = await pair.token1();
      const isStable = await pair.isStable();
      const reserves = await pair.getReserves();
      
      console.log(`Pool ${i + 1}: ${pairAddress}`);
      console.log(`  Token0: ${token0}`);
      console.log(`  Token1: ${token1}`);
      console.log(`  Type: ${isStable ? 'Stable' : 'Volatile'}`);
      console.log(`  Reserve0: ${reserves[0]}`);
      console.log(`  Reserve1: ${reserves[1]}`);
    }

    console.log("\n🌾 Testing Farm Operations:");
    
    // List all farms
    for (let i = 0; i < Number(poolLength); i++) {
      const poolInfo = await masterChef.poolInfo(i);
      console.log(`Farm ${i}: LP Token ${poolInfo.lpToken}`);
      console.log(`  Allocation Points: ${poolInfo.allocPoint}`);
      console.log(`  Total Staked: ${poolInfo.totalStaked}`);
    }

    console.log("\n✅ All tests passed! SomniSwap is ready for testing.");
    console.log("\n🎯 Ready for frontend testing:");
    console.log("1. Start the frontend: cd app && pnpm dev");
    console.log("2. Open http://localhost:3000");
    console.log("3. Connect with test account and start swapping!");

  } catch (error) {
    console.error("❌ Test failed:", error);
    throw error;
  }
}

testLocalDeployment()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });