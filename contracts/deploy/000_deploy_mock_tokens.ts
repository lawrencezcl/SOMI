import { HardhatRuntimeEnvironment } from "hardhat/types";
import { DeployFunction } from "hardhat-deploy/types";

const func: DeployFunction = async function (hre: HardhatRuntimeEnvironment) {
  const { deployments, getNamedAccounts } = hre;
  const { deploy } = deployments;
  const { deployer } = await getNamedAccounts();

  // Only deploy mock tokens on localhost
  if (hre.network.name !== "localhost") {
    return;
  }

  console.log("Deploying mock tokens for local testing...");

  // Deploy USDC mock token
  const usdc = await deploy("MockUSDC", {
    contract: "MockERC20",
    from: deployer,
    args: ["USD Coin", "USDC", 6, "1000000000000"], // 1M USDC with 6 decimals
    log: true,
  });

  // Deploy USDT mock token  
  const usdt = await deploy("MockUSDT", {
    contract: "MockERC20", 
    from: deployer,
    args: ["Tether USD", "USDT", 6, "1000000000000"], // 1M USDT with 6 decimals
    log: true,
  });

  // Deploy WETH mock token
  const weth = await deploy("MockWETH", {
    contract: "MockERC20",
    from: deployer, 
    args: ["Wrapped Ether", "WETH", 18, hre.ethers.parseEther("10000")], // 10K WETH
    log: true,
  });

  console.log("Mock USDC deployed to:", usdc.address);
  console.log("Mock USDT deployed to:", usdt.address);
  console.log("Mock WETH deployed to:", weth.address);
};

export default func;
func.tags = ["MockTokens"];
func.id = "deploy_mock_tokens";
func.dependencies = [];