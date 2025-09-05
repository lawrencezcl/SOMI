import { HardhatRuntimeEnvironment } from "hardhat/types";
import { DeployFunction } from "hardhat-deploy/types";

const func: DeployFunction = async function (hre: HardhatRuntimeEnvironment) {
  const { deployments, getNamedAccounts } = hre;
  const { get } = deployments;
  const { deployer } = await getNamedAccounts();

  console.log("\n" + "=".repeat(60));
  console.log("SOMNISWAP DEPLOYMENT SUMMARY");
  console.log("=".repeat(60));
  console.log(`Network: ${hre.network.name}`);
  console.log(`Deployer: ${deployer}`);
  console.log();

  try {
    const somxToken = await get("SOMXToken");
    console.log(`SOMXToken: ${somxToken.address}`);
    
    const volatilePair = await get("SomniPairVolatile");
    console.log(`SomniPairVolatile (Implementation): ${volatilePair.address}`);
    
    const stablePair = await get("SomniPairStable");
    console.log(`SomniPairStable (Implementation): ${stablePair.address}`);
    
    const factory = await get("SomniFactory");
    console.log(`SomniFactory: ${factory.address}`);
    
    const router = await get("SomniRouter");
    console.log(`SomniRouter: ${router.address}`);
    
    const masterChef = await get("MasterChef");
    console.log(`MasterChef: ${masterChef.address}`);
    
    console.log();
    console.log("FRONTEND ENVIRONMENT VARIABLES:");
    console.log(`NEXT_PUBLIC_FACTORY_ADDRESS=${factory.address}`);
    console.log(`NEXT_PUBLIC_ROUTER_ADDRESS=${router.address}`);
    console.log(`NEXT_PUBLIC_MASTERCHEF_ADDRESS=${masterChef.address}`);
    console.log(`NEXT_PUBLIC_SOMX_TOKEN_ADDRESS=${somxToken.address}`);
    
    console.log();
    console.log("EXPLORER LINKS:");
    const explorerBase = hre.network.name === 'somnia-testnet' 
      ? 'https://testnet-explorer.somnia.network'
      : 'https://explorer.somnia.network';
      
    console.log(`Factory: ${explorerBase}/address/${factory.address}`);
    console.log(`Router: ${explorerBase}/address/${router.address}`);
    console.log(`MasterChef: ${explorerBase}/address/${masterChef.address}`);
    console.log(`SOMX Token: ${explorerBase}/address/${somxToken.address}`);
    
  } catch (error) {
    console.log("Error getting deployment addresses:", error);
  }

  console.log("=".repeat(60));
  console.log();
};

export default func;
func.tags = ["Summary"];
func.id = "deployment_summary";
func.dependencies = ["SOMXToken", "Factory", "Router", "MasterChef"];
func.runAtTheEnd = true;