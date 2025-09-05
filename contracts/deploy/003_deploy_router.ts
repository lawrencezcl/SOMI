import { HardhatRuntimeEnvironment } from "hardhat/types";
import { DeployFunction } from "hardhat-deploy/types";

const func: DeployFunction = async function (hre: HardhatRuntimeEnvironment) {
  const { deployments, getNamedAccounts } = hre;
  const { deploy, get } = deployments;
  const { deployer } = await getNamedAccounts();

  console.log("Deploying Router with account:", deployer);

  const factory = await get("SomniFactory");
  
  // Use mock WETH for localhost, real WETH for other networks
  let WETH_ADDRESS: string;
  if (hre.network.name === "localhost") {
    const weth = await get("MockWETH");
    WETH_ADDRESS = weth.address;
  } else {
    // For testnet, we'll use a mock WETH address
    WETH_ADDRESS = "0x4200000000000000000000000000000000000006"; // Mock WETH
  }

  const router = await deploy("SomniRouter", {
    from: deployer,
    args: [factory.address, WETH_ADDRESS],
    log: true,
    waitConfirmations: 1,
  });

  console.log("SomniRouter deployed to:", router.address);
};

export default func;
func.tags = ["Router"];
func.id = "deploy_router";
func.dependencies = ["Factory", "MockTokens"];