import { HardhatRuntimeEnvironment } from "hardhat/types";
import { DeployFunction } from "hardhat-deploy/types";

const func: DeployFunction = async function (hre: HardhatRuntimeEnvironment) {
  const { deployments, getNamedAccounts, ethers } = hre;
  const { deploy, get } = deployments;
  const { deployer } = await getNamedAccounts();

  console.log("Deploying MasterChef with account:", deployer);

  const somxToken = await get("SOMXToken");
  
  // MasterChef parameters
  const somxPerBlock = ethers.parseEther("10"); // 10 SOMX per block
  const startBlock = await ethers.provider.getBlockNumber() + 100; // Start in 100 blocks

  const masterChef = await deploy("MasterChef", {
    from: deployer,
    args: [somxToken.address, somxPerBlock, startBlock],
    log: true,
    waitConfirmations: 1,
  });

  console.log("MasterChef deployed to:", masterChef.address);

  // Add MasterChef as minter
  console.log("Adding MasterChef as SOMX minter...");
  const somxContract = await ethers.getContractAt("SOMXToken", somxToken.address);
  const tx = await somxContract.addMinter(masterChef.address);
  await tx.wait();
  console.log("MasterChef added as SOMX minter");
};

export default func;
func.tags = ["MasterChef"];
func.id = "deploy_masterchef";
func.dependencies = ["SOMXToken"];