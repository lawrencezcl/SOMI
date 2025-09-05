import { ethers } from "hardhat";
import { formatEther, parseEther } from "viem";

async function main() {
  const [deployer] = await ethers.getSigners();
  
  console.log("🎯 SomniSwap Demo Setup");
  console.log("========================");
  console.log("Setting up initial pools and liquidity for demo purposes");
  console.log(`Deployer: ${deployer.address}`);
  console.log(`Balance: ${formatEther(await deployer.provider.getBalance(deployer.address))} ETH`);
  console.log();

  // Get deployed contract addresses (these would be read from deployments or env)
  const FACTORY_ADDRESS = process.env.FACTORY_ADDRESS || "";
  const ROUTER_ADDRESS = process.env.ROUTER_ADDRESS || "";
  const SOMX_ADDRESS = process.env.SOMX_ADDRESS || "";

  if (!FACTORY_ADDRESS || !ROUTER_ADDRESS || !SOMX_ADDRESS) {
    console.log("❌ Error: Contract addresses not found");
    console.log("Please set FACTORY_ADDRESS, ROUTER_ADDRESS, and SOMX_ADDRESS environment variables");
    process.exit(1);
  }

  // Get contract instances
  const factory = await ethers.getContractAt("SomniFactory", FACTORY_ADDRESS);
  const router = await ethers.getContractAt("SomniRouter", ROUTER_ADDRESS);
  const somx = await ethers.getContractAt("SOMXToken", SOMX_ADDRESS);

  console.log("📋 Contract Addresses:");
  console.log(`Factory: ${FACTORY_ADDRESS}`);
  console.log(`Router: ${ROUTER_ADDRESS}`);
  console.log(`SOMX Token: ${SOMX_ADDRESS}`);
  console.log();

  // Mock token addresses (for demo - these would be real deployed tokens)
  const MOCK_USDC = "0x1234567890123456789012345678901234567890";
  const MOCK_USDT = "0x2345678901234567890123456789012345678901";
  const WETH = await router.WETH();

  console.log("🏗️  Creating initial pools...");
  
  try {
    // Create SOMX/WETH volatile pool
    console.log("Creating SOMX/WETH volatile pool...");
    const tx1 = await factory.createPair(SOMX_ADDRESS, WETH, false, 0);
    await tx1.wait();
    const somxWethPool = await factory.getPair(SOMX_ADDRESS, WETH, false);
    console.log(`✅ SOMX/WETH Pool: ${somxWethPool}`);

    // Create USDC/USDT stable pool
    console.log("Creating USDC/USDT stable pool...");
    const tx2 = await factory.createPair(MOCK_USDC, MOCK_USDT, true, 100); // A = 100
    await tx2.wait();
    const usdcUsdtPool = await factory.getPair(MOCK_USDC, MOCK_USDT, true);
    console.log(`✅ USDC/USDT Pool: ${usdcUsdtPool}`);

    // Create SOMX/USDC volatile pool
    console.log("Creating SOMX/USDC volatile pool...");
    const tx3 = await factory.createPair(SOMX_ADDRESS, MOCK_USDC, false, 0);
    await tx3.wait();
    const somxUsdcPool = await factory.getPair(SOMX_ADDRESS, MOCK_USDC, false);
    console.log(`✅ SOMX/USDC Pool: ${somxUsdcPool}`);

  } catch (error: any) {
    if (error.message.includes("PairExists")) {
      console.log("⚠️  Pools already exist, skipping creation...");
    } else {
      throw error;
    }
  }

  console.log();
  console.log("📊 Pool Summary:");
  const pairCount = await factory.allPairsLength();
  console.log(`Total Pools: ${pairCount}`);
  
  for (let i = 0; i < Number(pairCount); i++) {
    const pairAddress = await factory.allPairs(i);
    console.log(`Pool ${i + 1}: ${pairAddress}`);
  }

  console.log();
  console.log("✅ Demo setup completed!");
  console.log();
  console.log("🎯 Next steps:");
  console.log("1. Fund your wallet with testnet tokens");
  console.log("2. Use the frontend to add liquidity to pools");
  console.log("3. Start swapping tokens");
  console.log("4. Stake LP tokens in farms to earn SOMX rewards");
  console.log();
  console.log("💡 Tip: Use the Somnia testnet faucet to get test tokens");
  console.log("🌐 Frontend URL: http://localhost:3000 (after running pnpm dev)");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });