const hre = require("hardhat");

async function main() {
  // Deploy a mock ERC20 token for voting
  const Token = await hre.ethers.getContractFactory("ERC20Mock");
  const token = await Token.deploy("Mock Token", "MTK", hre.ethers.parseUnits("1000000", 18));
  await token.waitForDeployment();
  console.log("Mock Token deployed to:", await token.getAddress());

  // Distribute some tokens to test accounts (optional)
  const [owner, addr1, addr2] = await hre.ethers.getSigners();
  await token.transfer(addr1.address, hre.ethers.parseUnits("50000", 18));
  await token.transfer(addr2.address, hre.ethers.parseUnits("30000", 18));
  console.log("Distributed test tokens");

  // Deploy Voting contract
  const Voting = await hre.ethers.getContractFactory("Voting");
  const voting = await Voting.deploy(await token.getAddress());
  await voting.waitForDeployment();
  console.log("Voting contract deployed to:", await voting.getAddress());

  console.log("Deployment completed!");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });