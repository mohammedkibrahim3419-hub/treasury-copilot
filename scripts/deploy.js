import { ethers } from "hardhat";

async function main() {
  const USDC = "0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238";
  const Treasury = await ethers.getContractFactory("TreasuryPayments");
  const contract = await Treasury.deploy(USDC);
  await contract.waitForDeployment();
  console.log("✓ Deployed at:", await contract.getAddress());
}

main().catch(console.error);
