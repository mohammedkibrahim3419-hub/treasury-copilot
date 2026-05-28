const { ethers } = require("ethers");
const fs = require("fs");

const RPC = "https://rpc.testnet.arc.network";
const PRIVATE_KEY = process.env.PRIVATE_KEY.trim();
const USDC = "0x3600000000000000000000000000000000000000";

const ABI = ["constructor(address _usdc)"];
const BYTECODE = fs.readFileSync("bytecode.txt", "utf8").trim();

async function main() {
  const provider = new ethers.JsonRpcProvider(RPC);
  const wallet = new ethers.Wallet(PRIVATE_KEY, provider);
  console.log("Deploying from:", wallet.address);

  const factory = new ethers.ContractFactory(ABI, BYTECODE, wallet);
  const contract = await factory.deploy(USDC);
  console.log("Waiting...");
  await contract.waitForDeployment();

  const address = await contract.getAddress();
  console.log("✓ Contract deployed at:", address);
  console.log("✓ Explorer: https://testnet.arcscan.app/address/" + address);
}

main().catch(console.error);
