# Blockchain Voting System

A blockchain-based voting system built with Solidity, Hardhat, and ethers.js that implements token-weighted voting with block-based voting periods.

## Features

- Token-weighted voting power (using ERC20 tokens)
- Block-based voting periods (start and end blocks)
- Proposal creation (restricted to contract owner)
- Voting with for/against options
- Automatic proposal execution after voting period ends
- Proposal state tracking (ongoing, succeeded, failed, executed)
- Protection against double voting and voting without tokens

## Contracts

### Voting.sol
Main voting contract that inherits from OpenZeppelin's Ownable. Key features:
- Proposals can only be created by the contract owner
- Voting power is determined by ERC20 token balance at time of voting
- Voting occurs only between specified start and end blocks
- Proposals execute automatically if they pass after voting ends
- Protection against double voting and voting with zero token balance

### ERC20Mock.sol
Simple ERC20 implementation used for testing (included in test file).

## Project Structure

```
blockchain_project/
├── contracts/
│   └── Voting.sol
├── test/
│   └── Voting.test.js
├── frontend/
│   └── index.html
├── scripts/
│   └── deploy.js
├── hardhat.config.js
├── package.json
└── README.md
```

## Setup

### Prerequisites
- Node.js (v14+ recommended)
- npm or yarn
- MetaMask browser extension (for frontend testing)

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   npm install
   ```
   Note: If you encounter network issues during installation, try:
   ```bash
   npm install --legacy-peer-deps
   ```
   or configure your npm proxy settings if behind a corporate firewall.

## Usage

### Running Tests
```bash
npx hardhat test
```

### Local Development

1. Start a local Ethereum node:
   ```bash
   npx hardhat node
   ```

2. In a new terminal, deploy contracts to local network:
   ```bash
   npx hardhat run scripts/deploy.js --network localhost
   ```

3. Open `frontend/index.html` in your browser
   - Connect MetaMask to localhost:8545
   - Use the interface to:
     - Create proposals (requires owner account)
     - Vote on proposals (requires token balance)
     - Execute proposals after voting period ends
     - View proposal status and details

### Configuration

The system uses block numbers for voting periods rather than timestamps. To set a voting period:
1. Get current block number: `await provider.getBlockNumber()`
2. Set start block to current block + delay (e.g., +10 blocks for immediate start)
3. Set end block to start block + voting duration (e.g., +100 blocks for 100 blocks voting period)

Each block on Ethereum Mainnet is approximately 12 seconds, so adjust accordingly for test networks.

## Testing Details

The test suite (`test/Voting.test.js`) covers:
- Proposal creation with valid/invalid parameters
- Owner-only proposal creation restriction
- Voting with proper token weight tracking
- Prevention of double voting
- Prevention of voting with zero token balance
- Prevention of voting outside voting period
- Vote accumulation for/against counts
- Proposal execution after successful voting
- Prevention of executing failed or already executed proposals
- Proposal state transitions (ongoing → succeeded/failed → executed)

## Known Limitations

1. **Network Dependency**: Installation requires internet access to download npm packages. If you're behind a restrictive firewall or proxy, you may need to configure npm accordingly or use an offline package manager.

2. **Block-based Timing**: This implementation uses block numbers rather than timestamps for voting periods. While more resistant to miner manipulation, it means voting duration varies with network conditions.

3. **Mock Token**: The ERC20 token used in tests is a minimal implementation. For production use, consider using a full-featured ERC20 like OpenZeppelin's implementation.

4. **Frontend Simplicity**: The frontend is a basic HTML interface for demonstration. A production application would likely use a framework like React or Vue.

## Future Improvements

- Add timelock to proposal execution for added security
- Implement vote delegation (representative democracy)
- Add quorum requirements for proposal passage
- Support for multiple token types
- Enhanced frontend with better UI/UX
- Integration with popular wallets via WalletConnect
- Event indexing and querying capabilities

## License

ISC