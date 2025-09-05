import { HardhatRuntimeEnvironment } from "hardhat/types";
import { DeployFunction } from "hardhat-deploy/types";

const func: DeployFunction = async function (hre: HardhatRuntimeEnvironment) {
  const { deployments, getNamedAccounts } = hre;
  const { deploy } = deployments;
  const { deployer } = await getNamedAccounts();

  console.log("Deploying SOMX Token with account:", deployer);

  const somxToken = await deploy("SOMXToken", {
    from: deployer,
    args: [],
    log: true,
    waitConfirmations: 1,
  });

  console.log("SOMXToken deployed to:", somxToken.address);
};

export default func;
func.tags = ["SOMXToken"];
func.id = "deploy_somx_token";