import { HardhatRuntimeEnvironment } from "hardhat/types";
import { DeployFunction } from "hardhat-deploy/types";

const func: DeployFunction = async function (hre: HardhatRuntimeEnvironment) {
  const { deployments, getNamedAccounts } = hre;
  const { deploy } = deployments;
  const { deployer } = await getNamedAccounts();

  console.log("Deploying pair implementations with account:", deployer);

  // Deploy volatile pair implementation
  const volatilePair = await deploy("SomniPairVolatile", {
    from: deployer,
    args: [],
    log: true,
    waitConfirmations: 1,
  });

  // Deploy stable pair implementation
  const stablePair = await deploy("SomniPairStable", {
    from: deployer,
    args: [],
    log: true,
    waitConfirmations: 1,
  });

  // Deploy factory
  const factory = await deploy("SomniFactory", {
    from: deployer,
    args: [volatilePair.address, stablePair.address],
    log: true,
    waitConfirmations: 1,
  });

  console.log("SomniPairVolatile deployed to:", volatilePair.address);
  console.log("SomniPairStable deployed to:", stablePair.address);
  console.log("SomniFactory deployed to:", factory.address);
};

export default func;
func.tags = ["Factory", "Pairs"];
func.id = "deploy_factory";
func.dependencies = [];