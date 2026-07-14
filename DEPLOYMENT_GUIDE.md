# Blockchain Voting System Deployment Guide

This guide walks you through deploying your blockchain voting system to different environments: local development, testnet, and mainnet.

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Local Development Deployment](#local-development-deployment)
3. [Testnet Deployment (Sepolia Example)](#testnet-deployment-sepolia-example)
4. [Mainnet Deployment Considerations](#mainnet-deployment-considerations)
5. [Frontend Configuration](#frontend-configuration)
6. [Verification & Testing](#verification--testing)
7. [Troubleshooting](#troubleshooting)

---

## Prerequisites

Before deploying, ensure you have:

1. **Node.js** (v16+ recommended)
2. **MetaMask** browser extension installed
3. **Ethereum wallet** with testnet/mainnet ETH for gas
4. **API key** from an Ethereum node provider (Alchemy, Infura, QuickNode, etc.)
5. **Private key** for deployment account (NEVER commit this to git!)

### Environment Setup
Create a `.env` file in your project root:
```
PRIVATE_KEY=your_private_key_here
SEPOLIA_RPC_URL=https://eth-sepolia.g.alchemy.com/v2/your-api-key
ETHERSCAN_API_KEY=your_etherscan_api_key
```

> **⚠️ Security Warning**: Never commit your `.env` file to version control! Add it to `.gitignore`.

---

## Local Development Deployment

### Step 1: Start Local Ethereum Node
```bash
npx hardhat node
```
This starts a local Ethereum network at `http://127.0.0.1:8545`

### Step 2: Deploy Contracts
In a new terminal window:
```bash
npx hardhat run scripts/deploy.js --network localhost
```

You should see output like:
```
Mock Token deployed to: 0x5FbDB2315678afecb367f032d93F642f64180aa3
Voting contract deployed to: 0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512
Deployment completed!
```

### Step 3: Update Frontend for Local Network
1. Open MetaMask and add network:
   - Network Name: `Hardhat Localhost`
   - New RPC URL: `http://127.0.0.1:8545`
   - Chain ID: `1337`
   - Currency Symbol: `ETH`

2. Import test accounts:
   - The local node provides 20 test accounts with 10,000 ETH each
   - Use the first account's private key from the terminal output to import into MetaMask

3. Update frontend:
   - Open `frontend/premium-index.html` (or `index.html`)
   - Set contract addresses to those shown in deployment output
   - Connect MetaMask to localhost:8545 network

### Step 4: Test Locally
- Create proposals
- Vote with different accounts
- Execute proposals after voting period
- Verify all functionality works as expected

---

## Testnet Deployment (Sepolia Example)

### Step 1: Get Testnet ETH
Visit a Sepolia faucet:
- [Alchemy Sepolia Faucet](https://sepoliafaucet.com/)
- [Infura Sepolia Faucet](https://www.alchemy.com/faucet/ethereum-sepolia)

### Step 2: Configure Hardhat for Sepolia
Update `hardhat.config.js`:
```javascript
require("@nomicfoundation/hardhat-toolbox");
require("dotenv").config(); // Add this line

const { PRIVATE_KEY, SEPOLIA_RPC_URL, ETHERSCAN_API_KEY } = process.env;

module.exports = {
  solidity: "0.8.24",
  networks: {
    sepolia: {
      url: SEPOLIA_RPC_URL,
      accounts: [PRIVATE_KEY],
      chainId: 11155111,
    },
  },
  etherscan: {
    apiKey: ETHERSCAN_API_KEY,
  },
};
```

### Step 3: Deploy to Sepolia
```bash
npx hardhat run scripts/deploy.js --network sepolia
```

### Step 4: Verify Contracts (Optional but Recommended)
```bash
npx hardhat verify --network sepolia <TOKEN_CONTRACT_ADDRESS> "Mock Token" "MTK" 1000000000000000000000000
npx hardhat verify --network sepolia <VOTING_CONTRACT_ADDRESS> <TOKEN_CONTRACT_ADDRESS>
```

### Step 5: Update Frontend for Sepolia
1. In MetaMask, switch to Sepolia test network
2. Update contract addresses in `frontend/premium-index.html`:
   - Token Contract Address
   - Voting Contract Address
3. Ensure MetaCamask is connected to Sepolia network

### Step 6: Test on Sepolia
- Perform end-to-end testing with small amounts
- Verify transaction confirmations in Etherscan (sepolia.etherscan.io)
- Test all contract functions work correctly

---

## Mainnet Deployment Considerations

### ⚠️ Important Considerations for Mainnet

1. **Cost**: Deployment and transactions require real ETH for gas
2. **Immutability**: Once deployed, contracts cannot be changed (unless using upgradeable patterns)
3. **Security**: Thoroughly test on testnets first
4. **Gas Optimization**: Consider gas costs for complex operations

### Step 1: Get Mainnet ETH
Acquire sufficient ETH for deployment and testing (cost varies with gas prices).

### Step 2: Configure Mainnet in hardhat.config.js
Add to your networks configuration:
```javascript
mainnet: {
  url: process.env.MAINNET_RPC_URL || "https://eth-mainnet.alchemyapi.io/v2/your-api-key",
  accounts: [process.env.PRIVATE_KEY],
  chainId: 1,
},
```

### Step 3: Deploy to Mainnet
```bash
npx hardhat run scripts/deploy.js --network mainnet
```

### Step 4: Verify on Etherscan
```bash
npx hardhat verify --network mainnet <TOKEN_CONTRACT_ADDRESS> "Mock Token" "MTK" 1000000000000000000000000
npx hardhat verify --network mainnet <VOTING_CONTRACT_ADDRESS> <TOKEN_CONTRACT_ADDRESS>
```

### Step 5: Update Frontend for Mainnet
1. Switch MetaMask to Ethereum Mainnet
2. Update contract addresses in frontend
3. Perform a small test transaction first before major operations

---

## Contract Verification
Verifying your contract source code on Etherscan allows others to read and interact with your contract confidently.

After deployment, verify with:
```bash
npx hardhat verify --network <network> <contract-address> [constructor-arguments]
```

Example for Verifying Token Contract:
```bash
npx hardhat verify --network sepolia 0xYourTokenAddress "Mock Token" "MTK" 1000000000000000000000000
```

Example for Verifying Voting Contract:
```bash
npx hardhat verify --network sepolia 0xYourVotingAddress 0xYourTokenAddress
```

---

## Frontend Configuration Details

Your frontend (`premium-index.html` or `index.html`) needs to know:
1. Which network to connect to (via MetaMask)
2. The contract addresses

### Manual Configuration:
After deployment, update these in your HTML file:
```javascript
// Set these to your deployed contract addresses
const TOKEN_ADDRESS = "0xYourTokenAddress";
const VOTING_ADDRESS = "0xYourVotingAddress";
```

### Better Approach: Environment-Based Configuration
For production, consider:
1. Creating a configuration JSON file
2. Using a build process to inject environment variables
3. Using a service like Vercel/Netlify with environment variables

Example structure:
```
config/
  - development.json
  - sepolia.json
  - mainnet.json
```

Each containing:
```json
{
  "tokenAddress": "0x...",
  "votingAddress": "0x...",
  "contractName": "Voting",
  "networkName": "Sepolia Testnet"
}
```

---

## Testing Your Deployment

### Functional Tests to Perform:
1. **Wallet Connection**: Can users connect MetaMask correctly?
2. **Contract Interaction**: Does the frontend correctly read/write to contracts?
3. **Proposal Creation**: Can authorized users create proposals?
4. **Voting**: Can token holders vote with correct weight?
5. **Execution**: Do successful proposals execute after voting period?
6. **Event Handling**: Are events properly caught and displayed?
7. **Error Handling**: Are user-friendly messages shown for failed transactions?

### Test Networks to Consider:
- **Sepolia**: Current recommended testnet
- **Goerli**: Being deprecated but still usable
- **Polygon Mumbai**: For lower-cost testing
- **Arbitrum Sepolia**: For L2 testing

---

## Troubleshooting

### Common Issues & Solutions:

#### 1. "npx hardhat node" fails
- Ensure no other process is using port 8545
- Try: `npx hardhat node --port 8546`
- Check Node.js version compatibility

#### 2. Deployment fails with "insufficient funds"
- Ensure your deployment account has enough ETH
- For testnets: use a faucet
- For mainnet: acquire sufficient ETH

#### 3. "Transaction underpriced" or "nonce too low"
- Increase gas price manually in Hardhat config
- Wait a few minutes between transactions
- Ensure you're not sending transactions too quickly

#### 4. Frontend can't connect to contracts
- Verify contract addresses are correct
- Ensure you're on the correct network in MetaMask
- Check that contracts are actually deployed at those addresses
- Verify ABI matches deployed contract version

#### 5. "MetaMask not detected"
- Install MetaMask browser extension
- Ensure you're not in a private/incognito window that blocks extensions
- Refresh the page after installing MetaMask

#### 6. Contract verification fails
- Double-check constructor arguments match deployment
- Ensure you're verifying on the correct network
- Wait a few minutes after deployment before verifying (for block confirmation)

### Getting Help:
- Check Hardhat logs for detailed error messages
- Use Remix IDE for quick contract testing
- Consult Ethereum Stack Exchange
- Join Ethereum developer communities (Discord, Reddit, etc.)

---

## Next Steps After Deployment

1. **Create a DAO**: Consider integrating with DAO frameworks like Aragon or DAOstack
2. **Add Features**: 
   - Vote delegation
   - Quorum requirements
   - Time-locked execution
   - Multiple token support
3. **Improve UI/UX**:
   - Add transaction history
   - Implement wallet connection alerts
   - Add dark/light mode toggle
   - Improve mobile responsiveness
4. **Monitoring**: 
   - Set up event listeners for important contract events
   - Create a dashboard for proposal analytics
   - Implement gas price optimization suggestions

---

## Contract Addresses Template

After deployment, record your addresses here:

```
LOCALHOST:
- Token: _______________________
- Voting: _______________________

SEPOLIA:
- Token: _______________________
- Voting: _______________________
- Verified: [ ] Yes [ ] No

MAINNET:
- Token: _______________________
- Voting: _______________________
- Verified: [ ] Yes [ ] No
```

---

**Remember**: Always test thoroughly on testnets before deploying to mainnet. Smart contract security is paramount - consider getting a professional audit for production deployments involving significant value.

Happy building! 🚀