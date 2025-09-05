import { HardhatUserConfig } from "hardhat/config";
import "@nomicfoundation/hardhat-toolbox";
import "@nomicfoundation/hardhat-foundry";
import "hardhat-deploy";
import "hardhat-contract-sizer";
import "hardhat-gas-reporter";

import * as dotenv from "dotenv";
dotenv.config({ path: "../.env" });

const PRIVATE_KEY = process.env.PRIVATE_KEY || "0x0000000000000000000000000000000000000000000000000000000000000000";
const SOMNIA_TESTNET_RPC = process.env.SOMNIA_TESTNET_RPC || "https://rpc-testnet.somnia.network";
const SOMNIA_MAINNET_RPC = process.env.SOMNIA_MAINNET_RPC || "https://rpc.somnia.network";
const SOMNIA_API_KEY = process.env.SOMNIA_API_KEY || "";

const config: HardhatUserConfig = {
  solidity: {
    version: "0.8.24",
    settings: {
      optimizer: {
        enabled: true,
        runs: 200,
      },
      viaIR: true,
    },
  },
  networks: {
    hardhat: {
      chainId: 31337,
    },
    localhost: {
      url: "http://127.0.0.1:8545",
      chainId: 31337,
      accounts: [
        "0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80",
        "0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d"
      ]
    },
    "somnia-testnet": {
      url: SOMNIA_TESTNET_RPC,
      accounts: [PRIVATE_KEY],
      chainId: 50312,
      gasPrice: "auto",
    },
    "somnia-mainnet": {
      url: SOMNIA_MAINNET_RPC,
      accounts: [PRIVATE_KEY],
      chainId: 5031,
      gasPrice: "auto",
    },
  },
  etherscan: {
    apiKey: {
      "somnia-testnet": SOMNIA_API_KEY,
      "somnia-mainnet": SOMNIA_API_KEY,
    },
    customChains: [
      {
        network: "somnia-testnet",
        chainId: 50312,
        urls: {
          apiURL: "https://testnet-explorer.somnia.network/api",
          browserURL: "https://testnet-explorer.somnia.network",
        },
      },
      {
        network: "somnia-mainnet",
        chainId: 5031,
        urls: {
          apiURL: "https://explorer.somnia.network/api",
          browserURL: "https://explorer.somnia.network",
        },
      },
    ],
  },
  namedAccounts: {
    deployer: {
      default: 0,
    },
    treasury: {
      default: 1,
    },
  },
  gasReporter: {
    enabled: process.env.REPORT_GAS !== undefined,
    currency: "USD",
  },
  contractSizer: {
    alphaSort: true,
    disambiguatePaths: false,
    runOnCompile: true,
    strict: true,
  },
  paths: {
    sources: "./src",
    tests: "./test",
    cache: "./cache",
    artifacts: "./artifacts",
  },
};

export default config;